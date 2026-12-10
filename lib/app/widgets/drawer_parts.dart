import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/hf_logo.dart';
import 'header_avatar.dart';

/// Who is signed in: the mark, then photo, name and phone. The mobile stands
/// in while the profile is in flight or has no name yet.
class DrawerHead extends StatelessWidget {
  const DrawerHead({super.key, this.name, this.mobile});

  final String? name;
  final String? mobile;

  @override
  Widget build(BuildContext context) {
    final shown = name?.trim().isNotEmpty == true
        ? name!.trim()
        : 'Your account';

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HFLogo(height: 38),
          const SizedBox(height: HFSpacing.md),
          Row(
            children: [
              const HeaderAvatar(size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shown,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: HFFonts.body,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: HFColors.ink,
                      ),
                    ),
                    if (mobile case final number? when number.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          number,
                          style: const TextStyle(
                            fontFamily: HFFonts.body,
                            fontSize: 10,
                            color: HFColors.muted,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One drawer row.
class DrawerItem extends StatelessWidget {
  const DrawerItem({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      enabled: onTap != null,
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
