import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../features/home/home_controller.dart';
import '../customer_tab.dart';

/// The one app bar every screen in the customer app wears (client,
/// 27-11-2026): *"remove logo from app bar, heading take on app bar … keep
/// app bar and sidebar common for all screen"*.
///
/// It is the instruction the trainer app got on 23-11-2026, applied to the
/// second app, and the reasoning is the same: the mark repeated on every
/// screen and ate the width the heading wants. `HFLogo` is now drawn only by
/// splash, the three intro slides and the login frame — the screens that are
/// the brand rather than a page of it.
///
/// Left: the sidebar button, or a back arrow on a pushed screen — never both,
/// because only one of them can be what "go back" means. Middle: the
/// heading, in the display face, upper-cased, one line, ellipsised. Right:
/// the bell with its unread dot and the profile button, which are page 09's
/// own two controls and keep their behaviour.
class HFCustomerHeader extends ConsumerWidget {
  const HFCustomerHeader({super.key, required this.title, this.onBack});

  /// Upper-cased for drawing; pass it in sentence case.
  final String title;

  /// Set on a pushed screen. Null leaves the sidebar button in its place.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(homeUnreadCountProvider).value ?? 0;

    return Container(
      height: 62,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: const BoxDecoration(
        color: HFColors.ivory,
        border: Border(bottom: BorderSide(color: HFColors.cardLine)),
      ),
      child: Row(
        children: [
          if (onBack case final back?)
            _RoundButton(
              icon: Icons.arrow_back,
              semanticLabel: 'Back',
              onTap: back,
            )
          else
            _RoundButton(
              icon: Icons.menu,
              semanticLabel: 'Menu',
              // `maybeOpenEndDrawer`'s sibling: the Scaffold that owns the
              // drawer is the shell's, and a pushed screen's own Scaffold is
              // the one in context — so each frame supplies its own drawer
              // rather than this button reaching for a distant one.
              onTap: () => Scaffold.of(context).openDrawer(),
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: HFFonts.display,
                // Anton has one weight; asking for a bold silently synthesises
                // one on some Android builds and not others.
                fontWeight: FontWeight.w400,
                fontSize: 21,
                letterSpacing: .3,
                color: HFColors.ink,
              ),
            ),
          ),
          const SizedBox(width: 8),
          _RoundButton(
            icon: Icons.notifications_none,
            semanticLabel: unread > 0
                ? 'Notifications, $unread unread'
                : 'Notifications',
            showDot: unread > 0,
            // Page 44 Notifications is still unbuilt, so the bell carries its
            // badge and does nothing — as it has since 24-11-2026. Honest,
            // and not wired to an invented route.
            onTap: null,
          ),
          const SizedBox(width: 8),
          _RoundButton(
            icon: Icons.person_outline,
            semanticLabel: 'Profile',
            onTap: () => ref
                .read(customerTabProvider.notifier)
                .select(CustomerTab.profile),
          ),
        ],
      ),
    );
  }
}

/// Page 09's `.header button` — a 36px white circle on a hairline.
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
    this.showDot = false,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onTap;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      button: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          height: 36,
          width: 36,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: HFColors.roundBorder),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 18, color: HFColors.ink),
              if (showDot)
                Positioned(
                  right: 6,
                  top: 5,
                  child: Container(
                    height: 7,
                    width: 7,
                    decoration: BoxDecoration(
                      color: HFColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
