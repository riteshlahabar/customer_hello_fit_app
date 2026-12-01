import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/hf_primary_button.dart';
import '../../../core/widgets/hf_text_field.dart';
import '../data/profile_models.dart';

/// What the sheet hands back. Null means the customer closed it.
class AddressDraft {
  const AddressDraft({
    required this.label,
    required this.line1,
    required this.pincode,
    this.landmark,
  });

  final String label;
  final String line1;
  final String pincode;
  final String? landmark;
}

/// Add or edit an address, as a sheet rather than a screen.
///
/// Page 42's design has no editor of its own — it draws the list and a `+`.
/// A sheet is the smallest honest thing that `+` can open: it is not a new
/// screen, it carries only fields the API takes, and no city or state box,
/// because the server resolves both from the pincode.
class AddressSheet extends StatefulWidget {
  const AddressSheet({super.key, this.existing});

  final Address? existing;

  static Future<AddressDraft?> open(
    BuildContext context, {
    Address? existing,
  }) => showModalBottomSheet<AddressDraft>(
    context: context,
    isScrollControlled: true,
    backgroundColor: HFColors.ivory,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => AddressSheet(existing: existing),
  );

  @override
  State<AddressSheet> createState() => _State();
}

class _State extends State<AddressSheet> {
  late final _label = TextEditingController(
    text: widget.existing?.label ?? 'Home',
  );
  late final _line1 = TextEditingController(text: widget.existing?.line1 ?? '');
  late final _landmark = TextEditingController(
    text: widget.existing?.landmark ?? '',
  );
  late final _pincode = TextEditingController(
    text: widget.existing?.pincode ?? '',
  );

  String? _error;

  @override
  void dispose() {
    for (final c in [_label, _line1, _landmark, _pincode]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    final label = _label.text.trim();
    final line1 = _line1.text.trim();
    final pincode = _pincode.text.trim();
    final landmark = _landmark.text.trim();

    // The same rules the DTO enforces, checked here so nobody has to submit
    // to find out.
    if (label.isEmpty) {
      setState(() => _error = 'Give this address a name, such as Home');
      return;
    }
    if (line1.length < 4) {
      setState(() => _error = 'Enter the flat, building and street');
      return;
    }
    if (pincode.length != 6) {
      setState(() => _error = 'A PIN code is six digits');
      return;
    }

    Navigator.of(context).pop(
      AddressDraft(
        label: label,
        line1: line1,
        pincode: pincode,
        landmark: landmark.isEmpty ? null : landmark,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // So the keyboard does not sit over the Save button.
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 18,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.existing == null ? 'ADD AN ADDRESS' : 'EDIT ADDRESS',
              style: const TextStyle(
                fontFamily: HFFonts.display,
                fontWeight: FontWeight.w400,
                fontSize: 19,
                letterSpacing: .3,
                color: HFColors.ink,
              ),
            ),
            const SizedBox(height: 14),
            HFTextField(
              label: 'NAME THIS ADDRESS',
              controller: _label,
              hint: 'Home, Office…',
            ),
            HFTextField(
              label: 'ADDRESS',
              controller: _line1,
              hint: 'Flat, building, street',
            ),
            HFTextField(
              label: 'LANDMARK',
              controller: _landmark,
              hint: 'Optional',
            ),
            HFTextField(
              label: 'PIN CODE',
              controller: _pincode,
              hint: '6-digit PIN',
              keyboardType: TextInputType.number,
              maxLength: 6,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            const Text(
              'Your area and city are set from the PIN code.',
              style: TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 9,
                height: 1.6,
                color: HFColors.softMuted,
              ),
            ),
            if (_error case final message?)
              Padding(
                padding: const EdgeInsets.only(top: HFSpacing.sm),
                child: Text(
                  message,
                  style: const TextStyle(
                    fontFamily: HFFonts.body,
                    fontSize: 10,
                    color: HFColors.primary,
                  ),
                ),
              ),
            const SizedBox(height: HFSpacing.md),
            HFPrimaryButton(
              label: widget.existing == null ? 'ADD ADDRESS' : 'SAVE ADDRESS',
              arrow: false,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
