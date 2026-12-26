import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../profile/data/profile_models.dart';
import '../data/booking_models.dart';

/// What pages 17-20 collect before `POST /app/customer/bookings`.
///
/// **The app's flow is not the website's wizard.** The website asks all of
/// this in one four-tab `BookingWizard`; the supplied app designs are four
/// separate screens, so the answers live here and each screen reads the one
/// field it owns. Nothing is written to the API until page 20's CTA.
///
/// **A package is required** (client, 28-11-2026 — the app follows the
/// website, whose `steps.ts` refuses step 1 without one). It carries the
/// session count, the head count and the only discount there is, so a flow
/// without one priced every booking at one session, one person, full rate —
/// the same booking cost more in the app than on the site. The draft is
/// therefore only ever built by the service-and-package screen, which is why
/// the package fields are required and not nullable.
class BookingDraft {
  const BookingDraft({
    required this.serviceId,
    required this.serviceName,
    required this.durationMin,
    required this.unitPrice,
    required this.categoryId,
    required this.categoryName,
    required this.packageId,
    required this.packageName,
    required this.sessionCount,
    required this.persons,
    required this.freeSessionCount,
    required this.validityDays,
    required this.percentAdjust,
    this.packagePrice,
    this.perSessionPrice,
    this.instructorId,
    this.instructorName,
    this.instructorPhotoUrl,
    this.address,
    this.date,
    this.slot,
    this.couponCode,
  });

  final String serviceId;
  final String serviceName;
  final int durationMin;
  final double unitPrice;
  final String categoryId;
  final String categoryName;

  /// The chosen package. `participantCount` on the create may only be the
  /// package's own [persons] — anything else is a 400.
  final String packageId;
  final String packageName;
  final int sessionCount;
  final int persons;
  final int freeSessionCount;
  final int validityDays;

  /// Negative is a discount off the session rate. The only one there is.
  final double percentAdjust;

  /// What `GET /packages?serviceId=` priced it at — a label for the summary.
  /// The figures charged are always the server's, from `POST /bookings/quote`.
  final double? packagePrice;
  final double? perSessionPrice;

  /// The customer's chosen provider (§3.6) — required by the flow since
  /// 28-11-2026: the trainer step cannot be skipped, so no app booking falls
  /// to the auto-assign cascade. Nullable only because the field is set one
  /// screen after the draft is born.
  final String? instructorId;
  final String? instructorName;
  final String? instructorPhotoUrl;

  /// Page 17. `GET /slots` is computed against the session address, so this
  /// is answered **before** the day and the time.
  final Address? address;

  /// Page 19, the calendar day.
  final DateTime? date;

  /// Page 19, the start time the API offered for that day and address.
  final SessionSlot? slot;

  /// Page 20's coupon row, validated server-side before it is kept.
  final String? couponCode;

  bool get hasLocation => address != null;
  bool get hasSlot => date != null && slot != null;

  BookingDraft copyWith({
    String? instructorId,
    String? instructorName,
    String? instructorPhotoUrl,
    Address? address,
    DateTime? date,
    SessionSlot? slot,
    String? couponCode,
    bool clearSlot = false,
    bool clearCoupon = false,
  }) => BookingDraft(
    serviceId: serviceId,
    serviceName: serviceName,
    durationMin: durationMin,
    unitPrice: unitPrice,
    categoryId: categoryId,
    categoryName: categoryName,
    packageId: packageId,
    packageName: packageName,
    sessionCount: sessionCount,
    persons: persons,
    freeSessionCount: freeSessionCount,
    validityDays: validityDays,
    percentAdjust: percentAdjust,
    packagePrice: packagePrice,
    perSessionPrice: perSessionPrice,
    instructorId: instructorId ?? this.instructorId,
    instructorName: instructorName ?? this.instructorName,
    instructorPhotoUrl: instructorPhotoUrl ?? this.instructorPhotoUrl,
    address: address ?? this.address,
    date: date ?? this.date,
    slot: clearSlot ? null : (slot ?? this.slot),
    couponCode: clearCoupon ? null : (couponCode ?? this.couponCode),
  );
}

/// The flow's single piece of state, held above the pushed routes.
///
/// A provider rather than constructor arguments: pages 19 and 20 both let the
/// customer go back and change an earlier answer, and page 20's "Change"
/// rows pop two screens at once. Threading a draft through four constructors
/// would leave each screen holding a copy that the one behind it has moved on
/// from.
class BookingDraftNotifier extends Notifier<BookingDraft?> {
  @override
  BookingDraft? build() => null;

  /// Begins a flow. **Two callers, one draft** (client, 04-12-2026):
  /// `TrainerPickScreen`, the last step of page 27's service → package →
  /// trainer flow, and `startBookingFromTrainer`, page 15's packages opened
  /// under a service. Both hand over a draft that already carries the
  /// package and the trainer, so nothing downstream can tell them apart.
  void start(BookingDraft draft) => state = draft;

  /// The trainer step. Mandatory (client, 28-11-2026): the customer always
  /// picks, and the provider then accepts or rejects (§3.6 → §4.7).
  void setInstructor({
    required String id,
    required String name,
    String? photoUrl,
  }) => state = state?.copyWith(
    instructorId: id,
    instructorName: name,
    instructorPhotoUrl: photoUrl,
  );

  /// **Changing the address drops the slot**, because the start times the API
  /// returned were computed for the old one — a session's travel window is
  /// part of whether the provider is free.
  void setAddress(Address address) =>
      state = state?.copyWith(address: address, clearSlot: true);

  /// **Changing the day drops the slot** for the same reason.
  void setDate(DateTime date) =>
      state = state?.copyWith(date: date, clearSlot: true);

  void setSlot(SessionSlot slot) => state = state?.copyWith(slot: slot);

  /// The chosen time turned out to be taken; the day stays.
  void clearSlot() => state = state?.copyWith(clearSlot: true);

  void setCoupon(String? code) => state = code == null || code.isEmpty
      ? state?.copyWith(clearCoupon: true)
      : state?.copyWith(couponCode: code);

  void clear() => state = null;
}

final bookingDraftProvider =
    NotifierProvider<BookingDraftNotifier, BookingDraft?>(
      BookingDraftNotifier.new,
    );
