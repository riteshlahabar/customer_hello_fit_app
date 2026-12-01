import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Pages 25 and 26 end the same way: one orange button, then up to two
/// quiet ones. Split out of `result_parts.dart` under the 200-line rule.
/// The footer buttons: one orange, then up to two quiet ones.
class ResultActions extends StatelessWidget {
  const ResultActions({
    super.key,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.tertiaryLabel,
    this.onTertiary,
  });

  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final String? tertiaryLabel;
  final VoidCallback? onTertiary;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Button(label: primaryLabel, onTap: onPrimary, primary: true),
        if (secondaryLabel case final label?)
          _Button(label: label, onTap: onSecondary, primary: false),
        if (tertiaryLabel case final label?)
          _Button(label: label, onTap: onTertiary, primary: false),
      ],
    );
  }
}

class _Button extends StatelessWidget {
  const _Button({
    required this.label,
    required this.onTap,
    required this.primary,
  });

  final String label;
  final VoidCallback? onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: primary ? HFColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: primary
                ? null
                : Border.all(color: HFColors.actionBorder),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: primary ? Colors.white : HFColors.actionInk,
            ),
          ),
        ),
      ),
    );
  }
}
