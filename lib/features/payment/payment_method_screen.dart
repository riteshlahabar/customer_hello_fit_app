import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/text/money.dart';
import '../../core/theme/tokens.dart';
import '../booking/booking_detail_screen.dart';
import '../booking/flow/widgets/flow_failed.dart';
import '../booking/flow/widgets/flow_parts.dart';
import 'pay_method.dart';
import 'payment_processing_screen.dart';
import 'payment_providers.dart';
import 'widgets/method_options.dart';
import 'widgets/pay_footer.dart';

/// **Page 23 Payment Method** — the way back in for a booking that is already
/// requested and still unpaid.
///
/// Two doors lead here, and both are real: page 27's `Pay Now` on a PENDING
/// card (which stood on a `PendingScreen` stand-in until 28-11-2026), and
/// page 26's `Try Again`. Page 22 covers the same ground for a booking the
/// customer has just created, which is why the method rows are one shared
/// widget rather than two copies.
///
/// The design's UPI ID field and its Cash option are not drawn — see
/// [PayMethod] for why.
class PaymentMethodScreen extends ConsumerStatefulWidget {
  const PaymentMethodScreen({
    super.key,
    required this.bookingId,
    this.initial = PayMethod.online,
  });

  final String bookingId;
  final PayMethod initial;

  static Future<void> push(BuildContext context, String bookingId) =>
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PaymentMethodScreen(bookingId: bookingId),
        ),
      );

  /// Replaces page 26, so Try Again does not stack a failure screen behind
  /// the retry.
  static Future<void> replace(
    BuildContext context, {
    required String bookingId,
    required PayMethod initial,
  }) => Navigator.of(context).pushReplacement(
    MaterialPageRoute(
      builder: (_) => PaymentMethodScreen(
        bookingId: bookingId,
        initial: initial,
      ),
    ),
  );

  @override
  ConsumerState<PaymentMethodScreen> createState() => _State();
}

class _State extends ConsumerState<PaymentMethodScreen> {
  late PayMethod _method = widget.initial;

  @override
  Widget build(BuildContext context) {
    final booking = ref.watch(bookingDetailProvider(widget.bookingId));
    final wallet = ref.watch(walletBalanceProvider);
    final payable = booking.value?.payable ?? 0;
    final paid = booking.value?.paymentStatus == 'PAID';

    return Scaffold(
      backgroundColor: HFColors.ivory,
      appBar: flowAppBar('Payment Method'),
      body: switch (booking) {
        AsyncData() => ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            _AmountHero(amount: payable, paid: paid),
            const FlowSectionHead('Choose a payment option'),
            MethodOptions(
              selected: _method,
              onPick: (method) => setState(() => _method = method),
              payable: payable,
              wallet: wallet.value,
            ),
            const FlowNote(
              text:
                  'Protected payment. HelloFit never stores your card or '
                  'UPI credentials — they are entered in the gateway’s own '
                  'screen, where you also pick UPI, card or net banking.',
              icon: Icons.shield_outlined,
            ),
          ],
        ),
        AsyncError(:final error) => Center(child: FlowFailed(message: '$error')),
        _ => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      },
      bottomNavigationBar: PayFooter(
        label: paid ? 'Already paid' : 'Amount payable',
        amount: payable,
        cta: 'Continue  →',
        onTap: booking.hasValue && !paid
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

/// Page 23's `.amount` block. It also has to say when there is nothing left
/// to pay: the row that sent the customer here may have been read before a
/// webhook settled the booking, and a second payment must not be offered.
class _AmountHero extends StatelessWidget {
  const _AmountHero({required this.amount, required this.paid});

  final double amount;
  final bool paid;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: HFColors.searchFill,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(
            paid ? 'ALREADY PAID' : 'AMOUNT TO PAY',
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 9,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w700,
              color: HFColors.muted,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            rupees(amount),
            style: const TextStyle(
              fontFamily: HFFonts.display,
              fontWeight: FontWeight.w400,
              fontSize: 36,
              color: HFColors.ink,
            ),
          ),
          if (paid)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text(
                'This booking is settled — nothing further is owed.',
                style: TextStyle(
                  fontFamily: HFFonts.body,
                  fontSize: 9,
                  color: HFColors.bookingOkInk,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
