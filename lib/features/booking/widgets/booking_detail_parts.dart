import 'package:flutter/material.dart';

import '../../../core/dates/hf_date.dart';
import '../../../core/theme/tokens.dart';
import '../data/booking_detail_models.dart';
import '../data/booking_session_models.dart';

/// The pieces page 29 is made of, kept out of the screen file.

/// The booking reference and what it is costing, over a colour that says
/// which state it is in.
class BookingDetailHead extends StatelessWidget {
  const BookingDetailHead({super.key, required this.detail});

  final BookingDetail detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: HFColors.searchFill,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'BOOKING ID · ${detail.code}',
                  style: const TextStyle(
                    fontFamily: HFFonts.body,
                    fontSize: 9,
                    color: HFColors.muted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  detail.serviceName,
                  style: const TextStyle(
                    fontFamily: HFFonts.body,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: HFColors.ink,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '₹${detail.payable.round()}',
            style: const TextStyle(
              fontFamily: HFFonts.display,
              fontWeight: FontWeight.w400,
              fontSize: 21,
              color: HFColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// Who the session is with. "Awaiting provider" is a real state, not a gap:
/// §4.7 has the provider accept a direct request.
class BookingTrainerRow extends StatelessWidget {
  const BookingTrainerRow({super.key, required this.session});

  final BookingSessionRow? session;

  @override
  Widget build(BuildContext context) {
    final url = session?.instructorPhotoUrl;
    final placeholder = Container(
      color: HFColors.taupe,
      alignment: Alignment.center,
      child: const Icon(Icons.person, size: 22, color: Colors.white),
    );

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: HFColors.cardFill,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: HFColors.cardBorder),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: SizedBox(
              height: 44,
              width: 44,
              child: url == null || url.isEmpty
                  ? placeholder
                  : Image.network(
                      url,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => placeholder,
                    ),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'YOUR TRAINER',
                  style: TextStyle(
                    fontFamily: HFFonts.body,
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .9,
                    color: HFColors.softMuted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  session?.instructorName ?? 'Awaiting provider',
                  style: const TextStyle(
                    fontFamily: HFFonts.body,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: HFColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BookingSectionHead extends StatelessWidget {
  const BookingSectionHead(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 9),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: HFFonts.display,
          fontWeight: FontWeight.w400,
          fontSize: 18,
          color: HFColors.ink,
        ),
      ),
    );
  }
}

/// The design's two-up `.info` grid.
class BookingFactGrid extends StatelessWidget {
  const BookingFactGrid({super.key, required this.facts});

  final List<(String label, String value)> facts;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 9,
      runSpacing: 9,
      children: [
        for (final fact in facts)
          LayoutBuilder(
            builder: (context, _) => _Fact(label: fact.$1, value: fact.$2),
          ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    // Two to a row, minus the 9px gap — the design's grid, without needing a
    // GridView inside a ListView.
    final width = (MediaQuery.sizeOf(context).width - 40 - 9) / 2;

    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: HFColors.panelSoft,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: HFColors.cardLine),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 8,
                fontWeight: FontWeight.w700,
                letterSpacing: .8,
                color: HFColors.softMuted,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                height: 1.4,
                color: HFColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BookingNote extends StatelessWidget {
  const BookingNote({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: HFColors.panelSoft,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: HFColors.primary),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 10,
                height: 1.6,
                color: HFColors.bodyMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One occurrence, with its own state — a package's sessions are cancelled
/// and completed one at a time, so the booking's chip cannot speak for them.
class BookingSessionTile extends StatelessWidget {
  const BookingSessionTile({super.key, required this.session});

  final BookingSessionRow session;

  @override
  Widget build(BuildContext context) {
    final date = session.sessionDate;
    final (wash, ink) = switch (session.status) {
      'COMPLETED' => (HFColors.bookingOkWash, HFColors.bookingOkInk),
      final s when s.startsWith('CANCELLED_') || s.startsWith('NO_SHOW_') => (
        HFColors.bookingCancelWash,
        HFColors.bookingCancelInk,
      ),
      _ => (HFColors.bookingPendingWash, HFColors.bookingPendingInk),
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: HFColors.listCardFill,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: HFColors.listCardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  // dd-mm-yyyy, hard rule 4.
                  date == null
                      ? 'Session ${session.sequence}'
                      : HfDate.format(date),
                  style: const TextStyle(
                    fontFamily: HFFonts.body,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: HFColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  session.slotLabel,
                  style: const TextStyle(
                    fontFamily: HFFonts.body,
                    fontSize: 9,
                    color: HFColors.muted,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: wash,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              session.status.replaceAll('_', ' '),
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

/// What the booking cost, broken out. Every figure is one the server
/// computed and froze onto the booking.
class BookingMoneyBlock extends StatelessWidget {
  const BookingMoneyBlock({super.key, required this.detail});

  final BookingDetail detail;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const BookingSectionHead('Payment'),
        _Line(label: 'Tax', value: detail.tax),
        if (detail.discount > 0)
          _Line(label: 'Discount', value: -detail.discount),
        _Line(label: 'Total paid', value: detail.payable, bold: true),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, this.bold = false});

  final String label;
  final double value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final weight = bold ? FontWeight.w700 : FontWeight.w500;

    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 10,
                fontWeight: weight,
                color: bold ? HFColors.ink : HFColors.bodyMuted,
              ),
            ),
          ),
          Text(
            '₹${value.round()}',
            style: TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 11,
              fontWeight: weight,
              color: HFColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
