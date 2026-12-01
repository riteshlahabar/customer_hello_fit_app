import 'package:flutter/material.dart';

import '../../../core/text/money.dart';
import '../../../core/theme/tokens.dart';

/// The `.footer` bar pages 21, 22 and 23 all end with: the payable on the
/// left, one orange CTA on the right.
class PayFooter extends StatelessWidget {
  const PayFooter({
    super.key,
    required this.label,
    required this.amount,
    required this.cta,
    required this.onTap,
    this.busy = false,
  });

  /// The small line above the figure — "Total payable", "Amount payable".
  final String label;
  final double amount;
  final String cta;
  final VoidCallback? onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null && !busy;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 13, 20, 20),
      decoration: const BoxDecoration(
        color: HFColors.tileFill,
        border: Border(top: BorderSide(color: HFColors.cardLine)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontFamily: HFFonts.body,
                      fontSize: 9,
                      color: HFColors.muted,
                    ),
                  ),
                  Text(
                    rupees(amount),
                    style: const TextStyle(
                      fontFamily: HFFonts.display,
                      fontWeight: FontWeight.w400,
                      fontSize: 23,
                      color: HFColors.ink,
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: enabled ? onTap : null,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: enabled ? HFColors.primary : HFColors.taupe,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: busy
                    ? const SizedBox.square(
                        dimension: 13,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.8,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        cta,
                        style: const TextStyle(
                          fontFamily: HFFonts.body,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
