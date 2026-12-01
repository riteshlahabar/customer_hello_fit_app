import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../data/booking_models.dart';
import '../slot_labels.dart';

/// Page 19's `.slots` — the start times `GET /slots` returned for the chosen
/// day, address and (when picked) provider.
///
/// **Every slot drawn here is one the server offered.** The design's
/// struck-through disabled slot is not drawn, because the endpoint returns
/// available windows only; a slot that went while the customer was deciding
/// fails at `POST /bookings`, which re-validates it inside the transaction.
///
/// `availableInstructors` is shown only when the customer chose no provider —
/// then it is the size of the auto-assign pool, which is a real fact about
/// that window. With a chosen trainer it is always 1 and would read as noise.
class SlotGrid extends StatelessWidget {
  const SlotGrid({
    super.key,
    required this.slots,
    required this.selected,
    required this.showPool,
    required this.onPick,
  });

  final List<SessionSlot> slots;
  final SessionSlot? selected;
  final bool showPool;
  final ValueChanged<SessionSlot> onPick;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 1.9,
      children: [
        for (final slot in slots)
          _Slot(
            slot: slot,
            selected: slot.fromMinute == selected?.fromMinute,
            showPool: showPool,
            onTap: () => onPick(slot),
          ),
      ],
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot({
    required this.slot,
    required this.selected,
    required this.showPool,
    required this.onTap,
  });

  final SessionSlot slot;
  final bool selected;
  final bool showPool;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sub = showPool && slot.availableInstructors > 1
        ? '${slot.availableInstructors} trainers'
        : slotPeriod(slot.fromMinute);

    return Material(
      color: selected ? HFColors.iconWash : HFColors.cardFill,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? HFColors.primary : HFColors.cardBorder,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                clock12(slot.fromMinute),
                style: TextStyle(
                  fontFamily: HFFonts.body,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: selected ? HFColors.primary : HFColors.captionInk,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                sub,
                style: const TextStyle(
                  fontFamily: HFFonts.body,
                  fontSize: 8,
                  color: HFColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
