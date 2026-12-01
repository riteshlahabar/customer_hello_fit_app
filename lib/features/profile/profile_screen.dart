import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/hf_page_title.dart';
import 'data/profile_models.dart';
import 'edit_profile_screen.dart';
import 'profile_providers.dart';
import 'widgets/profile_edit_button.dart';
import 'widgets/profile_identity.dart';
import 'widgets/profile_logout_button.dart';
import 'widgets/profile_personal_info.dart';
import 'widgets/profile_stats.dart';

/// Page 40, My Profile — the Profile tab.
///
/// Sections, in the design's order minus the pieces the client moved on
/// 27-11-2026: the eyebrow row with EDIT PROFILE, the identity panel with a
/// real photograph, the three stat tiles, Personal Information — which now
/// carries the address — and Log Out. **The Account card is deleted**: Saved
/// Trainers is in the sidebar and My Addresses is a row above.
///
/// **The design's "My Fitness" section is not drawn.** Its two rows are
/// Fitness Goals (page 34) and Workout Progress (page 38) — the workout
/// programme module, which the client ruled out of scope on 23-11-2026
/// (bucket D: no PDF section, no tables, no endpoints). There is nothing
/// behind either row and nothing to link them to.
///
/// **Log Out is the one thing here the design does not draw** (client,
/// 27-11-2026, for this screen of this app specifically — the website has
/// had its own in `AvatarMenu` all along). It closes the question open since
/// 24-11: page 48 Settings, where a sign-out would have sat, is out of
/// scope, so until now `AuthController.logout()` was built and called from
/// nowhere and the app had no way out of a session. It is drawn on the
/// failed state too — a customer whose profile will not load is exactly the
/// one who needs to sign out.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(customerProfileProvider);

    // No `SafeArea` here: `CustomerShell` owns the status-bar inset for
    // every tab (client, 27-11-2026 — one app bar for all screens).
    return RefreshIndicator(
      color: HFColors.primary,
      onRefresh: () async {
        ref.invalidate(customerProfileProvider);
        ref.invalidate(defaultLocationLabelProvider);
        await ref.read(customerProfileProvider.future);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, HFSpacing.lg),
        children: [
          HFPageTitle(
            eyebrow: 'YOUR ACCOUNT',
            // Page 41 Edit Profile is unbuilt; the button names it rather
            // than doing nothing.
            trailing: ProfileEditButton(
              onTap: () => switch (profile) {
                // Page 41 needs the row it is editing, so the button is live
                // only once the profile has loaded.
                AsyncData(:final value) => EditProfileScreen.push(
                  context,
                  value,
                ),
                _ => null,
              },
            ),
          ),
          ...switch (profile) {
            AsyncData(:final value) => _body(value),
            AsyncError(:final error) => [
              _Failed(
                message: error.toString(),
                onRetry: () => ref.invalidate(customerProfileProvider),
              ),
              // The way out has to survive a failed read, or the one
              // customer who cannot load their profile is also the one
              // who cannot sign out of the account.
              const ProfileLogoutButton(),
            ],
            // The whole screen is this one payload, so it waits as a whole
            // rather than drawing empty rows that then fill in.
            _ => const [
              Padding(
                padding: EdgeInsets.only(top: HFSpacing.xl),
                child: Center(
                  child: CircularProgressIndicator(color: HFColors.primary),
                ),
              ),
            ],
          },
        ],
      ),
    );
  }

  List<Widget> _body(CustomerProfile profile) => [
    ProfileIdentity(profile: profile),
    const ProfileStats(),
    ProfilePersonalInfo(profile: profile),
    const ProfileLogoutButton(),
  ];
}

class _Failed extends StatelessWidget {
  const _Failed({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: HFSpacing.md),
      padding: const EdgeInsets.all(HFSpacing.md),
      decoration: BoxDecoration(
        color: HFColors.panelSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: HFColors.cardLine),
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 10,
              height: 1.6,
              color: HFColors.muted,
            ),
          ),
          const SizedBox(height: HFSpacing.sm),
          TextButton(
            onPressed: onRetry,
            child: const Text(
              'Try again',
              style: TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: HFColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
