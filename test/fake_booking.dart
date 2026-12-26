import 'package:customer_app/core/network/api_result.dart';
import 'package:customer_app/features/booking/data/booking_detail_models.dart';
import 'package:customer_app/features/booking/data/booking_models.dart';
import 'package:customer_app/features/booking/data/booking_repository.dart';
import 'package:customer_app/features/booking/data/booking_session_models.dart';
import 'package:customer_app/features/booking/flow/booking_draft.dart';
import 'package:customer_app/features/profile/data/profile_models.dart';

import 'fake_catalog.dart';

/// The slot, open-day and price reads as `BE` answers them, each with its own
/// switch for no network.
class FakeBooking implements BookingRepository {
  static final day = DateTime(2030, 1, 15);

  bool slotsDown = false;
  bool datesDown = false;
  bool quoteDown = false;
  double payable = 1180;

  /// The start times still free, in minutes.
  List<int> starts = [540];

  /// What the create answers when it is refused.
  ApiFailure<BookingCreated>? refusal;
  bool bookingDown = false;

  /// While set, the price answers only once this completes.
  Future<void>? quoteWait;

  Future<ApiResult<BookingQuote>> _quote() async {
    if (quoteWait case final wait?) await wait;
    return _answer(
      quoteDown,
      BookingQuote.fromJson({'unitPrice': 1000, 'payable': payable}),
    );
  }

  Future<ApiResult<T>> _answer<T>(bool down, T data) => Future.value(
    down
        ? const ApiFailure(code: 'NETWORK', message: FakeCatalog.down)
        : ApiSuccess(data),
  );

  @override
  dynamic noSuchMethod(Invocation call) => switch (call.memberName) {
    #slots => _answer<List<SessionSlot>>(slotsDown, [
      for (final start in starts)
        SessionSlot(
          fromMinute: start,
          toMinute: start + 60,
          fromTime: '${start ~/ 60}:00',
          toTime: '${start ~/ 60 + 1}:00',
          availableInstructors: 1,
        ),
    ]),
    #openDates => _answer<Set<DateTime>>(datesDown, {day}),
    #quote => _quote(),
    #create => Future<ApiResult<BookingCreated>>.value(refusal!),
    #booking => _answer(
      bookingDown,
      BookingDetail.fromJson({'id': 'b1', 'code': 'HF-1', 'payable': payable}),
    ),
    #bookings => _answer<List<BookingSummary>>(bookingDown, const []),
    _ => super.noSuchMethod(call),
  };
}

/// A draft with every answer the date and the summary screens need.
BookingDraft fakeDraft() => BookingDraft(
  serviceId: 'svc1',
  serviceName: 'Hatha Yoga',
  durationMin: 60,
  unitPrice: 1000,
  categoryId: 'Yoga',
  categoryName: 'Yoga',
  packageId: 'pack-1',
  packageName: 'Starter',
  sessionCount: 1,
  persons: 1,
  freeSessionCount: 0,
  validityDays: 30,
  percentAdjust: 0,
  instructorId: 'i1',
  instructorName: 'Asha Rao',
  address: const Address(
    id: 'a1',
    label: 'Home',
    line1: '12 Lake Road',
    pincode: '411001',
    isDefault: true,
  ),
  date: FakeBooking.day,
);
