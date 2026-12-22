import 'package:customer_app/features/booking/data/booking_detail_models.dart';
import 'package:customer_app/features/booking/widgets/booking_card.dart';
import 'package:customer_app/features/questionnaire/data/question_models.dart';
import 'package:customer_app/features/questionnaire/presentation/questionnaire_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// My Bookings highlights "Complete your questions" on a card until the
/// after-booking questions are answered (client, 22-12-2026).
const question = Question(
  id: 'q1',
  question: 'Any allergies?',
  answerType: AnswerType.text,
  options: [],
  sortOrder: 1,
);

BookingSummary booking({bool? due, String status = 'CONFIRMED'}) =>
    BookingSummary.fromJson({
      'id': 'b1',
      'code': 'HF-000123',
      'payable': 800,
      'paymentStatus': 'PAID',
      'afterBookingDue': ?due,
      'service': {'name': 'Yoga', 'durationMin': 60, 'categoryId': 'c1'},
      'sessions': [
        {
          'id': 's0',
          'sequence': 1,
          'fromMinute': 510,
          'toMinute': 570,
          'status': status,
          'sessionDate': '30-12-2026',
        },
      ],
    });

Future<ProviderContainer> pump(WidgetTester tester, BookingSummary row) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        questionsProvider.overrideWith((ref, stage) async => [question]),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: BookingCard(booking: row)),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  return ProviderScope.containerOf(tester.element(find.byType(BookingCard)));
}

void main() {
  final box = find.text('Complete your questions');

  testWidgets('shown while due, gone once answered here', (tester) async {
    final container = await pump(tester, booking(due: true));
    expect(box, findsOneWidget);
    expect(find.text('Answer now'), findsOneWidget);

    container.read(afterBookingDoneProvider.notifier).markDone('b1');
    await tester.pump();
    expect(box, findsNothing);
  });

  testWidgets('fits a narrow phone', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(tester, booking(due: true));
    expect(box, findsOneWidget);
  });

  testWidgets('hidden when answered, unknown, completed or cancelled', (
    tester,
  ) async {
    for (final row in [
      booking(due: false),
      booking(),
      booking(due: true, status: 'COMPLETED'),
      booking(due: true, status: 'CANCELLED_BY_CUSTOMER'),
    ]) {
      await pump(tester, row);
      expect(box, findsNothing);
    }
  });
}
