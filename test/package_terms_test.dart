import 'package:customer_app/features/booking/start/package_terms.dart';
import 'package:customer_app/features/catalog/data/package_models.dart';
import 'package:flutter_test/flutter_test.dart';

/// The package line page 27's new flow prints, and the website's wording it
/// has to match (`ChosenService.terms()`).
ServicePackage pack({
  int sessionCount = 1,
  int persons = 1,
  int freeSessionCount = 0,
  int validityDays = 30,
  double percentAdjust = 0,
}) => ServicePackage(
  id: 'p1',
  name: 'Pack',
  sessionCount: sessionCount,
  persons: persons,
  freeSessionCount: freeSessionCount,
  validityDays: validityDays,
  percentAdjust: percentAdjust,
  allowedWeekdays: const [],
  fixedInstructorAllowed: true,
);

void main() {
  group('packageTerms', () {
    test('a single session is singular, and names no free or group terms', () {
      expect(
        packageTerms(pack()),
        '1 session · valid 30 days · at the session rate',
      );
    });

    test('free sessions and the head count appear only when they are set', () {
      expect(
        packageTerms(
          pack(
            sessionCount: 12,
            persons: 2,
            freeSessionCount: 2,
            validityDays: 90,
            percentAdjust: -10,
          ),
        ),
        '12 sessions · 2 free · 2 people per session · valid 90 days · '
        '10% below the session rate',
      );
    });

    test('a positive percent reads as above the rate', () {
      expect(percentLine(20), '20% above the session rate');
    });

    test('a whole percent carries no decimal point', () {
      expect(percentLine(-15), '15% below the session rate');
    });

    test('a fractional percent keeps one decimal', () {
      expect(percentLine(-12.5), '12.5% below the session rate');
    });

    test('zero is the service rate, with no number at all', () {
      expect(percentLine(0), 'at the session rate');
    });
  });
}
