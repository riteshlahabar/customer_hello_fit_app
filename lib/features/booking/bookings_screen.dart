import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import 'bookings_controller.dart';
import 'widgets/book_session_button.dart';
import 'widgets/bookings_counts.dart';
import 'widgets/bookings_header.dart';
import 'widgets/bookings_list.dart';
import 'widgets/bookings_tabs.dart';
import 'widgets/refresh_on_return.dart';

/// Page 27, My Bookings — the Bookings tab.
///
/// Sections in the design's order: brand header, title block, the four filter
/// tabs, the three counts, then the cards. No AppBar, for the same reason as
/// page 09: the design's header scrolls away with the content, and the shell
/// owns the bottom nav.
///
/// **Page 28 Upcoming Bookings is the Upcoming tab**, agreed 23-11-2026 —
/// the same list under `status=upcoming`. Page 28's two extra detail cells
/// (LOCATION, DURATION) belong to that design, not this one, so they arrive
/// if and when the client asks for a dedicated screen.
class BookingsScreen extends ConsumerWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // No `SafeArea` here: `CustomerShell` owns the status-bar inset for
    // every tab (client, 27-11-2026 — one app bar for all screens).
    // Stack, not a bare list: `Book Session` floats in the bottom corner
    // (client, 28-11-2026) so it is reachable without scrolling past the
    // cards, and the list pads past it so the last card stays readable.
    return Stack(
      children: [
        RefreshOnReturn(
          onReturn: () => expireBookings(ref),
          child: RefreshIndicator(
            color: HFColors.primary,
            onRefresh: () => refreshBookings(ref),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                20,
                0,
                20,
                HFSpacing.lg + BookSessionButton.reservedHeight,
              ),
              children: const [
                BookingsHeader(),
                BookingsTabs(),
                BookingsCounts(),
                BookingsList(),
              ],
            ),
          ),
        ),
        const Positioned(right: 20, bottom: 16, child: BookSessionButton()),
      ],
    );
  }
}
