import 'package:customer_app/core/theme/app_theme.dart';
import 'package:customer_app/features/booking/data/booking_models.dart';
import 'package:customer_app/features/booking/flow/booking_draft.dart';
import 'package:customer_app/features/booking/flow/booking_flow_providers.dart';
import 'package:customer_app/features/booking/flow/booking_summary_screen.dart';
import 'package:customer_app/features/booking/flow/widgets/summary_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Page 20 is pumped **under the real `AppTheme`** and inside the real
/// `Scaffold`, which is the whole point of these tests: both regressions they
/// pin come from the screen's surroundings, not from its own widgets.
///
/// **1 — infinite width.** `AppTheme.light()`'s `elevatedButtonTheme` carries
/// `minimumSize: Size.fromHeight(52)`, i.e. an *infinite* min width — right
/// for a full-width CTA. The footer puts its button in a `Row`, where the
/// child is width-unbounded, so the infinite minimum asserts in
/// `performLayout` and nothing paints at all.
///
/// **2 — the footer ate the screen.** A `bottomNavigationBar` is laid out
/// against the full screen height as a *loose* maximum, so the footer's
/// `Column` at its default `MainAxisSize.max` grew to the whole window and
/// left the body 0 px. The screen then had an app bar, a footer and an empty
/// middle — and a `find.text` on the footer's own total would still have
/// passed, which is why these assert on the body's height.
///
/// Together they are what the customer saw: tap "Confirm Date & Time" on page
/// 19, get a blank page 20.
BookingDraft draft() => const BookingDraft(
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
  instructorId: 'i1',
  instructorName: 'Asha Rao',
);

Future<void> pumpSummary(WidgetTester tester) async {
  final quote = BookingQuote.fromJson(const {
    'unitPrice': 1000,
    'baseAmount': 1000,
    'grossAmount': 1000,
    'taxableValue': 1000,
    'tax': 180,
    'payable': 1180,
    'sessionValue': 1000,
  });

  final container = ProviderContainer(
    overrides: [bookingQuoteProvider.overrideWith((ref) async => quote)],
  );
  addTearDown(container.dispose);
  container.read(bookingDraftProvider.notifier).start(draft());

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light(),
        home: const BookingSummaryScreen(),
      ),
    ),
  );
  // Two frames, not `pumpAndSettle`: the quote resolves on the first and the
  // screen is static after it.
  await tester.pump();
  await tester.pump();
}

void main() {
  group('page 20 under the app theme', () {
    testWidgets('lays out — the footer CTA forces no infinite width', (
      tester,
    ) async {
      await pumpSummary(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Send Request  →'), findsOneWidget);
      expect(tester.getSize(find.byType(ElevatedButton)).height, 52);
    });

    testWidgets('leaves the body its height — the footer is one row', (
      tester,
    ) async {
      await pumpSummary(tester);

      final body = tester.getSize(find.byType(SummaryBody));
      final screen = tester.getSize(find.byType(Scaffold));

      expect(body.height, greaterThan(screen.height / 2));
    });

    testWidgets('renders the summary cards and the total', (tester) async {
      await pumpSummary(tester);

      expect(find.text('Asha Rao'), findsOneWidget);
      expect(find.text('Session Details'), findsOneWidget);
      expect(find.text('Starter · 1 session'), findsOneWidget);
      expect(find.text('Total payable'), findsOneWidget);
      expect(find.text('₹1180'), findsOneWidget);
    });
  });
}
