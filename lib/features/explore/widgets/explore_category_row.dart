import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../catalog/data/catalog_models.dart';

/// One category row of `HelloFit_Explore_Services_Row_Design_v2.html`
/// (client, 11-12-2026): accent bar, tinted icon tile, name over
/// description, chevron. The design's "NN services" pill was dropped
/// (client, 11-12-2026).
///
/// The icon tile shows the admin's `icon` text when set, else the name's
/// first letter — the design's emoji were per-name and hard-coded, and a
/// renamed category must not lose its icon.
class ExploreCategoryRow extends StatelessWidget {
  const ExploreCategoryRow({
    super.key,
    required this.category,
    required this.index,
    required this.onTap,
  });

  final ServiceCategory category;

  /// Position in the list — picks the design's tint/accent pair, cycling.
  final int index;
  final VoidCallback onTap;

  /// The design's nine `--tint` / `--accent` pairs, in row order.
  static const _palette = [
    (Color(0xFFF9E6DD), Color(0xFFDF402C)),
    (Color(0xFFEEE9F7), Color(0xFF8A73B5)),
    (Color(0xFFF5EADB), Color(0xFFC28B48)),
    (Color(0xFFE9F0F0), Color(0xFF67959A)),
    (Color(0xFFF8E8E2), Color(0xFFC87965)),
    (Color(0xFFE9EFE5), Color(0xFF7C9B6E)),
    (Color(0xFFE9EAFA), Color(0xFF777FB7)),
    (Color(0xFFF6E9DD), Color(0xFFC58A58)),
    (Color(0xFFF2E8EF), Color(0xFFA87E9A)),
  ];

  static const _paper = Color(0xFFFFFDFA);
  static const _line = Color(0xFFEEE4D9);
  static const _muted = Color(0xFF8D8379);
  static const _chevronFill = Color(0xFFFAF4ED);
  static const _chevronInk = Color(0xFF9B8D80);

  String get _glyph {
    final icon = category.icon?.trim() ?? '';
    if (icon.isNotEmpty) return icon;
    return category.name.isEmpty ? '?' : category.name[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final (tint, accent) = _palette[index % _palette.length];
    final description = category.description?.trim() ?? '';

    return Material(
      color: _paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: _line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 13,
                bottom: 13,
                child: Container(
                  width: 3,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: const BorderRadius.horizontal(
                      right: Radius.circular(4),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 43,
                      height: 43,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: tint,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Text(
                        _glyph,
                        style: TextStyle(
                          fontFamily: HFFonts.body,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            category.name,
                            style: const TextStyle(
                              fontFamily: HFFonts.body,
                              fontSize: 12,
                              height: 1.35,
                              fontWeight: FontWeight.w700,
                              color: HFColors.ink,
                            ),
                          ),
                          if (description.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: HFFonts.body,
                                fontSize: 10,
                                color: _muted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 9),
                    Container(
                      width: 25,
                      height: 25,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _chevronFill,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: _chevronInk,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
