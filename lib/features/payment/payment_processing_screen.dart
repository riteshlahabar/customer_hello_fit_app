import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../booking/booking_detail_screen.dart';
import '../booking/bookings_controller.dart';
import '../booking/data/booking_repository.dart';
import 'booking_failed_screen.dart';
import 'booking_success_screen.dart';
import 'gateway/razorpay_gateway.dart';
import 'pay_method.dart';
import 'pay_runner.dart';
import 'payment_pending_screen.dart';
import 'payment_providers.dart';
import 'widgets/processing_body.dart';

/// **Page 24 Payment Processing** — the screen that actually settles.
///
/// It owns the sequence rather than the screen before it, because the design
/// says "do not close this screen, refresh or press the back button": the
/// route is `canPop: false` while the payment is in flight, and the gateway
/// listeners live and die with this screen's state.
///
/// It never stays. Every path replaces it: page 25 on a capture, page 26 on a
/// failure, [PaymentPendingScreen] when the money is held or sent back, and a plain pop when the customer dismissed the gateway sheet —
/// a dismissal is not a failure to report, so it goes back to the method
/// screen instead of accusing the bank.
class PaymentProcessingScreen extends ConsumerStatefulWidget {
  const PaymentProcessingScreen({
    super.key,
    required this.bookingId,
    required this.method,
    required this.amount,
  });

  final String bookingId;
  final PayMethod method;
  final double amount;

  static Future<void> push(
    BuildContext context, {
    required String bookingId,
    required PayMethod method,
    required double amount,
  }) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => PaymentProcessingScreen(
        bookingId: bookingId,
        method: method,
        amount: amount,
      ),
    ),
  );

  @override
  ConsumerState<PaymentProcessingScreen> createState() => _State();
}

class _State extends ConsumerState<PaymentProcessingScreen> {
  final _gateway = RazorpayGateway();
  bool _running = true;

  @override
  void initState() {
    super.initState();
    // After the first frame: the gateway sheet is a platform view, and
    // opening it inside `initState` races the route's own animation.
    WidgetsBinding.instance.addPostFrameCallback((_) => _settle());
  }

  @override
  void dispose() {
    _gateway.dispose();
    super.dispose();
  }

  Future<void> _settle() async {
    final outcome = await runPayment(
      ref: ref,
      bookingId: widget.bookingId,
      method: widget.method,
      gateway: _gateway,
    );

    if (!mounted) return;
    setState(() => _running = false);

    // Whatever happened, the lists and the booking are stale now: a capture
    // moves the row out of Pending, and a failure may have changed nothing
    // but the payment row behind it.
    _invalidate();

    switch (outcome) {
      case PaidOutcome(:final result):
        await BookingSuccessScreen.replace(
          context,
          bookingId: widget.bookingId,
          result: result,
          method: widget.method,
        );

      case PendingOutcome(
        :final message,
        :final refunded,
        :final paymentId,
        :final methodLabel,
      ):
        await Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => PaymentPendingScreen(
              bookingId: widget.bookingId,
              message: message,
              refunded: refunded,
              amount: widget.amount,
              paymentId: paymentId,
              methodLabel: methodLabel,
            ),
          ),
        );

      case FailedOutcome(cancelled: true):
        Navigator.of(context).pop();

      case FailedOutcome(
        :final message,
        :final paymentId,
        :final methodLabel,
      ):
        await BookingFailedScreen.replace(
          context,
          bookingId: widget.bookingId,
          message: message,
          amount: widget.amount,
          paymentId: paymentId,
          methodLabel: methodLabel ?? widget.method.title,
        );
    }
  }

  void _invalidate() {
    ref.invalidate(bookingDetailProvider(widget.bookingId));
    ref.invalidate(walletBalanceProvider);
    for (final filter in BookingFilter.values) {
      ref.invalidate(bookingsProvider(filter));
    }
    ref.invalidate(bookingsProvider(null));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_running,
      child: Scaffold(
        backgroundColor: HFColors.ivory,
        body: SafeArea(
          child: ProcessingBody(
            amount: widget.amount,
            method: widget.method,
          ),
        ),
      ),
    );
  }
}
