/// Dates on the wire, in one place.
///
/// The project rule is `dd-mm-yyyy` for every date a person reads and every
/// date in an API body (client, 19 Nov 2026). The backend is part-way through
/// that: the trainer-app and admin routes already send `dd-mm-yyyy`, while the
/// customer booking routes still serialise a `date` column as an ISO instant
/// (`2026-11-25T00:00:00.000Z`) — the website copes by slicing the first ten
/// characters.
///
/// So [parse] accepts both, and this is the single file to simplify when the
/// backend finishes the conversion. Nothing else in the app may call
/// `DateTime.parse` on a server string.
abstract final class HfDate {
  /// `25-11-2026`, `25-11-2026 09:30:00` or an ISO instant. Null when the
  /// value is absent or unparseable — a bad date must not crash a list.
  static DateTime? parse(Object? value) {
    if (value == null) return null;
    if (value is DateTime) return value;

    final text = value.toString().trim();
    if (text.isEmpty) return null;

    final ddmm = RegExp(r'^(\d{2})-(\d{2})-(\d{4})');
    final match = ddmm.firstMatch(text);

    if (match != null) {
      final day = int.parse(match.group(1)!);
      final month = int.parse(match.group(2)!);
      final year = int.parse(match.group(3)!);
      final clock = text.length > 10 ? text.substring(10).trim() : '';
      final parts = clock.split(':');

      return DateTime(
        year,
        month,
        day,
        parts.isNotEmpty ? int.tryParse(parts[0]) ?? 0 : 0,
        parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0,
        parts.length > 2 ? int.tryParse(parts[2]) ?? 0 : 0,
      );
    }

    // An ISO instant for a `date` column is midnight UTC. Reading it in local
    // time would shift the day backwards everywhere east of Greenwich, so a
    // date-only string keeps its own fields.
    final iso = DateTime.tryParse(text);
    if (iso == null) return null;

    if (text.length <= 10) return DateTime(iso.year, iso.month, iso.day);

    // A real instant is read on the **Asia/Kolkata** clock (02-12-2026). It
    // used to take the day from the UTC fields and the clock from the local
    // ones, which disagree with each other after 18:30 IST — 20:00Z printed
    // as "02-12-2026 01:30" when it is already 01:30 on the 3rd in India.
    final ist = _ist(iso);

    return DateTime(
      ist.year,
      ist.month,
      ist.day,
      ist.hour,
      ist.minute,
      ist.second,
    );
  }

  /// The project timezone: a fixed +05:30, India having no daylight saving.
  /// Matches the API's `common/dates/timezone.ts`.
  static const Duration _istOffset = Duration(hours: 5, minutes: 30);

  /// Moves a **UTC** value onto the IST wall clock; leaves a local one alone.
  /// A value this class built is already a local calendar day and shifting it
  /// again would move it.
  static DateTime _ist(DateTime value) =>
      value.isUtc ? value.add(_istOffset) : value;

  /// Today's calendar day in India, whatever zone the phone is set to.
  static DateTime today([DateTime? now]) {
    final ist = _ist((now ?? DateTime.now()).toUtc());
    return DateTime(ist.year, ist.month, ist.day);
  }

  /// A calendar day as a person reads it: `25-11-2026`.
  static String format(DateTime date) {
    final ist = _ist(date);
    return '${_two(ist.day)}-${_two(ist.month)}-${ist.year}';
  }

  /// A day with the clock, in IST: `25-11-2026 09:30:00`.
  static String formatDateTime(DateTime at) {
    final ist = _ist(at);
    return '${format(at)} '
        '${_two(ist.hour)}:${_two(ist.minute)}:${_two(ist.second)}';
  }

  /// What a request body carries for a session date.
  ///
  /// **`yyyy-MM-dd`, not `dd-mm-yyyy`** — `CreateBookingDto.sessionDate` and
  /// the slot query still validate with `@IsDateString()`, so sending the
  /// display format is a 400 today. Change this with the DTOs, not before.
  static String wire(DateTime date) =>
      '${date.year}-${_two(date.month)}-${_two(date.day)}';

  /// `09:30` from a minute-of-day, the unit every slot and session uses.
  static String clock(int minuteOfDay) =>
      '${_two(minuteOfDay ~/ 60)}:${_two(minuteOfDay % 60)}';

  static String _two(int value) => value.toString().padLeft(2, '0');
}
