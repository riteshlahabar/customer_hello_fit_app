import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../support_faq.dart';
import '../support_providers.dart';

/// Page 50's `Browse Help Topics` rows.
///
/// Tapping one writes its word into the search box, which is exactly what the
/// design's `topic()` does — it fills `#search` and re-runs the filter.
class SupportTopics extends ConsumerWidget {
  const SupportTopics({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(supportQueryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 6, bottom: 9),
          child: Text(
            'Browse Help Topics',
            style: TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: HFColors.ink,
            ),
          ),
        ),
        for (final topic in supportTopics)
          _TopicRow(
            topic: topic,
            active: query.trim().toLowerCase() == topic.query,
            onTap: () => ref
                .read(supportQueryProvider.notifier)
                .set(
                  query.trim().toLowerCase() == topic.query ? '' : topic.query,
                ),
          ),
      ],
    );
  }
}

class _TopicRow extends StatelessWidget {
  const _TopicRow({
    required this.topic,
    required this.active,
    required this.onTap,
  });

  final SupportTopic topic;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: active ? HFColors.iconWash : HFColors.tileFill,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active ? HFColors.primary : HFColors.cardLine,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      topic.title,
                      style: const TextStyle(
                        fontFamily: HFFonts.body,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: HFColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      topic.sub,
                      style: const TextStyle(
                        fontFamily: HFFonts.body,
                        fontSize: 8,
                        color: HFColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                active ? Icons.close : Icons.chevron_right,
                size: 16,
                color: active ? HFColors.primary : HFColors.taupe,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
