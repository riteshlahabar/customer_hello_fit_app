import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// The pieces pages 17, 19 and 20 share.
///
/// The designs draw their own `header` with a back chip and the brand mark;
/// this app puts the heading in the `AppBar` (client, 27-11-2026), which is
/// also where the back arrow belongs, so the flow screens use the same bar as
/// pages 29 and 41 rather than a fourth header shape.
AppBar flowAppBar(String title) => AppBar(
  backgroundColor: HFColors.ivory,
  surfaceTintColor: Colors.transparent,
  elevation: 0,
  foregroundColor: HFColors.ink,
  title: Text(
    title,
    style: const TextStyle(
      fontFamily: HFFonts.display,
      fontWeight: FontWeight.w400,
      fontSize: 19,
      letterSpacing: .3,
    ),
  ),
);

/// The designs' `.note` / `.summary` panel — a flat beige block of small
/// print.
class FlowNote extends StatelessWidget {
  const FlowNote({super.key, required this.text, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 13),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: HFColors.filterPanel,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: HFColors.primary),
            const SizedBox(width: 9),
          ],
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 9,
                height: 1.5,
                color: HFColors.bodyMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Page 19's `.service` strip and page 20's `.summary` line: an icon, a bold
/// line and a muted one.
class FlowFactStrip extends StatelessWidget {
  const FlowFactStrip({
    super.key,
    required this.icon,
    required this.title,
    required this.sub,
  });

  final IconData icon;
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: HFColors.searchFill,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 37,
            height: 37,
            decoration: BoxDecoration(
              color: HFColors.tileFill,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 18, color: HFColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: HFFonts.body,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: HFColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  sub,
                  style: const TextStyle(
                    fontFamily: HFFonts.body,
                    fontSize: 9,
                    color: HFColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The designs' `h2` section line, with the optional right-hand `small`.
class FlowSectionHead extends StatelessWidget {
  const FlowSectionHead(this.title, {super.key, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontFamily: HFFonts.display,
                fontWeight: FontWeight.w400,
                fontSize: 18,
                color: HFColors.ink,
              ),
            ),
          ),
          if (trailing != null)
            Text(
              trailing!,
              style: const TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 9,
                color: HFColors.muted,
              ),
            ),
        ],
      ),
    );
  }
}
