import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../explore_controller.dart';

/// Page 10's `.title-row` — the eyebrow and the result count.
///
/// **The logo and the `SEARCH TRAINERS` heading are gone** (client,
/// 27-11-2026): the heading is in the app bar now, and the mark is out of
/// every screen inside the app. The count stays here rather than moving to
/// the bar, because it changes with every search and a heading that rewrites
/// itself as you type is not a heading.
class ExploreHeader extends ConsumerWidget {
  const ExploreHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(exploreResultsProvider);

    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Expanded(
            child: Text(
              'FIND YOUR FIT',
              style: TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.7,
                color: HFColors.primary,
              ),
            ),
          ),
          // `.result-count`. Blank while the first search is in flight — a
          // count that flickers from stale to new reads as a bug.
          Text(
            switch (results) {
              AsyncData(:final value) => '${value.total} trainers',
              _ => '',
            },
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 9,
              color: HFColors.faintMuted,
            ),
          ),
        ],
      ),
    );
  }
}
