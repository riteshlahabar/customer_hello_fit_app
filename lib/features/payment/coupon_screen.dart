import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_result.dart';
import '../../core/providers.dart';
import '../../core/theme/tokens.dart';
import '../booking/flow/booking_draft.dart';
import '../booking/flow/booking_flow_providers.dart';
import '../booking/flow/widgets/flow_failed.dart';
import '../booking/flow/widgets/flow_parts.dart';
import '../booking/flow/widgets/price_details.dart';
import 'widgets/coupon_entry.dart';
import 'widgets/pay_footer.dart';

/// **Page 21 Apply Coupon** — the code screen page 20's coupon row opens.
///
/// It sits **before** `POST /app/customer/bookings`, and it has to: the
/// discount is priced into the booking as it is created and `payable` is
/// fixed from then on, so a coupon typed after the request exists could not
/// change what is owed. That is also why page 22 has no coupon row.
///
/// **The design's three "Available Offers" cards are not drawn.** There is no
/// endpoint behind them — `app/customer/coupons` serves one route, `validate`,
/// and its own comment says a browsable offers list is deliberately not in the
/// PDF. Showing `FIT150`, `WELCOME10` and `MOVE100` would be three invented
/// codes that 400 on apply. **Owed to the client.**
class CouponScreen extends ConsumerStatefulWidget {
  const CouponScreen({super.key});

  static Future<void> push(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => const CouponScreen()),
  );

  @override
  ConsumerState<CouponScreen> createState() => _State();
}

class _State extends ConsumerState<CouponScreen> {
  bool _busy = false;
  String? _error;
  String? _applied;

  Future<void> _apply(String code) async {
    final quote = ref.read(bookingQuoteProvider).value;
    if (quote == null || _busy) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    final result = await ref
        .read(paymentRepositoryProvider)
        .validateCoupon(code: code, amount: quote.payable);

    if (!mounted) return;

    switch (result) {
      case ApiSuccess(:final data):
        ref.read(bookingDraftProvider.notifier).setCoupon(data.code);
        ref.invalidate(bookingQuoteProvider);
        setState(() {
          _busy = false;
          _applied = 'Coupon ${data.code} applied. '
              'You saved ₹${data.discount.round()}.';
        });

      case ApiFailure(:final message):
        setState(() {
          _busy = false;
          _applied = null;
          _error = message;
        });
    }
  }

  void _remove() {
    ref.read(bookingDraftProvider.notifier).setCoupon(null);
    ref.invalidate(bookingQuoteProvider);
    setState(() {
      _applied = null;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final quote = ref.watch(bookingQuoteProvider);
    final draft = ref.watch(bookingDraftProvider);

    // As on page 20: a quote being read again, or one that failed, still
    // carries the total from before the change. No total is shown on that one.
    final priced = quote.hasValue && !quote.isLoading && !quote.hasError;

    return Scaffold(
      backgroundColor: HFColors.ivory,
      appBar: flowAppBar('Apply Coupon'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          const FlowFactStrip(
            icon: Icons.percent,
            title: 'Save on your session',
            sub: 'Enter the code you were given.',
          ),
          const SizedBox(height: 16),
          CouponEntry(
            busy: _busy,
            applied: draft?.couponCode,
            onApply: _apply,
            onRemove: _remove,
          ),
          if (_error case final message?)
            _Status(message, colour: HFColors.bookingCancelInk),
          if (_applied case final message?)
            _Status(message, colour: HFColors.bookingOkInk),
          const FlowSectionHead('Price Summary'),
          switch (quote) {
            AsyncData(:final value) => PriceDetails(quote: value),
            AsyncError(:final error) => FlowFailed(
              message: error.toString().replaceFirst('Exception: ', ''),
              onRetry: () => ref.invalidate(bookingQuoteProvider),
            ),
            _ => const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
          },
          const FlowNote(
            text:
                'The discount is the server’s figure, applied to the '
                'booking when you send the request.',
            icon: Icons.verified_outlined,
          ),
        ],
      ),
      bottomNavigationBar: priced
          ? PayFooter(
              label: 'Total payable',
              amount: quote.requireValue.payable,
              cta: 'Continue  →',
              onTap: () => Navigator.of(context).pop(),
            )
          : null,
    );
  }
}

class _Status extends StatelessWidget {
  const _Status(this.message, {required this.colour});

  final String message;
  final Color colour;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(3, 8, 3, 0),
      child: Text(
        message,
        style: TextStyle(
          fontFamily: HFFonts.body,
          fontSize: 9,
          height: 1.5,
          color: colour,
        ),
      ),
    );
  }
}
