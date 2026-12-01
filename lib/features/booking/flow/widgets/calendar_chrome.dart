import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// The calendar's chrome, split out of `slot_calendar.dart` under the
/// 200-line rule: the weekday strip and the month arrows.
///
/// The week starts on **Sunday**, as the supplied design's own grid does.
class CalendarWeekHead extends StatelessWidget {
  const CalendarWeekHead({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final day in const [
          'Sun',
          'Mon',
          'Tue',
          'Wed',
          'Thu',
          'Fri',
          'Sat',
        ])
          Expanded(
            child: Text(
              day,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 9,
                color: HFColors.muted,
              ),
            ),
          ),
      ],
    );
  }
}

class CalendarArrow extends StatelessWidget {
  const CalendarArrow({super.key, required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: HFColors.searchFill,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 30,
          height: 30,
          child: Icon(
            icon,
            size: 18,
            color: onTap == null ? HFColors.dotInactive : HFColors.ink,
          ),
        ),
      ),
    );
  }
}
