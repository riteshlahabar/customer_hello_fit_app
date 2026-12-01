/// Page 19's three labels, pure and with no Flutter in them so they can be
/// unit-tested — the same reason `booking_status.dart` is pure.
///
/// All three are derived from the slot engine's own unit, the **minute of
/// day**, which is what `GET /slots` returns as `fromMinute` / `toMinute`.
/// The payload also carries `fromTime` / `toTime` as strings, but they are
/// 24-hour and the design draws "08:30 AM", so the clock is formatted here
/// rather than shown two different ways on two screens.
library;

/// `Morning` / `Afternoon` / `Evening` — the design's `.slot small` line.
///
/// The boundaries are noon and 4 pm, which is how the design itself groups
/// its six example slots (12:30 PM is Afternoon, 04:00 PM is Evening).
String slotPeriod(int fromMinute) {
  if (fromMinute < 12 * 60) return 'Morning';
  if (fromMinute < 16 * 60) return 'Afternoon';

  return 'Evening';
}

/// `08:30 AM` from a minute of day.
String clock12(int minuteOfDay) {
  final hour24 = (minuteOfDay ~/ 60) % 24;
  final minute = minuteOfDay % 60;
  final suffix = hour24 < 12 ? 'AM' : 'PM';
  final hour12 = switch (hour24 % 12) {
    0 => 12,
    final h => h,
  };

  return '${_two(hour12)}:${_two(minute)} $suffix';
}

/// `November 2026`, the calendar's `.month strong`.
///
/// **This is a month name, not a date**, so hard rule 4 does not apply: there
/// is no day to write as `dd-mm-yyyy`. Every actual date on this screen — the
/// summary strip, the booking it creates — goes through `HfDate.format`.
String monthLabel(DateTime month) =>
    '${_months[month.month - 1]} ${month.year}';

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String _two(int value) => value.toString().padLeft(2, '0');
