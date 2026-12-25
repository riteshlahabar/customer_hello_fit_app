import 'package:customer_app/core/theme/app_theme.dart';
import 'package:customer_app/features/booking/data/booking_detail_models.dart';
import 'package:customer_app/features/booking/data/booking_models.dart';
import 'package:customer_app/features/booking/flow/booking_draft.dart';
import 'package:customer_app/features/booking/flow/widgets/summary_body.dart';
import 'package:customer_app/features/booking/widgets/booking_money_block.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// What the app says about money must match when it is taken: payment follows
/// the summary at once, and the trainer answers after it.
void main() {
  Future<void> pump(WidgetTester tester, Widget body) => tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: body),
      ),
    ),
  );

  testWidgets('the summary puts payment before the trainer', (tester) async {
    tester.view.physicalSize = const Size(1080, 6000);
    addTearDown(tester.view.resetPhysicalSize);

    await pump(
      tester,
      SummaryBody(
        draft: const BookingDraft(
          serviceId: 'svc1',
          serviceName: 'Personal Training',
          durationMin: 60,
          unitPrice: 1000,
          categoryId: 'c1',
          categoryName: 'Yoga',
          packageId: 'pkg1',
          packageName: 'Starter',
          sessionCount: 1,
          persons: 1,
          freeSessionCount: 0,
          validityDays: 30,
          percentAdjust: 0,
        ),
        quote: BookingQuote.fromJson(const {'payable': 1180}),
      ),
    );

    expect(
      find.text(
        'Check the session before you send the request. Payment comes next, '
        'then your trainer accepts or declines it.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'No money is taken yet. Payment comes next, then your trainer '
        'confirms the slot.',
      ),
      findsOneWidget,
    );
  });

  const words = {
    'UNPAID': 'Total payable',
    'PENDING': 'Total payable',
    'FAILED': 'Total payable',
    'PAID': 'Total paid',
    'PARTIALLY_REFUNDED': 'Total paid',
    'REFUNDED': 'Total paid',
  };

  for (final MapEntry(key: status, value: word) in words.entries) {
    testWidgets('a booking that is $status reads "$word"', (tester) async {
      await pump(
        tester,
        BookingMoneyBlock(
          detail: BookingDetail.fromJson({
            'payable': 1180,
            'paymentStatus': status,
          }),
        ),
      );

      final other = word == 'Total paid' ? 'Total payable' : 'Total paid';
      expect(find.text(word), findsOneWidget);
      expect(find.text(other), findsNothing);
      expect(find.text('₹1180'), findsOneWidget);
    });
  }
}
