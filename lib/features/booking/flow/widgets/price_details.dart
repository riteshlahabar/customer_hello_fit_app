import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../data/booking_models.dart';

/// Page 20's `.bill` — **the server's breakup, line for line.**
///
/// Nothing here is computed in the app: `POST /bookings/quote` returns every
/// figure, and a total the screen worked out itself could disagree with what
/// `POST /bookings` then charges. The design's "Platform fee" has no field
/// behind it, so it is not drawn; the lines that are zero (add-ons, travel,
/// a coupon, the wallet) are hidden instead of showing ₹0.
class PriceDetails extends StatelessWidget {
  const PriceDetails({super.key, required this.quote});

  final BookingQuote quote;

  @override
  Widget build(BuildContext context) {
    final sessions = quote.sessionCount > 1
        ? 'Session fee × ${quote.sessionCount}'
        : 'Session fee';

    return Column(
      children: [
        _Line(label: sessions, amount: quote.baseAmount),
        if (quote.percentAmount != 0)
          _Line(
            label: 'Package adjustment',
            amount: quote.percentAmount,
            discount: quote.percentAmount < 0,
          ),
        if (quote.addonAmount > 0)
          _Line(label: 'Add-ons', amount: quote.addonAmount),
        if (quote.travelCharge > 0)
          _Line(label: 'Travel charge', amount: quote.travelCharge),
        if (quote.discount > 0)
          _Line(
            label: quote.couponCode == null
                ? 'Discount'
                : 'Coupon ${quote.couponCode}',
            amount: -quote.discount,
            discount: true,
          ),
        if (quote.tax > 0) _Line(label: 'Taxes', amount: quote.tax),
        if (quote.walletApplied > 0)
          _Line(
            label: 'Wallet applied',
            amount: -quote.walletApplied,
            discount: true,
          ),
        const Padding(
          padding: EdgeInsets.only(top: 12),
          child: Divider(height: 1, color: HFColors.cardLine),
        ),
        _Line(label: 'Total payable', amount: quote.payable, total: true),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.label,
    required this.amount,
    this.discount = false,
    this.total = false,
  });

  final String label;
  final double amount;
  final bool discount;
  final bool total;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: HFFonts.body,
      fontSize: total ? 13 : 10,
      fontWeight: total ? FontWeight.w700 : FontWeight.w400,
      color: total
          ? HFColors.ink
          : discount
          ? HFColors.bookingOkInk
          : HFColors.bodyMuted,
    );
    final sign = amount < 0 ? '− ' : '';

    return Padding(
      padding: EdgeInsets.only(top: total ? 12 : 9),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text('$sign₹${amount.abs().round()}', style: style),
        ],
      ),
    );
  }
}
