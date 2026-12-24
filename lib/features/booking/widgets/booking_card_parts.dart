import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../booking_status.dart';
import '../data/booking_detail_models.dart';
import '../data/booking_session_models.dart';

/// `.top` — the booking reference and its status chip.
class BookingCardTop extends StatelessWidget {
  const BookingCardTop({super.key, required this.booking, required this.chip});

  final BookingSummary booking;
  final BookingChip chip;

  @override
  Widget build(BuildContext context) {
    final (wash, ink) = chipColoursFor(chip);

    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'BOOKING ID · ${booking.code}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 9,
                color: HFColors.muted,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: wash,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              chip.label,
              style: TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 8,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The course, over the trainer who gives it (client, 24-12-2026).
class BookingCardCourse extends StatelessWidget {
  const BookingCardCourse({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        name,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontFamily: HFFonts.body,
          fontSize: 13,
          height: 1.3,
          fontWeight: FontWeight.w700,
          color: HFColors.ink,
        ),
      ),
    );
  }
}

/// `.trainer` — the provider's photograph, name and the session's length.
class BookingCardTrainer extends StatelessWidget {
  const BookingCardTrainer({
    super.key,
    required this.booking,
    required this.session,
  });

  final BookingSummary booking;

  /// The session the card shows, whose trainer this is.
  final BookingSessionRow? session;

  @override
  Widget build(BuildContext context) {
    final url = session?.instructorPhotoUrl;
    final placeholder = Container(
      color: HFColors.taupe,
      alignment: Alignment.center,
      child: const Icon(Icons.person, size: 24, color: Colors.white),
    );

    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            height: 48,
            width: 48,
            child: url == null || url.isEmpty
                ? placeholder
                : Image.network(
                    url,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => placeholder,
                  ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                // §4.7: the customer picks a provider and the provider then
                // accepts. Until that happens there is no name to show, and
                // the design has no such state.
                session?.instructorName ?? 'Awaiting provider',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: HFFonts.body,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: HFColors.ink,
                ),
              ),
              // The design draws the trainer's job title here; the API has no
              // such field. Owed to the client.
              Text(
                '${booking.durationMin} minutes',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: HFFonts.body,
                  fontSize: 9,
                  color: HFColors.muted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The chip's own ink, as the card's left edge uses it (client, 27-11-2026).
///
/// One mapping, read by both the chip and the stripe, so the two can never
/// disagree about what colour a state is.
(Color wash, Color ink) chipColoursFor(BookingChip chip) => switch (chip) {
  BookingChip.confirmed ||
  BookingChip.completed => (HFColors.bookingOkWash, HFColors.bookingOkInk),
  BookingChip.pending => (
    HFColors.bookingPendingWash,
    HFColors.bookingPendingInk,
  ),
  BookingChip.cancelled => (
    HFColors.bookingCancelWash,
    HFColors.bookingCancelInk,
  ),
};

Color chipInkFor(BookingChip chip) => chipColoursFor(chip).$2;
