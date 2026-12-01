import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../booking/booking_detail_screen.dart';
import 'data/payment_models.dart';
import 'pay_method.dart';
import 'widgets/result_actions.dart';
import 'widgets/result_parts.dart';
import 'widgets/success_facts.dart';

/// **Page 25 Booking Success** — the only screen in this app that says a
/// payment went through, and it says it only on the server's word
/// (`PaymentResult.isCaptured`).
///
/// **The design's "You're Booked!" with a CONFIRMED pill is softened, not
/// decorated.** Payment is what releases the booking to a provider: §4.7 then
/// has the trainer accept or reject each session, and the API answers `verify`
/// with how many were actually offered. So the headline is the payment, the
/// pill is `PAID`, and a line under it says what is still to come. Telling a
/// customer a session is confirmed before a trainer has accepted it is the
/// one thing this screen must not do.
///
/// Two design elements are dropped: the trainer's "★ 4.9" (no rating on the
/// booking payload) and the "sent to your mobile number and email" footnote —
/// §6.8's notifications are real, but which channels fired is not in this
/// response. **Owed to the client.**
class BookingSuccessScreen extends ConsumerWidget {
  const BookingSuccessScreen({
    super.key,
    required this.bookingId,
    required this.result,
    required this.method,
  });

  final String bookingId;
  final PaymentResult result;
  final PayMethod method;

  /// Replaces page 24 — the processing screen must not be left on the stack
  /// for a back gesture to re-enter.
  static Future<void> replace(
    BuildContext context, {
    required String bookingId,
    required PaymentResult result,
    required PayMethod method,
  }) => Navigator.of(context).pushReplacement(
    MaterialPageRoute(
      builder: (_) => BookingSuccessScreen(
        bookingId: bookingId,
        result: result,
        method: method,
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
            const ResultBadge(good: true),
            const ResultHeadline(
              eyebrow: 'Payment successful',
              title: 'Payment Done!',
              body:
                  'Your session is paid for. Your trainer confirms the '
                  'slot next — you will be notified either way.',
            ),
            const SizedBox(height: 22),
            ResultReference(
              label: 'BOOKING ID',
              value: booking.value?.code ?? '—',
            ),
            if (result.invoiceNo case final invoice?)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: ResultReference(
                  label: 'INVOICE',
                  value: invoice,
                  quiet: true,
                ),
              ),
            const SizedBox(height: 18),
            switch (booking) {
              AsyncData(:final value) => SuccessFacts(
                booking: value,
                result: result,
                method: method,
              ),
              AsyncError() => const ResultNote(
                'Your payment went through. We could not load the booking '
                'just now — open it from My Bookings.',
              ),
              _ => const Padding(
                padding: EdgeInsets.symmetric(vertical: 26),
                child: Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            },
            const SizedBox(height: 20),
            ResultActions(
              primaryLabel: 'View My Booking  →',
              onPrimary: () => BookingDetailScreen.push(context, bookingId),
              secondaryLabel: 'Back to Home',
              onSecondary: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
            ),
          ],
        ),
      ),
    );
  }
}
