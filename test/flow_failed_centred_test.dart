import 'package:customer_app/core/providers.dart';
import 'package:customer_app/core/theme/app_theme.dart';
import 'package:customer_app/features/booking/booking_detail_screen.dart';
import 'package:customer_app/features/booking/flow/booking_draft.dart';
import 'package:customer_app/features/booking/flow/booking_flow_providers.dart';
import 'package:customer_app/features/booking/flow/booking_summary_screen.dart';
import 'package:customer_app/features/booking/flow/widgets/flow_failed.dart';
import 'package:customer_app/features/payment/checkout_screen.dart';
import 'package:customer_app/features/payment/payment_method_screen.dart';
import 'package:customer_app/features/payment/payment_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_booking.dart';

/// A [FlowFailed] that is the whole page is given no width by the `Scaffold`,
/// so it shrank to its words and sat on the left edge.
void main() {
  const words = 'No network.';

  Future<void> open(WidgetTester tester, Widget screen) async {
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        bookingRepositoryProvider.overrideWithValue(FakeBooking()),
        bookingQuoteProvider.overrideWith(
          (ref) async => throw const BookingFlowFailed(words),
        ),
        bookingDetailProvider.overrideWith(
          (ref, id) async => throw const BookingFlowFailed(words),
        ),
        walletBalanceProvider.overrideWith((ref) async => null),
      ],
    );
    addTearDown(container.dispose);
    container.read(bookingDraftProvider.notifier).start(fakeDraft());
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: AppTheme.light(), home: screen),
      ),
    );
    await tester.pumpAndSettle();
  }

  const screens = <String, Widget>{
    'summary': BookingSummaryScreen(),
    'checkout': CheckoutScreen(bookingId: 'b1'),
    'payment method': PaymentMethodScreen(bookingId: 'b1'),
  };

  for (final MapEntry(key: name, value: screen) in screens.entries) {
    testWidgets('$name: the failed-load message is centred', (tester) async {
      await open(tester, screen);

      expect(find.byType(FlowFailed), findsOneWidget);
      final middle = tester.getCenter(find.byType(Scaffold)).dx;
      expect(tester.getCenter(find.text(words)).dx, closeTo(middle, 1));
    });
  }
}
