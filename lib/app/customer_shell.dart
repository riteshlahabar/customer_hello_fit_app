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
class CustomerShell extends ConsumerStatefulWidget {
  const CustomerShell({super.key});

  @override
  ConsumerState<CustomerShell> createState() => _CustomerShellState();
}

/// The bottom bar stays on every screen after login (client, 11-12-2026).
///
/// The tabs are the first route of a navigator nested **inside** this
/// Scaffold's body, so every `Navigator.of(context).push` from a tab
/// (questions, package, trainer, checkout…) lands above the bar instead of
/// covering it. A tab tap pops back to the tabs first; the system back
/// button pops the nested navigator before it leaves the app.
class _CustomerShellState extends ConsumerState<CustomerShell> {
  final _nav = GlobalKey<NavigatorState>();

  void _select(CustomerTab tab) {
    _nav.currentState?.popUntil((route) => route.isFirst);
    ref.read(customerTabProvider.notifier).select(tab);
  }

  @override
  Widget build(BuildContext context) {
    final current = ref.watch(customerTabProvider);

    return Scaffold(
      backgroundColor: HFColors.ivory,
      drawer: CustomerDrawer(shellNav: _nav),
      body: NavigatorPopHandler(
        onPopWithResult: (_) => _nav.currentState?.maybePop(),
        child: Navigator(
          key: _nav,
          onGenerateRoute: (_) =>
              MaterialPageRoute<void>(builder: (_) => const _TabsPage()),
        ),
      ),
      bottomNavigationBar: HFBottomNav(current: current, onSelect: _select),
    );
  }
}

/// The header and the five tab bodies — the nested navigator's first route.
class _TabsPage extends ConsumerWidget {
  const _TabsPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(customerTabProvider);

    // One `SafeArea` for the tabs: the five tab screens carry none of their
    // own, so the status-bar inset is applied exactly once.
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          // In the body rather than `appBar:` so `Scaffold.of(context)` in
          // the menu button finds the shell's Scaffold (and its drawer).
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
