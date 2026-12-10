import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/home/home_controller.dart';
import 'header_round_button.dart';

/// The app bar's right-hand pair on every shell tab: the bell, then the
/// three-line menu that opens the shared drawer — the trainer app's order.
class HeaderActions extends ConsumerWidget {
  const HeaderActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(homeUnreadCountProvider).value ?? 0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        HeaderRoundButton(
          icon: Icons.notifications_none,
          semanticLabel: unread > 0
              ? 'Notifications, $unread unread'
              : 'Notifications',
          showDot: unread > 0,
          // Page 44 Notifications is still unbuilt, so the bell carries its
          // badge and does nothing — as it has since 24-11-2026.
          onTap: null,
        ),
        const SizedBox(width: 8),
        HeaderRoundButton(
          icon: Icons.menu,
          semanticLabel: 'Menu',
          // The Scaffold in context is the shell's, which owns the drawer.
          onTap: () => Scaffold.of(context).openDrawer(),
        ),
      ],
    );
  }
}
