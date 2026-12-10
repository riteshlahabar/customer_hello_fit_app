import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../domain/answer_rules.dart';

/// Yes / No as two pills — one tap, no dropdown.
class YesNoChoice extends StatelessWidget {
  const YesNoChoice({super.key, required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final option in const [answerYes, answerNo]) ...[
        Expanded(
          child: _Pill(option, value == option, () => onChanged(option)),
        ),
        if (option == answerYes) const SizedBox(width: 10),
      ],
    ],
  );
}

class _Pill extends StatelessWidget {
  const _Pill(this.label, this.selected, this.onTap);

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(HFRadius.control),
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? HFColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(HFRadius.control),
          border: Border.all(
            color: selected ? HFColors.primary : HFColors.fieldBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: HFFonts.body,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : HFColors.ink,
          ),
        ),
      ),
    ),
  );
}

/// MULTI_CHOICE as checkboxes; "None of the above" excludes the rest.
class MultiChoiceField extends StatelessWidget {
  const MultiChoiceField({
    super.key,
    required this.options,
    required this.picked,
    required this.onChanged,
  });

  final List<String> options;
  final Set<String> picked;
  final ValueChanged<Set<String>> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final option in options)
        CheckboxListTile(
          value: picked.contains(option),
          onChanged: (_) => onChanged(toggleOption(picked, option)),
          dense: true,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          activeColor: HFColors.primary,
          visualDensity: const VisualDensity(vertical: -2),
          title: Text(
            option,
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 12,
              color: HFColors.ink,
            ),
          ),
        ),
    ],
  );
}

/// A multi-line answer box in the app's input style.
class AnswerTextBox extends StatelessWidget {
  const AnswerTextBox({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    required this.hasError,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(HFRadius.control),
      borderSide: BorderSide(color: color),
    );

    return TextField(
      controller: controller,
      onChanged: onChanged,
      minLines: 2,
      maxLines: 4,
      maxLength: 2000,
      textCapitalization: TextCapitalization.sentences,
      style: const TextStyle(fontFamily: HFFonts.body, fontSize: 12),
      decoration: InputDecoration(
        hintText: hint,
        counterText: '',
        filled: true,
        fillColor: Colors.white,
        hintStyle: const TextStyle(
          fontFamily: HFFonts.body,
          fontSize: 12,
          color: HFColors.faintMuted,
        ),
        enabledBorder: border(
          hasError ? HFColors.bookingCancelInk : HFColors.fieldBorder,
        ),
        focusedBorder: border(HFColors.primary),
      ),
    );
  }
}
