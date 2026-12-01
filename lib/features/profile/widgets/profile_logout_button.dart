import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../../auth/auth_controller.dart';

/// Log Out, at the foot of page 40 — the customer app's only way out of a
/// session (client, 27-11-2026).
///
/// The design has no such button and page 48 Settings, where it would have
/// sat, is out of scope; until now `AuthController.logout()` was built and
/// called from nowhere. The client asked for it **here, on the profile screen
/// of the mobile app** — the website already has its own in `AvatarMenu`.
///
/// Signing out flips [authControllerProvider], and `_AuthGate` in `main.dart`
/// is what picks the root screen, so this pushes no route and pops nothing.
/// It also clears the keystore, which is what stops the next launch restoring
/// the session it has just ended.
///
/// Shape, colour and copy are `trainer_app`'s button, not a new design: the
/// trainer app has carried the same one on its own profile tab since
/// 20-11-2026 and the two apps have to agree.
class ProfileLogoutButton extends ConsumerWidget {
  const ProfileLogoutButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(top: HFSpacing.md),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: () => ref.read(authControllerProvider.notifier).logout(),
          style: OutlinedButton.styleFrom(
            backgroundColor: HFColors.logoutWash,
            foregroundColor: HFColors.logoutInk,
            side: const BorderSide(color: HFColors.logoutBorder),
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Text(
            'LOG OUT',
            style: TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: .5,
            ),
          ),
        ),
      ),
    );
  }
}
