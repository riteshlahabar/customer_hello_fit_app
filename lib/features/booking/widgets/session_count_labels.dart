import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../session_counts.dart';

/// "Pending 4 · Completed 2 · Total 6" and a thin bar, on the card of a
/// booking with more than one session (client, 24-12-2026). The colours are
/// the status chip's own.
class SessionCountLabels extends StatelessWidget {
  const SessionCountLabels({super.key, required this.counts});

  final SessionCounts counts;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 11, bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (counts.pending > 0) ...[
                _Label(
                  'Pending ${counts.pending}',
                  HFColors.bookingPendingWash,
                  HFColors.bookingPendingInk,
                ),
                _Label(
                  'Completed ${counts.completed}',
                  HFColors.bookingOkWash,
                  HFColors.bookingOkInk,
                ),
              ] else if (counts.completed > 0)
                const _Label(
                  'Completed',
                  HFColors.bookingOkWash,
                  HFColors.bookingOkInk,
                ),
              if (counts.cancelled > 0)
                _Label(
                  'Cancelled ${counts.cancelled}',
                  HFColors.bookingCancelWash,
                  HFColors.bookingCancelInk,
                ),
              _Label(
                'Total ${counts.total}',
                HFColors.promoFill,
                HFColors.actionInk,
              ),
            ],
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: counts.completed / counts.total,
              minHeight: 4,
              color: HFColors.bookingOkInk,
              backgroundColor: HFColors.cardLine,
              semanticsLabel: 'Sessions completed',
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text, this.wash, this.ink);

  final String text;
  final Color wash;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: wash,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: HFFonts.body,
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
      ),
    );
  }
}
