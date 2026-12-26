import 'package:customer_app/core/providers.dart';
import 'package:customer_app/core/theme/app_theme.dart';
import 'package:customer_app/features/booking/booking_detail_screen.dart';
import 'package:customer_app/features/payment/checkout_screen.dart';
import 'package:customer_app/features/payment/payment_method_screen.dart';
import 'package:customer_app/features/payment/widgets/pay_footer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_booking.dart';
import 'fake_catalog.dart';
import 'fake_payments.dart';

/// Pages 22 and 23 without network: the message at once, no ₹0 to pay, and a
/// way back when the network is.
void main() {
  late FakeBooking booking;
  late FakePayments payments;
  late FakeProfile profile;
  late ProviderContainer container;

  void network({required bool up}) {
    booking.bookingDown = !up;
    payments.down = !up;
    profile.down = !up;
  }

  setUp(() {
    booking = FakeBooking();
    payments = FakePayments();
    profile = FakeProfile();
    network(up: false);
    container = ProviderContainer(
      overrides: [
        bookingRepositoryProvider.overrideWithValue(booking),
        paymentRepositoryProvider.overrideWithValue(payments),
        profileRepositoryProvider.overrideWithValue(profile),
      ],
    );
  });

  Future<void> show(WidgetTester tester, Widget screen) => tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(theme: AppTheme.light(), home: screen),
    ),
  );

  const screens = <String, Widget>{
    'checkout': CheckoutScreen(bookingId: 'b1'),
    'payment method': PaymentMethodScreen(bookingId: 'b1'),
  };

  for (final MapEntry(key: name, value: screen) in screens.entries) {
    testWidgets('$name: a failure shows at once, and the retry recovers', (
      tester,
    ) async {
      addTearDown(container.dispose);
      await show(tester, screen);
      // Well inside the 200 ms before Riverpod's own first retry.
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pump(const Duration(milliseconds: 20));

      expect(find.text(FakeCatalog.down), findsOneWidget);
      expect(find.byType(PayFooter), findsNothing);
      expect(find.textContaining('₹0'), findsNothing);

      network(up: true);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text(FakeCatalog.down), findsNothing);
      expect(tester.widget<PayFooter>(find.byType(PayFooter)).amount, 1180);
      expect(find.text('Balance ₹2,000'), findsOneWidget);
    });

    testWidgets('$name: opened after the app gave up, it reads again', (
      tester,
    ) async {
      addTearDown(container.dispose);
      final held = container.listen(bookingDetailProvider('b1'), (_, _) {});
      // All ten of Riverpod's own retries.
      await tester.pump(const Duration(minutes: 2));
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(seconds: 10));
      }
      expect(held.read().hasError, isTrue);

      network(up: true);
      await show(tester, screen);
      await tester.pumpAndSettle();
      expect(tester.widget<PayFooter>(find.byType(PayFooter)).onTap, isNotNull);
    });
  }
}
