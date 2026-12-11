import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../features/profile/addresses_screen.dart';
import '../../features/profile/edit_profile_screen.dart';
import '../../features/profile/profile_providers.dart';
import '../../features/profile/widgets/profile_logout_button.dart';
import '../customer_tab.dart';
import 'drawer_parts.dart';
import 'pending_screen.dart';

/// The one sidebar, shared by every shell tab and opened from the app bar's
/// three-line button (client, 27-11-2026; moved beside the bell 10-12-2026).
///
/// **The Profile screen's menu lives here since 10-12-2026** (client): Edit
/// Profile and Log Out moved off page 40 into this list, and Profile left the
/// bottom bar for good. Every destination is a screen that already existed —
/// only the way in moved. Notifications still names its unbuilt design.
class CustomerDrawer extends ConsumerWidget {
  const CustomerDrawer({super.key, this.shellNav});

  /// The shell's nested navigator, so a screen opened from here keeps the
  /// bottom bar (client, 11-12-2026). The drawer itself sits on the root one.
  final GlobalKey<NavigatorState>? shellNav;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(customerProfileProvider).value;

    void goTo(CustomerTab tab) {
      Navigator.of(context).pop();
      shellNav?.currentState?.popUntil((route) => route.isFirst);
      ref.read(customerTabProvider.notifier).select(tab);
    }

    void push(void Function(BuildContext) open) {
      // The drawer's context dies with the pop; the navigator does not.
      final nav = Navigator.of(context)..pop();
      open((shellNav?.currentState ?? nav).context);
    }

    return Drawer(
      backgroundColor: HFColors.ivory,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: HFSpacing.sm),
          children: [
            DrawerHead(name: profile?.name, mobile: profile?.mobile),
            DrawerItem(
              icon: Icons.person_outline,
              label: 'My Profile',
              onTap: () => goTo(CustomerTab.profile),
            ),
            DrawerItem(
              icon: Icons.edit_outlined,
              label: 'Edit Profile',
              // Page 41 edits the loaded row, so it waits for the profile.
              onTap: profile == null
                  ? null
                  : () => push((c) => EditProfileScreen.push(c, profile)),
            ),
            DrawerItem(
              icon: Icons.calendar_today_outlined,
              label: 'My Bookings',
              onTap: () => goTo(CustomerTab.bookings),
            ),
            DrawerItem(
              icon: Icons.favorite_border,
              label: 'Saved Trainers',
              onTap: () => goTo(CustomerTab.saved),
            ),
            DrawerItem(
              icon: Icons.home_outlined,
              label: 'My Addresses',
              onTap: () => push(AddressesScreen.push),
            ),
            DrawerItem(
              icon: Icons.notifications_none,
              label: 'Notifications',
              onTap: () => push(
                (c) => PendingScreen.push(
                  c,
                  title: 'Notifications',
                  designPage: 'Page 44 Notifications',
                ),
              ),
            ),
            DrawerItem(
              icon: Icons.support_agent_outlined,
              label: 'Help & Support',
              onTap: () => goTo(CustomerTab.support),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(18, 6, 18, 0),
              child: ProfileLogoutButton(),
            ),
          ],
        ),
      ),
    );
  }
}
