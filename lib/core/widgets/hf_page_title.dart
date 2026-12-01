import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// The `.eyebrow` and `.sub` lines that open pages 10, 27, 40 and 43.
///
/// **The `h1` these used to draw is gone** (client, 27-11-2026): the heading
/// moved into the app bar, and one screen has one heading. What is left is
/// the line of orange small caps and the sentence under it, which say
/// something the heading does not — so they stay in the body, exactly as the
/// trainer app kept its `sub` line when its headings moved on 23-11-2026.
///
/// [trailing] is page 40's "EDIT PROFILE" button, now on the eyebrow row.
class HFPageTitle extends StatelessWidget {
  const HFPageTitle({
    super.key,
    required this.eyebrow,
    this.sub,
    this.trailing,
  });

  final String eyebrow;

  /// The design's `.sub` line. Page 40 has none.
  final String? sub;

  /// A control on the eyebrow row, right-aligned.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final line = Text(
      eyebrow,
      style: const TextStyle(
        fontFamily: HFFonts.body,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.7,
        color: HFColors.primary,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        if (trailing == null)
          line
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: line),
              trailing!,
            ],
          ),
        if (sub != null) ...[
          const SizedBox(height: 5),
          Text(
            sub!,
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 11,
              height: 1.6,
              color: HFColors.muted,
            ),
          ),
        ],
        const SizedBox(height: 14),
      ],
    );
  }
}
