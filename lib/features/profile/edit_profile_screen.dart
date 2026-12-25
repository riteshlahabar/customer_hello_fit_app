import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_result.dart';
import '../../core/providers.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/hf_primary_button.dart';
import 'data/profile_models.dart';
import 'data/profile_repository.dart';
import 'profile_providers.dart';
import 'widgets/edit_profile_fields.dart';

/// Page 41, Edit Profile — pushed from page 40's EDIT PROFILE button.
///
/// Two halves, as the design draws them: Basic Information is a profile
/// `PATCH`, and Your Location is the **default saved address**, because the
/// profile has no address columns — an address is a row in the address book
/// (§3.3), and the one the design means is the default.
///
/// **City and State are read-only.** The design draws them as inputs, but
/// `address-geo.ts` resolves both from the pincode server-side and the
/// address payload has no city or state column to write. So the pincode is
/// the editable field and the two names are shown as what it resolved to —
/// writing them would be writing into nothing.
///
/// The mobile is shown locked: it is the login identity, §3.2's `PATCH`
/// omits it, and there is no re-verify route.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key, required this.profile});

  final CustomerProfile profile;

  static Future<void> push(BuildContext context, CustomerProfile profile) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => EditProfileScreen(profile: profile),
        ),
      );

  @override
  ConsumerState<EditProfileScreen> createState() => _State();
}

class _State extends ConsumerState<EditProfileScreen> {
  late final _name = TextEditingController(text: widget.profile.name);
  late final _email = TextEditingController(text: widget.profile.email ?? '');
  final _line1 = TextEditingController();
  final _pincode = TextEditingController();

  late String _gender = widget.profile.gender;
  late DateTime? _dob = widget.profile.dob;
  Address? _address;
  String? _error;
  bool _busy = false;
  bool _seeded = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _line1, _pincode]) {
      c.dispose();
    }
    super.dispose();
  }

  /// The address book is seeded **once**: these fields are a local draft, and
  /// a later refresh of the list must not overwrite what is being typed.
  void _seed(List<Address> addresses) {
    if (_seeded || addresses.isEmpty) return;
    _seeded = true;
    final def = addresses.firstWhere(
      (a) => a.isDefault,
      orElse: () => addresses.first,
    );
    _address = def;
    _line1.text = def.line1;
    _pincode.text = def.pincode;
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.length < 2) {
      setState(() => _error = 'Enter your full name');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    final repository = ref.read(profileRepositoryProvider);
    final email = _email.text.trim();

    final saved = await repository.updateProfile(
      name: name,
      email: email.isEmpty ? null : email,
      gender: _gender,
      dob: _dob,
    );

    if (saved case ApiFailure(:final message)) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = message;
        });
      }
      return;
    }

    // The address second, and only if it was touched: a failed address write
    // must not lose the profile write, and most edits here are a name.
    final addressError = await _saveAddress(repository);

    if (!mounted) return;
    setState(() => _busy = false);

    if (addressError != null) {
      setState(() => _error = addressError);
      return;
    }

    if (saved case ApiSuccess(:final data)) {
      ref.read(customerProfileProvider.notifier).set(data);
    }
    ref.invalidate(customerAddressesProvider);
    ref.invalidate(defaultLocationLabelProvider);
    Navigator.of(context).pop();
  }

  /// Null on success, or when there was nothing to write.
  Future<String?> _saveAddress(ProfileRepository repository) async {
    final line1 = _line1.text.trim();
    final pincode = _pincode.text.trim();
    if (line1.isEmpty && pincode.isEmpty) return null;

    if (line1.isEmpty || pincode.length != 6) {
      return 'An address needs a street and a six-digit PIN code';
    }

    final existing = _address;
    final result = existing == null
        // No address yet, so this is the first — and the first is the
        // default, which is what page 40's location row reads.
        ? await repository.createAddress(
            label: 'Home',
            line1: line1,
            pincode: pincode,
            isDefault: true,
          )
        : await repository.updateAddress(
            existing.id,
            line1: line1,
            pincode: pincode,
          );

    return switch (result) {
      ApiSuccess() => null,
      ApiFailure(:final message) => message,
    };
  }

  @override
  Widget build(BuildContext context) {
    final addresses = ref.watch(customerAddressesProvider);
    if (addresses.value case final rows?) _seed(rows);

    return Scaffold(
      backgroundColor: HFColors.ivory,
      appBar: AppBar(
        backgroundColor: HFColors.ivory,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        foregroundColor: HFColors.ink,
        title: const Text(
          'EDIT PROFILE',
          style: TextStyle(
            fontFamily: HFFonts.display,
            fontWeight: FontWeight.w400,
            fontSize: 19,
            letterSpacing: .3,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, HFSpacing.xl),
        children: [
          EditProfileFields(
            name: _name,
            email: _email,
            line1: _line1,
            pincode: _pincode,
            mobile: widget.profile.mobile,
            gender: _gender,
            dob: _dob,
            address: _address,
            onGender: (value) => setState(() => _gender = value),
            onDob: (value) => setState(() => _dob = value),
          ),
          if (_error case final message?)
            Padding(
              padding: const EdgeInsets.only(bottom: HFSpacing.sm),
              child: Text(
                message,
                style: const TextStyle(
                  fontFamily: HFFonts.body,
                  fontSize: 10,
                  height: 1.5,
                  color: HFColors.primary,
                ),
              ),
            ),
          HFPrimaryButton(label: 'SAVE CHANGES', busy: _busy, onPressed: _save),
        ],
      ),
    );
  }
}
