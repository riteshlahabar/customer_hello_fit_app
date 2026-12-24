import 'package:flutter/material.dart';

import '../../../app/widgets/pending_screen.dart';
import '../../../core/theme/tokens.dart';
import '../../payment/payment_method_screen.dart';
import '../../questionnaire/presentation/widgets/questionnaire_prompt.dart';
import '../booking_detail_screen.dart';
import '../booking_status.dart';
import '../data/booking_detail_models.dart';
import '../session_counts.dart';
import 'booking_card_details.dart';
import 'booking_card_parts.dart';
import 'session_code_card.dart';
import 'session_count_labels.dart';

/// Page 27's `.card` — one booking.
///
/// **Every action leads to an unbuilt design**: Details is page 29, and the
/// orange button is page 32, 23 or 53 depending on the chip. Each routes to a
/// stand-in naming its page rather than to a screen invented here; the
/// stand-ins go as those four land.
class BookingCard extends StatelessWidget {
  const BookingCard({super.key, required this.booking});

  final BookingSummary booking;

  @override
  Widget build(BuildContext context) {
    final chip = bookingChipFor(booking);
    final session = shownSession(booking.sessions);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      // The state in colour as well as in words (client, 27-11-2026): a 4px
      // edge in the chip's own ink, so a glance down the list separates what
      // is paid from what is owed. The three washes are page 27's own
      // `.status` colours, not new ones.
      //
      // **A stripe, not a `BorderSide`.** A `Border` whose four sides differ
      // in colour cannot carry a `borderRadius` — Flutter asserts
      // "a borderRadius can only be given on borders with uniform colors"
      // while painting, and because the assertion fires in `paint` the whole
      // list paints nothing: the cards vanish rather than merely losing the
      // edge. So the border stays uniform and the colour is a 4px child
      // clipped to the same 18 radius.
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            color: HFColors.listCardFill,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: HFColors.listCardBorder),
          ),
          // A `Stack` and not a stretched `Row`: the card lives in a list, so
          // its height is unbounded while it lays out, and
          // `CrossAxisAlignment.stretch` would hand the stripe `h=Infinity`.
          // The content is the only unpositioned child, so it sizes the card
          // and the stripe then spans whatever height that came to.
          child: Stack(
            children: [
              Padding(
                // 13 all round, plus the stripe's 4 on the left so the text
                // keeps the design's inset from the fill, not from the edge.
                padding: const EdgeInsets.fromLTRB(17, 13, 13, 13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BookingCardTop(booking: booking, chip: chip),
                    BookingCardCourse(name: booking.serviceName),
                    BookingCardTrainer(booking: booking, session: session),
                    if (booking.sessions.length > 1)
                      SessionCountLabels(
                        counts: SessionCounts.of(booking.sessions),
                      ),
                    // Client, 22-12-2026: highlighted until answered.
                    if (booking.afterBookingDue &&
                        chip != BookingChip.cancelled &&
                        chip != BookingChip.completed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 11),
                        child: QuestionnairePrompt(
                          bookingId: booking.id,
                          categoryId: booking.categoryId,
                          answered: false,
                          cancelled: false,
                        ),
                      ),
                    // Client, 27-11-2026: the code has to be readable
                    // without opening the booking. The shown session's own.
                    SessionCodeCard(sessions: [?session], compact: true),
                    BookingCardDetails(session: session),
                    _Bottom(booking: booking, chip: chip),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 4,
                child: ColoredBox(color: chipInkFor(chip)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `.bottom` — the payable figure and the one or two actions.
class _Bottom extends StatelessWidget {
  const _Bottom({required this.booking, required this.chip});

  final BookingSummary booking;
  final BookingChip chip;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            '₹${booking.payable.round()}',
            style: const TextStyle(
              fontFamily: HFFonts.display,
              fontWeight: FontWeight.w400,
              fontSize: 20,
              color: HFColors.ink,
            ),
          ),
        ),
        _Action(
          label: 'Details',
          primary: false,
          // Page 29 is built as of 27-11-2026 — the stand-in is gone.
          onTap: () => BookingDetailScreen.push(context, booking.id),
        ),
        if (chip.actionLabel case final label?)
          Padding(
            padding: const EdgeInsets.only(left: 7),
            child: _Action(
              label: label,
              primary: true,
              // Pay Now is live as of 28-11-2026: page 23 takes the method
              // and page 24 settles it. The other two actions still name an
              // unbuilt design (53 Submit Review, 32 Session Details).
              onTap: () => chip == BookingChip.pending
                  ? PaymentMethodScreen.push(context, booking.id)
                  : PendingScreen.push(
                      context,
                      title: label,
                      designPage: chip.actionDesignPage!,
                    ),
            ),
          ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.label,
    required this.primary,
    required this.onTap,
  });

  final String label;
  final bool primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: primary ? HFColors.primary : HFColors.panelSoft,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: primary ? HFColors.primary : HFColors.actionBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: HFFonts.body,
            fontSize: 9,
            fontWeight: FontWeight.w600,
            color: primary ? Colors.white : HFColors.actionInk,
          ),
        ),
      ),
    );
  }
}
