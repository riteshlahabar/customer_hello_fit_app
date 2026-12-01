import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../support_faq.dart';
import '../support_providers.dart';

/// Page 50's `Frequently Asked Questions` accordion, filtered by the search
/// box exactly as the design's `searchFaq()` filters it.
class SupportFaqList extends ConsumerWidget {
  const SupportFaqList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(supportQueryProvider);
    final shown = supportFaqs.where((faq) => faq.matches(query)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 8, bottom: 9),
          child: Text(
            'Frequently Asked Questions',
            style: TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: HFColors.ink,
            ),
          ),
        ),
        if (shown.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Text(
              'No answer matches that. The contact details below reach a '
              'person.',
              style: TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 10,
                height: 1.6,
                color: HFColors.muted,
              ),
            ),
          )
        else
          for (final faq in shown) _FaqTile(faq: faq),
      ],
    );
  }
}

/// One `.q`. Stateful and owning its own open flag — nothing outside the tile
/// needs to know, which is the same call page 24's request card makes in the
/// trainer app.
class _FaqTile extends StatefulWidget {
  const _FaqTile({required this.faq});

  final SupportFaq faq;

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        decoration: BoxDecoration(
          color: HFColors.tileFill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: HFColors.cardLine),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => setState(() => _open = !_open),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.faq.question,
                        style: const TextStyle(
                          fontFamily: HFFonts.body,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                          color: HFColors.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      _open ? Icons.remove : Icons.add,
                      size: 15,
                      color: HFColors.primary,
                    ),
                  ],
                ),
              ),
            ),
            if (_open)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Text(
                  widget.faq.answer,
                  style: const TextStyle(
                    fontFamily: HFFonts.body,
                    fontSize: 9,
                    height: 1.7,
                    color: HFColors.bodyMuted,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
