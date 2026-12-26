import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../booking/booking_detail_screen.dart';
import '../booking/flow/widgets/flow_failed.dart';
import '../booking/flow/widgets/flow_parts.dart';
import '../profile/profile_providers.dart';
import 'pay_method.dart';
import 'payment_processing_screen.dart';
import 'payment_providers.dart';
import 'widgets/checkout_bill.dart';
import 'widgets/checkout_parts.dart';
import 'widgets/method_options.dart';
import 'widgets/pay_footer.dart';

/// **Page 22 Checkout** — where page 20's request goes next.
///
/// The booking already exists when this screen opens: page 20's CTA creates
/// it (PENDING_PAYMENT, holding the slot) and §3.7 settles it. So every
/// figure here is the **server's booking**, read back by id, not the draft
/// the flow collected — the draft is cleared at create and a total the app
/// remembered could disagree with what the gateway is about to charge.
///
/// **Two design elements are not drawn.**
///
///   * The `Edit` on Booking Details. There is no route that edits a created
///     booking; §3.6 has cancel, and §3.9 reschedule for the provider. A
///     button that silently did nothing is worse than no button. **Owed.**
///   * The three editable Contact Information fields. The booking is made
///     against the signed-in customer, and `POST /payments/order` prefills
///     the gateway from that profile — per-booking contact details are stored
///     nowhere. The rows are shown as **facts**, with Edit sending the
///     customer to page 41, which does change them.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key, required this.bookingId});

  final String bookingId;

  static Future<void> push(BuildContext context, String bookingId) =>
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => CheckoutScreen(bookingId: bookingId),
        ),
      );

  @override
  ConsumerState<CheckoutScreen> createState() => _State();
}

class _State extends ConsumerState<CheckoutScreen> {
  PayMethod _method = PayMethod.online;

  @override
  Widget build(BuildContext context) {
    final booking = ref.watch(bookingDetailProvider(widget.bookingId));
    final profile = ref.watch(customerProfileProvider);
    final wallet = ref.watch(walletBalanceProvider);
    final payable = booking.value?.payable ?? 0;

    return Scaffold(
      backgroundColor: HFColors.ivory,
      appBar: flowAppBar('Checkout'),
      body: switch (booking) {
        AsyncData(:final value) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            CheckoutBookingCard(booking: value),
            const FlowSectionHead('Contact Information'),
            CheckoutContactCard(profile: profile.value),
            const FlowSectionHead('Payment Option'),
            MethodOptions(
              selected: _method,
              onPick: (method) => setState(() => _method = method),
              payable: value.payable,
              wallet: wallet.value,
            ),
            const FlowSectionHead('Payment Summary'),
            CheckoutBill(booking: value),
            const FlowNote(
              text:
                  'Safe & secure payment. Your card and UPI details are '
                  'entered in the gateway’s own screen — HelloFit never '
                  'receives or stores them.',
              icon: Icons.lock_outline,
            ),
          ],
        ),
        AsyncError(:final error) => Center(child: FlowFailed(message: '$error')),
        _ => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      },
      bottomNavigationBar: PayFooter(
        label: 'Total payable',
        amount: payable,
        cta: 'Pay now  →',
        onTap: booking.hasValue
            ? () => PaymentProcessingScreen.push(
                context,
                bookingId: widget.bookingId,
                method: _method,
                amount: payable,
              )
            : null,
      ),
    );
  }
}
