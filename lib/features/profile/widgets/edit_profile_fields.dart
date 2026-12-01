import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/dates/hf_date.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/hf_text_field.dart';
import '../data/profile_models.dart';

/// Page 41's two field groups, kept out of the screen so each file stays
/// about one thing — the screen is about saving.
class EditProfileFields extends StatelessWidget {
  const EditProfileFields({
    super.key,
    required this.name,
    required this.email,
    required this.line1,
    required this.pincode,
    required this.mobile,
    required this.gender,
    required this.dob,
    required this.address,
    required this.onGender,
    required this.onDob,
  });

  final TextEditingController name;
  final TextEditingController email;
  final TextEditingController line1;
  final TextEditingController pincode;
  final String mobile;
  final String gender;
  final DateTime? dob;
  final Address? address;
  final ValueChanged<String> onGender;
  final ValueChanged<DateTime?> onDob;

  Future<void> _pickDob(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: dob ?? DateTime(now.year - 28),
      firstDate: DateTime(now.year - 90),
      lastDate: now,
    );
    if (picked != null) onDob(picked);
  }

  @override
  Widget build(BuildContext context) {
    // "Area, City" as the pincode resolved it — the two names the design
    // draws as City and State, which have no column to write.
    final resolved = [
      address?.areaName,
      address?.cityName,
    ].where((part) => part != null && part.isNotEmpty).join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Group('Basic Information'),
        HFTextField(label: 'FULL NAME', controller: name, hint: 'Your name'),
        HFTextField(
          label: 'EMAIL ADDRESS',
          controller: email,
          hint: 'you@example.com',
          keyboardType: TextInputType.emailAddress,
        ),
        HFTextField(
          label: 'MOBILE NUMBER',
          controller: TextEditingController(text: mobile),
          enabled: false,
        ),
        // Dates are dd-mm-yyyy everywhere a person reads one (rule 4).
        _Tappable(
          label: 'DATE OF BIRTH',
          value: dob == null ? 'Not added' : HfDate.format(dob!),
          onTap: () => _pickDob(context),
        ),
        const _Label('GENDER'),
        _Genders(gender: gender, onPick: onGender),
        const _Group('Your Location'),
        HFTextField(
          label: 'ADDRESS',
          controller: line1,
          hint: 'Flat, building, street',
        ),
        HFTextField(
          label: 'PIN CODE',
          controller: pincode,
          hint: '6-digit PIN',
          keyboardType: TextInputType.number,
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        _Readonly(
          label: 'AREA & CITY',
          value: resolved.isEmpty
              ? 'Set from your PIN code once it is saved'
              : resolved,
        ),
      ],
    );
  }
}

class _Group extends StatelessWidget {
  const _Group(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 11),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: HFFonts.display,
          fontWeight: FontWeight.w400,
          fontSize: 19,
          color: HFColors.ink,
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: HFFonts.body,
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
          color: HFColors.labelInk,
        ),
      ),
    );
  }
}

/// The design's three gender pills.
class _Genders extends StatelessWidget {
  const _Genders({required this.gender, required this.onPick});

  final String gender;
  final ValueChanged<String> onPick;

  static const _options = {
    'FEMALE': 'Female',
    'MALE': 'Male',
    'UNDISCLOSED': 'Prefer not to say',
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final option in _options.entries)
            _Pill(
              label: option.value,
              active: gender == option.key,
              onTap: () => onPick(option.key),
            ),
          // OTHER is on the backend enum but not in the design's three. It is
          // only drawn for an account that already carries it, so selecting
          // it is possible but it is never offered to everyone.
          if (gender == 'OTHER')
            _Pill(label: 'Other', active: true, onTap: () {}),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(
          color: active ? HFColors.iconWash : HFColors.tileFill,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? HFColors.primary : HFColors.cardLine,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: HFFonts.body,
            fontSize: 10,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? HFColors.primary : HFColors.chipInk,
          ),
        ),
      ),
    );
  }
}

/// A field-shaped row that opens a picker rather than a keyboard.
class _Tappable extends StatelessWidget {
  const _Tappable({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Label(label),
        InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: onTap,
          child: _Box(
            child: Row(
              children: [
                Expanded(child: _Value(value)),
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 15,
                  color: HFColors.primary,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}

/// Shown, never written — see the screen's note on City and State.
class _Readonly extends StatelessWidget {
  const _Readonly({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Label(label),
        _Box(dimmed: true, child: _Value(value)),
        const SizedBox(height: 14),
      ],
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.child, this.dimmed = false});

  final Widget child;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
      decoration: BoxDecoration(
        color: dimmed ? HFColors.panelSoft : Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: HFColors.fieldBorder),
      ),
      child: child,
    );
  }
}

class _Value extends StatelessWidget {
  const _Value(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontFamily: HFFonts.body,
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: HFColors.ink,
      ),
    );
  }
}
