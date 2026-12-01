import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../data/profile_models.dart';
import 'profile_photo.dart';

/// Page 40's `.profile` panel — avatar, name, email, verified line.
///
/// **The `.avatar` is a real photograph since 27-11-2026** (client), now that
/// `customer_profiles.photo_url` and the two upload routes exist. It is
/// `ProfilePhoto`, which falls back to initials — which is what this slot
/// drew from 24-11-2026, when there was no column at all. Page 09`s header
/// still draws initials only.
///
/// **"✓ Verified Member" is read as mobile-verified**, which is true by
/// construction rather than a column: auth is OTP-only, so an account cannot
/// exist without a verified mobile. The same reasoning as page 10's
/// `.verified` badge. There is no membership in this product — "membership"
/// appears nowhere in the PDF and pages 45/46 are bucket D — so the word is
/// not repeated, which would claim a tier that does not exist.
///
/// A **blocked** customer gets the block notice on that line instead.
/// `isBlocked` and `blockReason` are real fields and a blocked customer
/// cannot book, so the one place that states the account's standing has to
/// say so rather than read "verified".
class ProfileIdentity extends StatelessWidget {
  const ProfileIdentity({super.key, required this.profile});

  final CustomerProfile profile;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: HFColors.searchFill,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          ProfilePhoto(profile: profile),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name.isEmpty ? 'HelloFit customer' : profile.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: HFFonts.body,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: HFColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  // `.who small` is the email in the design. It is optional
                  // on the profile, so the mobile stands in rather than the
                  // line collapsing — the identity panel always says who.
                  profile.email?.isNotEmpty == true
                      ? profile.email!
                      : profile.mobile,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: HFFonts.body,
                    fontSize: 9,
                    color: HFColors.muted,
                  ),
                ),
                const SizedBox(height: 5),
                _Standing(profile: profile),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// `.verified`, or the block notice in its place.
class _Standing extends StatelessWidget {
  const _Standing({required this.profile});

  final CustomerProfile profile;

  @override
  Widget build(BuildContext context) {
    final blocked = profile.isBlocked;
    final reason = profile.blockReason;

    return Text(
      blocked
          ? (reason == null || reason.isEmpty
                ? 'Account on hold — you cannot book right now'
                : 'Account on hold — $reason')
          : '✓ Mobile verified',
      style: TextStyle(
        fontFamily: HFFonts.body,
        fontSize: 8,
        fontWeight: blocked ? FontWeight.w600 : FontWeight.w400,
        height: 1.5,
        color: blocked ? HFColors.bookingCancelInk : HFColors.memberVerifiedInk,
      ),
    );
  }
}
