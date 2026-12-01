import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../start/booking_start_screen.dart';

/// Page 27's `Book Session` CTA — a small pill in the bottom corner
/// (client, 28-11-2026).
///
/// **It is the booking flow's only entry point.** The flow's first screen is
/// the service and package picker — the website's order, service then package
/// then trainer (client, 28-11-2026) — and page 15's per-service `BOOK` was
/// deleted the same day, so there is no other door.
///
/// It replaced a full-width pinned bar on the client's word (28-11-2026):
/// small, cornered and **no trailing arrow**, so it costs the list no height
/// and still sits above the fold however long the history is. It floats over
/// the list rather than sitting in a row of its own; the list carries the
/// matching bottom padding so the last card clears it. The shell's bottom nav
/// owns the bottom inset, so there is no `SafeArea` here.
class BookSessionButton extends StatelessWidget {
  const BookSessionButton({super.key});

  /// What the list must leave clear beneath the last card.
  static const reservedHeight = 60.0;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(11),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33E33E29),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: HFColors.primary,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          onTap: () => BookingStartScreen.push(context),
          borderRadius: BorderRadius.circular(11),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Text(
              'Book Session',
              style: TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
