import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/customer_tab.dart';
import '../../core/theme/tokens.dart';
import '../booking/booking_detail_screen.dart';
import 'widgets/failed_facts.dart';
import 'widgets/result_actions.dart';
import 'widgets/result_parts.dart';

/// Page 26's layout for the answers that are neither paid nor failed: the
/// gateway holds the money and has not captured it yet (`PAYMENT_PENDING`),
/// or it came after the hold and is sent back (`PAYMENT_REFUNDED`).
///
/// **Nothing here pays again.** The way on is My Bookings, and the back
/// button goes there too: behind this page is the one with Pay now.
class PaymentPendingScreen extends ConsumerWidget {
  const PaymentPendingScreen({
    super.key,
    required this.bookingId,
    required this.message,
    required this.refunded,
    required this.amount,
    required this.methodLabel,
    this.paymentId,
  });

  final String bookingId;

  /// The server's own words.
  final String message;
  final bool refunded;
  final double amount;
  final String methodLabel;
  final String? paymentId;

  void _leave(BuildContext context, WidgetRef ref, CustomerTab tab) {
    ref.read(customerTabProvider.notifier).select(tab);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booking = ref.watch(bookingDetailProvider(bookingId));

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _leave(context, ref, CustomerTab.bookings);
      },
      child: Scaffold(
        backgroundColor: HFColors.ivory,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 30, 20, 24),
            children: [
              const ResultBadge.pending(),
              ResultHeadline(
                eyebrow: refunded ? 'Booking not confirmed' : 'Payment pending',
                title: refunded ? 'Payment Refunded' : 'Confirming Payment',
                body: message,
              ),
              const SizedBox(height: 20),
              ResultNote(
                refunded
                    ? 'This booking cannot be paid again. To train at another '
                          'time, please make a new booking.'
                    : 'You do not need to do anything. My Bookings shows the '
                          'booking as paid once the payment is confirmed.',
                icon: Icons.info_outline,
              ),
              const SizedBox(height: 14),
              FailedFacts.pending(
                status: refunded ? 'REFUNDED' : 'PENDING',
                reference: booking.value?.code,
                amount: amount,
                methodLabel: methodLabel,
                paymentId: paymentId,
              ),
              const SizedBox(height: 20),
              ResultActions(
                primaryLabel: 'My Bookings  →',
                onPrimary: () => _leave(context, ref, CustomerTab.bookings),
                secondaryLabel: 'Contact Support',
                onSecondary: () => _leave(context, ref, CustomerTab.support),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
