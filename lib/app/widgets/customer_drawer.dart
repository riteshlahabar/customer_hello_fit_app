import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/hf_logo.dart';
import '../../features/profile/profile_providers.dart';
import '../customer_tab.dart';
import 'pending_screen.dart';

/// The sidebar the client asked for on 27-11-2026, common to every screen.
///
/// **None of the 57 supplied designs draws one**, so unlike every other
/// screen in this app its contents are a proposal rather than a conversion,
/// and the item list is still with the client. Six rows, each leading to a
/// screen that exists or is in this phase of work — nothing here opens onto
/// an invented destination, and the two rows whose screens are not converted
/// yet name the design they are waiting on, as every other unbuilt
/// destination in the app does.
///
/// **Log Out is deliberately not here** (client, 27-11-2026): it lives on the
/// profile screen, and one way out of a session is enough.
///
/// This is also where the logo belongs now. It left the app bar at the
/// client's word, and a drawer header is the one place inside the app where
/// the mark is the content rather than a repeated ornament.
class CustomerDrawer extends ConsumerWidget {
  const CustomerDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(customerProfileProvider).value;

    void goTo(CustomerTab tab) {
      Navigator.of(context).pop();
      ref.read(customerTabProvider.notifier).select(tab);
    }

    void waitOn(String title, String designPage) {
      Navigator.of(context).pop();
      PendingScreen.push(context, title: title, designPage: designPage);
    }

    return Drawer(
      backgroundColor: HFColors.ivory,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: HFSpacing.sm),
          children: [
            _Head(name: profile?.name, mobile: profile?.mobile),
            _Item(
              icon: Icons.person_outline,
              label: 'My Profile',
              onTap: () => goTo(CustomerTab.profile),
            ),
            _Item(
              icon: Icons.calendar_today_outlined,
              label: 'My Bookings',
              onTap: () => goTo(CustomerTab.bookings),
            ),
            _Item(
              icon: Icons.favorite_border,
              label: 'Saved Trainers',
              onTap: () => goTo(CustomerTab.saved),
            ),
            _Item(
              icon: Icons.home_outlined,
              label: 'My Addresses',
              onTap: () => waitOn('My Addresses', 'Page 42 My Addresses'),
            ),
            _Item(
              icon: Icons.notifications_none,
              label: 'Notifications',
              onTap: () => waitOn('Notifications', 'Page 44 Notifications'),
            ),
            _Item(
              icon: Icons.support_agent_outlined,
              label: 'Help & Support',
              // Settled with the client on 27-11-2026 as contact-only, which
              // needs the helpline in `app_settings` and a public read of it
              // — phase 02. Until then it names the design, like the rest.
              onTap: () => waitOn('Help & Support', 'Page 50 Help & Support'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Who is signed in, over the mark. The mobile stands in while the profile
/// read is in flight or has no name yet — the panel always says whose account
/// this is.
class _Head extends StatelessWidget {
  const _Head({this.name, this.mobile});

  final String? name;
  final String? mobile;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HFLogo(height: 38),
          const SizedBox(height: HFSpacing.md),
          Text(
            name?.trim().isNotEmpty == true ? name!.trim() : 'Your account',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: HFColors.ink,
            ),
          ),
          if (mobile case final number? when number.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              number,
              style: const TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 10,
                color: HFColors.muted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      dense: true,
      visualDensity: const VisualDensity(vertical: -1),
      leading: Icon(icon, size: 19, color: HFColors.bodyMuted),
      title: Text(
        label,
        style: const TextStyle(
          fontFamily: HFFonts.body,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: HFColors.ink,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        size: 17,
        color: HFColors.taupe,
      ),
    );
  }
}
