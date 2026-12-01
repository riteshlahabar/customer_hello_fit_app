import 'package:customer_app/features/booking/flow/slot_labels.dart';
import 'package:flutter_test/flutter_test.dart';

/// Page 19's labels, the only real logic in the booking flow's first leg:
/// the slot grid's period line and its 12-hour clock, both derived from the
/// minute of day the slot engine returns.
void main() {
  group('slotPeriod', () {
    test('before noon is Morning', () {
      expect(slotPeriod(0), 'Morning');
      expect(slotPeriod(7 * 60), 'Morning');
      expect(slotPeriod(11 * 60 + 59), 'Morning');
    });

    test('noon to 4 pm is Afternoon', () {
      expect(slotPeriod(12 * 60), 'Afternoon');
      expect(slotPeriod(12 * 60 + 30), 'Afternoon');
      expect(slotPeriod(15 * 60 + 59), 'Afternoon');
    });

    test('4 pm and after is Evening', () {
      expect(slotPeriod(16 * 60), 'Evening');
      expect(slotPeriod(18 * 60 + 30), 'Evening');
      expect(slotPeriod(23 * 60 + 59), 'Evening');
    });
  });

  group('clock12', () {
    test('midnight and noon do not read as hour 0', () {
      expect(clock12(0), '12:00 AM');
      expect(clock12(12 * 60), '12:00 PM');
    });

    test('a morning and an evening slot', () {
      expect(clock12(7 * 60), '07:00 AM');
      expect(clock12(8 * 60 + 30), '08:30 AM');
      expect(clock12(18 * 60 + 30), '06:30 PM');
    });

    test(
      'minutes keep their leading zero',
      () => expect(clock12(545), '09:05 AM'),
    );
  });

  group('monthLabel', () {
    test('names the month and the year', () {
      expect(monthLabel(DateTime(2026, 11, 27)), 'November 2026');
      expect(monthLabel(DateTime(2027)), 'January 2027');
    });
  });
}
