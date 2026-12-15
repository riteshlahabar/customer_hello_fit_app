import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../slot_labels.dart';
import 'calendar_chrome.dart';

/// Page 19's `.calendar` — a month grid with the prev/next header.
///
/// **A day here is a calendar day, never an instant** (`state/gotchas`): the
/// values handed out are `DateTime(y, m, d)` at local midnight, which is what
/// `HfDate.wire` then sends as `yyyy-MM-dd`.
///
/// Past days are disabled, and every day when [enabled] is false — a trainer
/// with no slots set up (client, 11-12-2026). Nothing else is: whether a provider is free on a
/// given day is `GET /slots`' answer for that day, and pre-greying days from
/// anything the app holds would hide real availability.
class SlotCalendar extends StatelessWidget {
  const SlotCalendar({
    super.key,
    required this.month,
    required this.selected,
    required this.onMonth,
    required this.onPick,
    this.enabled = true,
  });

  /// False greys every day out.
  final bool enabled;

  /// Any day inside the month on show.
  final DateTime month;
  final DateTime? selected;
  final ValueChanged<int> onMonth;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final first = DateTime(month.year, month.month, 1);
    final days = DateTime(month.year, month.month + 1, 0).day;
    final lead = first.weekday % 7; // The design's week starts on Sunday.
    final canGoBack = first.isAfter(DateTime(today.year, today.month, 1));

    return Column(
      children: [
        Row(
          children: [
            CalendarArrow(
              icon: Icons.chevron_left,
              onTap: canGoBack ? () => onMonth(-1) : null,
            ),
            Expanded(
              child: Text(
                monthLabel(first),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: HFFonts.display,
                  fontWeight: FontWeight.w400,
                  fontSize: 19,
                  color: HFColors.ink,
                ),
              ),
            ),
            CalendarArrow(icon: Icons.chevron_right, onTap: () => onMonth(1)),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: HFColors.tileFill,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: HFColors.cardLine),
          ),
          child: Column(
            children: [
              const CalendarWeekHead(),
              const SizedBox(height: 5),
              GridView.count(
                crossAxisCount: 7,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 5,
                crossAxisSpacing: 5,
                childAspectRatio: 1.1,
                children: [
                  for (var i = 0; i < lead; i++) const SizedBox.shrink(),
                  for (var day = 1; day <= days; day++)
                    _Day(
                      day: day,
                      date: DateTime(month.year, month.month, day),
                      today: today,
                      selected: enabled ? selected : null,
                      enabled: enabled,
                      onPick: onPick,
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.date,
    required this.today,
    required this.selected,
    required this.enabled,
    required this.onPick,
  });

  final int day;
  final bool enabled;
  final DateTime date;
  final DateTime today;
  final DateTime? selected;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    final past = !enabled || date.isBefore(today);
    final isSelected =
        selected != null &&
        selected!.year == date.year &&
        selected!.month == date.month &&
        selected!.day == date.day;

    return Material(
      color: isSelected
          ? HFColors.primary
          : past
          ? Colors.transparent
          : HFColors.searchFill,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: past ? null : () => onPick(date),
        borderRadius: BorderRadius.circular(11),
        child: Center(
          child: Text(
            '$day',
            style: TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected
                  ? Colors.white
                  : past
                  ? HFColors.dotInactive
                  : HFColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}
