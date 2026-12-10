import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../customer_tab.dart';
import 'header_actions.dart';
import 'header_avatar.dart';
import 'header_round_button.dart';

/// The one app bar every shell tab wears (client, 27-11-2026): heading in the
/// bar, no logo.
///
/// Left: the customer's photo on every tab (client, 10-12-2026 — Home first,
/// then every header), which opens My Profile; on a pushed screen, a back
/// arrow instead. Middle: the heading. Right:
/// [HeaderActions] — the bell, then the three-line menu that opens the shared
/// drawer, as in the trainer app (client, 10-12-2026).
class HFCustomerHeader extends ConsumerWidget {
  const HFCustomerHeader({super.key, required this.title, this.onBack});

  /// Upper-cased for drawing; pass it in sentence case.
  final String title;

  /// Set on a pushed screen; draws a back arrow on the left.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      height: 62,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: const BoxDecoration(
        color: HFColors.ivory,
        border: Border(bottom: BorderSide(color: HFColors.cardLine)),
      ),
      child: Row(
        children: [
          if (onBack case final back?) ...[
            HeaderRoundButton(
              icon: Icons.arrow_back,
              semanticLabel: 'Back',
              onTap: back,
            ),
            const SizedBox(width: 10),
          ] else ...[
            HeaderAvatar(
              onTap: () => ref
                  .read(customerTabProvider.notifier)
                  .select(CustomerTab.profile),
            ),
            const SizedBox(width: 10),
          ],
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
          const HeaderActions(),
        ],
      ),
    );
  }
}
