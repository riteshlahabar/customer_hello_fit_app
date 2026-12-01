import 'package:flutter/material.dart';

import '../../../core/text/money.dart';
import '../../../core/theme/tokens.dart';
import 'result_parts.dart';

/// Page 26's `Payment Details` card — the five rows the design lists, minus
/// the ones the app has no field for.
///
/// `Failure reason` is **the server's or the gateway's own words**, never a
/// guess like "Bank declined / timeout": the customer may have to repeat it
/// to support, so an invented reason is worse than a vague one.
class FailedFacts extends StatelessWidget {
  const FailedFacts({
    super.key,
    required this.amount,
    required this.methodLabel,
    required this.reason,
    this.reference,
    this.paymentId,
  });

  final double amount;
  final String methodLabel;
  final String reason;

  /// The booking code. Null only while the booking is still loading.
  final String? reference;

  /// The payment row the attempt created, when it got that far.
  final String? paymentId;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: HFColors.cardFill,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: HFColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Payment Details',
                  style: TextStyle(
                    fontFamily: HFFonts.display,
                    fontWeight: FontWeight.w400,
                    fontSize: 18,
                    color: HFColors.ink,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: HFColors.bookingCancelWash,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'FAILED',
                  style: TextStyle(
                    fontFamily: HFFonts.body,
                    fontSize: 8,
                    letterSpacing: .8,
                    fontWeight: FontWeight.w700,
                    color: HFColors.bookingCancelInk,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _Row(label: 'Booking reference', value: reference ?? '—'),
          _Row(label: 'Attempted amount', value: rupees(amount)),
          _Row(label: 'Payment option', value: methodLabel),
          _Row(label: 'Failure reason', value: reason),
          if (paymentId case final id?)
            _Row(label: 'Transaction reference', value: id),
          const SizedBox(height: 4),
          const ResultNote(
            'If an amount was debited, allow your bank time to process the '
            'reversal. Keep this reference for support.',
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 10,
                color: HFColors.muted,
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 10,
                height: 1.5,
                fontWeight: FontWeight.w600,
                color: HFColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
