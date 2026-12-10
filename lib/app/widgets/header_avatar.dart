import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/text/initials.dart';
import '../../core/theme/tokens.dart';
import '../../features/profile/profile_providers.dart';

/// The signed-in customer's photo from `customerProfileProvider`; initials
/// when there is none, a person glyph while the profile is still loading.
/// Drawn in the Home app bar and the drawer header.
class HeaderAvatar extends ConsumerWidget {
  const HeaderAvatar({super.key, this.size = 36, this.onTap});

  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(customerProfileProvider).value;
    final url = profile?.photoUrl;
    final initials = hfInitials(profile?.name ?? '');

    final fallback = initials.isEmpty
        ? Icon(Icons.person_outline, size: size * .5, color: HFColors.primary)
        : Text(
            initials,
            style: TextStyle(
              fontFamily: HFFonts.body,
              fontSize: size * .36,
              fontWeight: FontWeight.w700,
              color: HFColors.primary,
            ),
          );

    return Semantics(
      label: 'My profile',
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          height: size,
          width: size,
          alignment: Alignment.center,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: HFColors.iconWash,
            shape: BoxShape.circle,
            border: Border.all(color: HFColors.roundBorder),
          ),
          child: url == null || url.isEmpty
              ? fallback
              : Image.network(
                  url,
                  fit: BoxFit.cover,
                  height: size,
                  width: size,
                  errorBuilder: (_, _, _) => fallback,
                ),
        ),
      ),
    );
  }
}
