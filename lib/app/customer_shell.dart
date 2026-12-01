import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/tokens.dart';
import '../features/booking/bookings_screen.dart';
import '../features/explore/explore_screen.dart';
import '../features/favourites/saved_screen.dart';
import '../features/home/home_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/support/support_screen.dart';
import 'customer_tab.dart';
import 'widgets/customer_drawer.dart';
import 'widgets/hf_bottom_nav.dart';
import 'widgets/hf_customer_header.dart';

/// The customer app's internal shell — everything behind the OTP.
///
/// **One app bar and one sidebar, for every screen** (client, 27-11-2026).
/// Each tab used to draw its own header: page 09 the logo and two round
/// buttons, pages 27, 40 and 43 the brand bar, page 10 a third arrangement.
/// They are all now this one bar, it carries the tab's heading, and the logo
/// is out of it — the instruction the trainer app got on 23-11-2026.
///
/// The bar is fixed rather than scrolled away with the content, which is what
/// "common to all screens" means and what the designs' own scrolling headers
/// could not do.
class CustomerShell extends ConsumerWidget {
  const CustomerShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(customerTabProvider);

    return Scaffold(
      backgroundColor: HFColors.ivory,
      drawer: const CustomerDrawer(),
      // One `SafeArea` for the whole shell, and it is why the five tab
      // screens no longer carry one of their own: a `SafeArea` around the bar
      // alone removes the status-bar inset for the bar's subtree only, so a
      // sibling body would read the untouched MediaQuery and inset itself a
      // second time — dropping every screen a status bar's height below the
      // hairline.
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // The bar is in the body rather than in `appBar:` so that
            // `Scaffold.of(context)` in the menu button finds this Scaffold.
            HFCustomerHeader(title: current.heading),
            // IndexedStack so a tab keeps its scroll offset and in-flight
            // loads across a switch — bookings and explore depend on it.
            Expanded(
              child: IndexedStack(
                index: current.index,
                children: [for (final tab in CustomerTab.values) _TabBody(tab)],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: HFBottomNav(
        current: current,
        onSelect: ref.read(customerTabProvider.notifier).select,
      ),
    );
  }
}

class _TabBody extends StatelessWidget {
  const _TabBody(this.tab);

  final CustomerTab tab;

  @override
  Widget build(BuildContext context) {
    // Exhaustive since 24-11-2026: all five designed tabs are built, so
    // `PendingTab` is gone. `PendingScreen` stays for the pushed routes
    // whose designs are still outstanding.
    return switch (tab) {
      CustomerTab.home => const HomeScreen(),
      CustomerTab.explore => const ExploreScreen(),
      CustomerTab.bookings => const BookingsScreen(),
      CustomerTab.saved => const SavedScreen(),
      CustomerTab.support => const SupportScreen(),
      CustomerTab.profile => const ProfileScreen(),
    };
  }
}
