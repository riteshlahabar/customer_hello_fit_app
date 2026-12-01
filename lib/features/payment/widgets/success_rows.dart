import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Page 25's own rows — the state pill and the icon/value/label line.
/// Split out of `success_facts.dart` under the 200-line rule.

class SuccessPill extends StatelessWidget {
  const SuccessPill({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: HFColors.bookingOkWash,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: HFFonts.body,
          fontSize: 8,
          letterSpacing: .8,
          fontWeight: FontWeight.w700,
          color: HFColors.bookingOkInk,
        ),
      ),
    );
  }
}

class SuccessFactRow extends StatelessWidget {
  const SuccessFactRow({super.key, required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: HFColors.searchFill,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 16, color: HFColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontFamily: HFFonts.body,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: HFColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: HFFonts.body,
                    fontSize: 9,
                    color: HFColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
