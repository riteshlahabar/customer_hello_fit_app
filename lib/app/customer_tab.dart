import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Every destination the shell holds, in the designed order.
///
/// These replace the Phase-1 list in `shells.dart`, whose fourth tab was
/// "Progress" — that pointed at the workout module (pages 34-39), which the
/// client ruled out of scope on 23-11-2026. The designs say Saved.
///
/// **Six entries, five cells.** Page 09's `.bottom-nav` has five, and since
/// 27-11-2026 the fifth is Support rather than Profile; Profile is still a
/// destination of the shell, reached from the app bar and the sidebar, so it
/// stays in this enum and [inBottomNav] is what decides who draws it.
///
/// **Explore is first and is the tab the shell opens on** (client,
/// 10-12-2026): it leads with the service cards, so booking starts there.
enum CustomerTab {
  explore('Explore', Icons.search, 'Explore Services'),
  home('Home', Icons.home_outlined, 'HelloFit'),
  bookings('Bookings', Icons.calendar_today_outlined, 'My Bookings'),
  saved('Saved', Icons.favorite_border, 'Saved Trainers'),

  /// **Support, not Profile** (client, 27-11-2026): *"instead profile icon at
  /// bottom navigation bar give support menu, because profile menu already
  /// given in app bar"*. Profile is still a destination — the app bar's own
  /// button and the sidebar both open it — it simply no longer takes a cell
  /// of the bottom bar as well.
  support('Support', Icons.support_agent_outlined, 'Help & Support'),

  /// Reached from the app bar, the sidebar and page 09's stat tiles. It keeps
  /// its place in this enum because `CustomerShell`'s `IndexedStack` is keyed
  /// by it; it is simply not drawn in the bottom bar.
  profile('Profile', Icons.person_outline, 'My Profile');

  const CustomerTab(this.label, this.icon, this.heading);

  /// The word under the icon in the bottom bar.
  final String label;
  final IconData icon;

  /// What the app bar reads (client, 27-11-2026: the heading goes in the
  /// bar). Each is that screen's own design heading, so the bar says what the
  /// body used to — except Home, whose design has a greeting rather than a
  /// heading, and which therefore carries the product name instead.
  final String heading;

  /// The five cells page 09 draws. Profile is the one destination that is not
  /// one of them (client, 27-11-2026) — it has the app bar's button instead.
  bool get inBottomNav => this != CustomerTab.profile;

  /// In bottom-bar order, which is the enum's order minus Profile.
  static List<CustomerTab> get navItems =>
      values.where((tab) => tab.inBottomNav).toList();
}

/// Which tab is showing. A provider rather than a callback chain, because
/// page 09 switches tabs from five different places — the search box, the
/// hero button, both "View all" links and the header's profile button.
class CustomerTabController extends Notifier<CustomerTab> {
  @override
  CustomerTab build() => CustomerTab.explore;

  void select(CustomerTab tab) => state = tab;
}

final customerTabProvider =
    NotifierProvider<CustomerTabController, CustomerTab>(
      CustomerTabController.new,
    );
