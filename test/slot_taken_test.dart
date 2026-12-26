import 'package:customer_app/core/network/api_result.dart';
import 'package:customer_app/core/providers.dart';
import 'package:customer_app/core/theme/app_theme.dart';
import 'package:customer_app/core/widgets/hf_primary_button.dart';
import 'package:customer_app/features/booking/flow/booking_date_screen.dart';
import 'package:customer_app/features/booking/flow/booking_draft.dart';
import 'package:customer_app/features/booking/flow/slot_labels.dart';
import 'package:customer_app/features/booking/flow/widgets/slot_grid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_booking.dart';
import 'fake_catalog.dart';

/// Somebody else books the chosen time while the summary is open. EDIT must
/// not offer it again, nor keep it chosen.
void main() {
  late FakeBooking booking;

  Future<ProviderContainer> refusedThenEdit(
    WidgetTester tester,
    ApiFailure<Never> refusal,
  ) async {
    tester.view.physicalSize = const Size(1200, 4800);
    addTearDown(tester.view.reset);
    booking = FakeBooking()..starts = [540, 660];
    final container = ProviderContainer(
      overrides: [bookingRepositoryProvider.overrideWithValue(booking)],
    );
    addTearDown(container.dispose);
    container.read(bookingDraftProvider.notifier).start(fakeDraft());
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const BookingDateScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(clock12(540)));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(HFPrimaryButton));
    await tester.pumpAndSettle();

    booking
      ..starts = [660]
      ..refusal = ApiFailure(
        code: refusal.code,
        message: refusal.message,
        details: refusal.details,
      );
    await tester.tap(find.text('Send Request  →'));
    await tester.pumpAndSettle();
    expect(find.text(refusal.message), findsOneWidget);
    return container;
  }

  for (final (name, refusal) in const [
    (
      'taken (409)',
      ApiFailure<Never>(
        code: 'DUPLICATE_RESOURCE',
        message: 'That teacher is no longer available.',
        details: {'fromMinute': 540},
      ),
    ),
    (
      'closed (400)',
      ApiFailure<Never>(
        code: 'VALIDATION_FAILED',
        message: 'This trainer is not available then.',
      ),
    ),
  ]) {
    testWidgets('$name: the time is dropped and the times are read again', (
      tester,
    ) async {
      final container = await refusedThenEdit(tester, refusal);
      expect(container.read(bookingDraftProvider)!.slot, isNull);
      expect(
        tester.widget<ElevatedButton>(find.byType(ElevatedButton)).enabled,
        isFalse,
      );

      await tester.tap(find.text('EDIT'));
      await tester.pumpAndSettle();
      final grid = tester.widget<SlotGrid>(find.byType(SlotGrid));
      expect(grid.slots.map((s) => s.fromMinute), [660]);
      expect(grid.selected, isNull);
    });
  }

  testWidgets('no network keeps the chosen time', (tester) async {
    final container = await refusedThenEdit(
      tester,
      const ApiFailure(code: ApiErrorCode.network, message: FakeCatalog.down),
    );
    expect(container.read(bookingDraftProvider)!.slot?.fromMinute, 540);
  });
}
