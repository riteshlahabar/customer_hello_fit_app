import 'package:customer_app/core/network/api_result.dart';
import 'package:customer_app/core/providers.dart';
import 'package:customer_app/core/theme/app_theme.dart';
import 'package:customer_app/features/booking/booking_detail_screen.dart';
import 'package:customer_app/features/booking/bookings_screen.dart';
import 'package:customer_app/features/booking/data/booking_detail_models.dart';
import 'package:customer_app/features/booking/data/booking_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// The Start OTP becomes the End OTP on the server, while this app sits in
/// the customer's pocket. What it shows when they look again must be the code
/// that is due now.
class _Server implements BookingRepository {
  bool started = false;
  bool offline = false;

  Map<String, dynamic> get _json => {
    'id': 'bkg-1',
    'code': 'HF-1',
    'payable': 800,
    'service': {'id': 'svc-1', 'name': 'Yoga', 'durationMin': 60},
    'sessions': [
      {
        'id': 'ses-1',
        'sequence': 1,
        'fromMinute': 450,
        'toMinute': 510,
        'status': started ? 'IN_PROGRESS' : 'ASSIGNED',
        'sessionDate': '24-12-2026',
        'checkInOtp': started ? null : '4821',
        'checkOutOtp': started ? '7360' : null,
      },
    ],
  };

  static const _down = 'No connection';

  @override
  Future<ApiResult<List<BookingSummary>>> bookings({
    BookingFilter? filter,
  }) async => offline
      ? const ApiFailure(code: 'NETWORK', message: _down)
      : ApiSuccess([BookingSummary.fromJson(_json)]);

  @override
  Future<ApiResult<BookingDetail>> booking(String id) async => offline
      ? const ApiFailure(code: 'NETWORK', message: _down)
      : ApiSuccess(BookingDetail.fromJson(_json));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Future<_Server> open(WidgetTester tester, Widget screen) async {
    final server = _Server();
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [bookingRepositoryProvider.overrideWithValue(server)],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(body: screen),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return server;
  }

  Future<void> leaveAndReturn(WidgetTester tester) async {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('My Bookings shows the End OTP on coming back', (tester) async {
    final server = await open(tester, const BookingsScreen());
    expect(find.text('START OTP'), findsOneWidget);

    server.started = true;
    await leaveAndReturn(tester);

    expect(find.text('END OTP'), findsOneWidget);
    expect(find.text('7360'), findsOneWidget);
    expect(find.text('START OTP'), findsNothing);
    expect(find.text('4821'), findsNothing);
  });

  testWidgets('Booking Details shows the End OTP on coming back', (
    tester,
  ) async {
    final server = await open(
      tester,
      const BookingDetailScreen(bookingId: 'bkg-1'),
    );
    expect(find.text('START OTP'), findsOneWidget);

    server.started = true;
    await leaveAndReturn(tester);

    expect(find.text('END OTP'), findsOneWidget);
    expect(find.text('START OTP'), findsNothing);
  });

  testWidgets('coming back with no network keeps the OTP on screen', (
    tester,
  ) async {
    final server = await open(
      tester,
      const BookingDetailScreen(bookingId: 'bkg-1'),
    );

    server.offline = true;
    await leaveAndReturn(tester);

    expect(find.text('START OTP'), findsOneWidget);
    expect(find.text('No connection'), findsNothing);
  });

  testWidgets('opening Details refreshes it and the list behind it', (
    tester,
  ) async {
    final server = await open(tester, const BookingsScreen());
    final details = find.text('Details');

    await tester.ensureVisible(details);
    await tester.tap(details);
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    server.started = true;
    await tester.tap(details);
    await tester.pumpAndSettle();
    expect(find.text('END OTP'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('7360'), findsOneWidget);
    expect(find.text('4821'), findsNothing);
  });
}
