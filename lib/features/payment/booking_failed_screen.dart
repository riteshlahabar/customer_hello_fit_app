import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../booking/booking_detail_screen.dart';
import '../../app/customer_tab.dart';
import 'pay_method.dart';
import 'payment_method_screen.dart';
import 'widgets/failed_facts.dart';
import 'widgets/result_actions.dart';
import 'widgets/result_parts.dart';

/// **Page 26 Booking Failed** — the honest end of a settlement that did not
/// capture.
///
/// **The design's "your booking has not been charged successfully" is not
/// repeated as a promise.** The app cannot know that: `verify` can fail after
/// the gateway took the money, which is exactly why the server reconciles
/// through the webhook. So the copy says what is true — if an amount was
/// debited it is reversed or reconciled — and never that nothing was charged.
///
/// The design's `Transaction ID` is shown only when there is one: a failure
/// before `POST /payments/order` has no payment row to name.
///
/// **The booking is not lost.** It stays unpaid in My Bookings with its own
/// Pay Now, so `Try Again` re-enters the method screen for the same booking
/// rather than rebuilding the request from scratch.
class BookingFailedScreen extends ConsumerWidget {
  const BookingFailedScreen({
    super.key,
    required this.bookingId,
    required this.message,
    required this.amount,
    required this.methodLabel,
    this.paymentId,
  });

  final String bookingId;
  final String message;
  final double amount;
  final String methodLabel;
  final String? paymentId;

  static Future<void> replace(
    BuildContext context, {
    required String bookingId,
    required String message,
    required double amount,
    required String methodLabel,
    String? paymentId,
  }) => Navigator.of(context).pushReplacement(
    MaterialPageRoute(
      builder: (_) => BookingFailedScreen(
        bookingId: bookingId,
        message: message,
        amount: amount,
        methodLabel: methodLabel,
        paymentId: paymentId,
      ),
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booking = ref.watch(bookingDetailProvider(bookingId));

    return Scaffold(
      backgroundColor: HFColors.ivory,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 30, 20, 24),
          children: [
            const ResultBadge(good: false),
            const ResultHeadline(
              eyebrow: 'Payment not completed',
              title: 'Payment Failed',
              body:
                  'We could not complete your payment. Your booking is '
                  'still held — you can try again.',
            ),
            const SizedBox(height: 20),
            ResultNote(
              'What you can do: check your payment details or choose another '
              'option. If an amount was debited, your bank or HelloFit will '
              'reverse it — keep the reference below.',
              icon: Icons.error_outline,
            ),
            const SizedBox(height: 14),
            FailedFacts(
              reference: booking.value?.code,
              amount: amount,
              methodLabel: methodLabel,
              reason: message,
              paymentId: paymentId,
            ),
            const SizedBox(height: 20),
            ResultActions(
              primaryLabel: 'Try Again  →',
              onPrimary: () => PaymentMethodScreen.replace(
                context,
                bookingId: bookingId,
                initial: methodLabel == PayMethod.wallet.title
                    ? PayMethod.wallet
                    : PayMethod.online,
              ),
              secondaryLabel: 'View My Booking',
              onSecondary: () => BookingDetailScreen.push(context, bookingId),
              tertiaryLabel: 'Contact Support',
              onTertiary: () {
                // Support is a tab, not a route: land on it rather than
                // push a second copy of the screen the shell already owns.
                ref.read(customerTabProvider.notifier).select(
                  CustomerTab.support,
                );
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
            ),
          ],
        ),
      ),
    );
  }
}
