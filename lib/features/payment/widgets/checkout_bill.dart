import 'package:flutter/material.dart';

import '../../../core/text/money.dart';
import '../../../core/theme/tokens.dart';
import '../../booking/data/booking_detail_models.dart';
import 'checkout_parts.dart';


/// The booking's own figures — `payable`, its tax and its discount. Page 20's
/// `PriceDetails` reads a quote; this reads the created booking, which is what
/// is about to be charged.
class CheckoutBill extends StatelessWidget {
  const CheckoutBill({super.key, required this.booking});

  final BookingDetail booking;

  @override
  Widget build(BuildContext context) {
    final sessions = booking.sessions.length;
    final net = booking.payable - booking.tax + booking.discount;

    return CheckoutCard(
      child: Column(
        children: [
          _Line(
            label: sessions > 1 ? 'Session fee × $sessions' : 'Session fee',
            amount: net,
          ),
          if (booking.discount > 0)
            _Line(label: 'Discount', amount: -booking.discount, good: true),
          if (booking.tax > 0) _Line(label: 'Taxes', amount: booking.tax),
          const Padding(
            padding: EdgeInsets.only(top: 11),
            child: Divider(height: 1, color: HFColors.cardLine),
          ),
          _Line(label: 'Total payable', amount: booking.payable, total: true),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.label,
    required this.amount,
    this.good = false,
    this.total = false,
  });

  final String label;
  final double amount;
  final bool good;
  final bool total;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: HFFonts.body,
      fontSize: total ? 13 : 10,
      fontWeight: total ? FontWeight.w700 : FontWeight.w400,
      color: total
          ? HFColors.ink
          : good
          ? HFColors.bookingOkInk
          : HFColors.bodyMuted,
    );

    return Padding(
      padding: EdgeInsets.only(top: total ? 11 : 9),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(rupees(amount), style: style),
        ],
      ),
    );
  }
}
