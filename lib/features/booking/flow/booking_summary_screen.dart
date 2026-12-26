import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import 'booking_draft.dart';
import 'booking_flow_providers.dart';
import 'booking_submit.dart';
import 'widgets/flow_failed.dart';
import 'widgets/flow_parts.dart';
import 'widgets/summary_body.dart';

/// Page 20, Booking Summary — the last step before the request is sent.
///
/// The design's footer CTA reads "Proceed to Pay". **It reads "Send Request"
/// here**, because that is what the button does today: `POST /bookings`
/// creates the booking UNPAID and the provider must accept it (§4.7) before
/// there is anything to pay. The payment screens (22-26) are the next leg of
/// this flow; when they land, this button routes into page 22 and the design's
/// own wording comes back with it.
class BookingSummaryScreen extends ConsumerStatefulWidget {
  const BookingSummaryScreen({super.key});

  static Future<void> push(BuildContext context) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const BookingSummaryScreen()));

  @override
  ConsumerState<BookingSummaryScreen> createState() => _State();
}

class _State extends ConsumerState<BookingSummaryScreen> {
  bool _busy = false;

  Future<void> _send() async {
    setState(() => _busy = true);
    await submitBooking(context, ref);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(bookingDraftProvider);
    final quote = ref.watch(bookingQuoteProvider);

    if (draft == null) return const SizedBox.shrink();

    // A quote being read again, or one that failed, still carries the total
    // from before the change. Nothing is sent on that one.
    final priced = quote.hasValue && !quote.isLoading && !quote.hasError;

    return Scaffold(
      backgroundColor: HFColors.ivory,
      appBar: flowAppBar('BOOKING SUMMARY'),
      body: switch (quote) {
        AsyncData(:final value) => SummaryBody(draft: draft, quote: value),
        AsyncError(:final error) => Center(
          child: FlowFailed(
            message: error.toString().replaceFirst('Exception: ', ''),
            onRetry: () => ref.invalidate(bookingQuoteProvider),
          ),
        ),
        _ => const Center(
          child: CircularProgressIndicator(color: HFColors.primary),
        ),
      },
      bottomNavigationBar: priced
          ? _Footer(
              payable: quote.requireValue.payable,
              busy: _busy,
              // The time is gone when somebody else took it: EDIT picks another.
              onSend: draft.hasSlot ? _send : null,
            )
          : null,
    );
  }
}

/// The design's sticky `.footer`: the total on the left, the CTA on the right.
class _Footer extends StatelessWidget {
  const _Footer({
    required this.payable,
    required this.busy,
    required this.onSend,
  });

  final double payable;
  final bool busy;
  final VoidCallback? onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 13, 20, 20),
      decoration: const BoxDecoration(
        color: HFColors.tileFill,
        border: Border(top: BorderSide(color: HFColors.cardLine)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                // A `bottomNavigationBar` is laid out with the full screen
                // height as its loose maximum, so a `max` Column here takes
                // all of it and the body gets 0 px.
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total payable',
                    style: TextStyle(
                      fontFamily: HFFonts.body,
                      fontSize: 9,
                      color: HFColors.muted,
                    ),
                  ),
                  Text(
                    '₹${payable.round()}',
                    style: const TextStyle(
                      fontFamily: HFFonts.display,
                      fontWeight: FontWeight.w400,
                      fontSize: 22,
                      color: HFColors.ink,
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: busy ? null : onSend,
              style: ElevatedButton.styleFrom(
                backgroundColor: HFColors.primary,
                foregroundColor: Colors.white,
                // The app theme sets `Size.fromHeight(52)`: an infinite min width,
                // fatal for a Row child. Keep the height, drop the width.
                minimumSize: const Size(0, 52),
                disabledBackgroundColor: HFColors.primary.withValues(
                  alpha: 0.45,
                ),
                disabledForegroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: busy
                  ? const SizedBox.square(
                      dimension: 15,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.8,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Send Request  →',
                      style: TextStyle(
                        fontFamily: HFFonts.body,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
