import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../booking/flow/booking_draft.dart';
import '../booking/flow/booking_location_screen.dart';
import '../catalog/data/package_models.dart';
import '../questionnaire/presentation/before_trainer_gate.dart';
import 'data/provider_models.dart';
import 'widgets/trainer_not_qualified_dialog.dart';

/// Starts a booking from page 15 — **the trainer-first way in** (client,
/// 04-12-2026: *"when customer click on trainer then its services shown,
/// under this services show its packages and customer able to also book
/// session from this"*).
///
/// The flow has two entry points from this day, and the one on page 27 is
/// unchanged. They differ only in which answer is known first:
///
/// - **service → package → trainer**, page 27's `Book Session` pill. The
///   draft is born on `TrainerPickScreen`, the last of the three.
/// - **trainer → service → package**, this one. The trainer is already known,
///   so `TrainerPickScreen` is skipped and the draft is born here, complete.
///
/// Both land on page 17 with every required answer filled, and both carry a
/// package — which is the whole reason page 15's old per-service `BOOK` was
/// deleted on 28-11-2026. That button started a draft with **no** package, so
/// the booking was priced at one session, one person, full rate and the app
/// charged more than the website for the same thing. A package is chosen
/// under the service here, so the two surfaces price alike again.
///
/// **Health questions first** (client, 10-12-2026): the BEFORE_TRAINER set is
/// asked once the service is chosen. If a "Yes" restricts trainers and this
/// one is not among the qualified, the customer is told and sent back to pick
/// another trainer.
Future<void> startBookingFromTrainer(
  BuildContext context,
  WidgetRef ref, {
  required ProviderDetail trainer,
  required ProviderService service,
  required ServicePackage pack,
}) async {
  final answers = await askBeforeTrainer(
    context,
    ref,
    serviceId: service.id,
    serviceName: service.name,
    categoryId: service.categoryId,
  );
  if (answers == null || !context.mounted) return;

  if (answers.restricted) {
    final qualified = await trainerQualifiedForRestricted(
      ref,
      serviceId: service.id,
      questionIds: answers.questionIdsKey,
      trainerId: trainer.id,
    );
    if (!context.mounted) return;
    if (qualified != true) {
      await showTrainerNotQualified(context, couldNotCheck: qualified == null);
      return;
    }
  }

  ref
      .read(bookingDraftProvider.notifier)
      .start(
        BookingDraft(
          serviceId: service.id,
          serviceName: service.name,
          durationMin: service.durationMin,
          // The admin-set service rate (client, 17-11-2026) — the figure the
          // package's percent is worked against, never a provider's own price.
          unitPrice: service.price,
          categoryId: service.categoryId,
          categoryName: service.categoryName,
          packageId: pack.id,
          packageName: pack.name,
          sessionCount: pack.sessionCount,
          persons: pack.persons,
          freeSessionCount: pack.freeSessionCount,
          validityDays: pack.validityDays,
          percentAdjust: pack.percentAdjust,
          packagePrice: pack.price,
          perSessionPrice: pack.perSessionPrice,
          // §3.6 — the customer picks, and §4.7 has the provider accept or
          // decline. Tapping a trainer's own package is that choice, so this
          // request is DIRECT and never reaches the auto-assign cascade.
          instructorId: trainer.id,
          instructorName: trainer.name,
          instructorPhotoUrl: trainer.photoUrl,
        ),
      );

  BookingLocationScreen.push(context);
}
