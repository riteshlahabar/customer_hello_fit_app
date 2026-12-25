import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../data/booking_detail_models.dart';
import 'booking_detail_parts.dart';

/// What the booking cost, broken out. Every figure is one the server
/// computed and froze onto the booking.
class BookingMoneyBlock extends StatelessWidget {
  const BookingMoneyBlock({super.key, required this.detail});

  final BookingDetail detail;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const BookingSectionHead('Payment'),
        _Line(label: 'Tax', value: detail.tax),
        if (detail.discount > 0)
          _Line(label: 'Discount', value: -detail.discount),
        _Line(
          label: detail.moneyTaken ? 'Total paid' : 'Total payable',
          value: detail.payable,
          bold: true,
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, this.bold = false});

  final String label;
  final double value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final weight = bold ? FontWeight.w700 : FontWeight.w500;

    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 10,
                fontWeight: weight,
                color: bold ? HFColors.ink : HFColors.bodyMuted,
              ),
            ),
          ),
          Text(
            '₹${value.round()}',
            style: TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 11,
              fontWeight: weight,
              color: HFColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
