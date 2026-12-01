import 'package:customer_app/core/text/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('rupees', () {
    test('whole rupees, never paise', () {
      // The API returns a Postgres Decimal; 1200.00 must not print ".00".
      expect(rupees(1200), '₹1,200');
      expect(rupees(1200.0), '₹1,200');
      expect(rupees(49), '₹49');
      expect(rupees(0), '₹0');
    });

    test('rounds rather than truncates', () {
      expect(rupees(1473.6), '₹1,474');
      expect(rupees(1473.4), '₹1,473');
    });

    test('a discount line keeps the sign outside the symbol', () {
      expect(rupees(-150), '−₹150');
    });

    test('Indian grouping, not 3-3-3', () {
      // A ten-session package passes a lakh; "100,000" would be wrong here.
      expect(rupees(100000), '₹1,00,000');
      expect(rupees(1234567), '₹12,34,567');
      expect(rupees(999), '₹999');
      expect(rupees(1000), '₹1,000');
    });
  });
}
