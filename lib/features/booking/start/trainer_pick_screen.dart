import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_result.dart';
import '../../../core/network/no_auto_retry.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/hf_page_title.dart';
import '../../catalog/data/catalog_models.dart';
import '../../catalog/data/package_models.dart';
import '../../providers/data/provider_models.dart';
import '../flow/booking_draft.dart';
import '../flow/booking_location_screen.dart';
import '../flow/widgets/flow_failed.dart';
import '../flow/widgets/flow_parts.dart';
import 'widgets/booking_context_strip.dart';
import 'widgets/trainer_choice_tile.dart';

/// The flow's third question — the trainer, narrowed to the chosen service.
///
/// The app's copy of `/find-a-trainer?service=&package=`: `GET /providers`
/// with `serviceId`, which returns only the providers **an administrator
/// approved for that service** (`SearchProvidersQueryDto.serviceId`). A
/// provider approved for Hatha Yoga must not be offered for Power Yoga just
/// because both sit under Yoga, so this filter is the service's, never the
/// category's.
///
/// **The step cannot be skipped** (client, 28-11-2026). The website offers
/// "HelloFit will assign one after payment"; the app does not — §3.6 has the
/// customer choose and §4.7 has the provider accept or reject, so no app
/// booking reaches the auto-assign cascade.
///
/// Picking starts the [BookingDraft] and pushes page 17; the draft is born
/// here rather than on the previous screen because this is the first moment
/// every required answer exists.
class TrainerPickScreen extends ConsumerWidget {
  const TrainerPickScreen({
    super.key,
    required this.service,
    required this.pack,
    this.questionIds = '',
  });

  final ServiceSummary service;
  final ServicePackage pack;

  /// Comma-joined ids of restricting health questions answered "Yes" (''
  /// = no restriction); the server picks the qualified trainers.
  final String questionIds;

  bool get restricted => questionIds.isNotEmpty;

  static Future<void> push(
    BuildContext context, {
    required ServiceSummary service,
    required ServicePackage pack,
    String questionIds = '',
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => TrainerPickScreen(
        service: service,
        pack: pack,
        questionIds: questionIds,
      ),
    ),
  );

  void _select(BuildContext context, WidgetRef ref, ProviderSummary trainer) {
    ref
        .read(bookingDraftProvider.notifier)
        .start(
          BookingDraft(
            serviceId: service.id,
            serviceName: service.name,
            durationMin: service.durationMin,
            unitPrice: service.basePrice,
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
            instructorId: trainer.id,
            instructorName: trainer.name,
            instructorPhotoUrl: trainer.photoUrl,
          ),
        );

    BookingLocationScreen.push(context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = (serviceId: service.id, questionIds: questionIds);
    final trainers = ref.watch(serviceTrainersProvider(key));

    return Scaffold(
      backgroundColor: HFColors.ivory,
      appBar: flowAppBar('CHOOSE TRAINER'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, HFSpacing.lg),
        children: [
          const HFPageTitle(
            eyebrow: 'WHO WILL TRAIN YOU',
            sub:
                'These are the trainers approved to teach this service. Your '
                'request goes to the one you pick, and they accept or decline.',
          ),
          BookingContextStrip(service: service, pack: pack),
          if (restricted)
            const FlowNote(
              icon: Icons.health_and_safety_outlined,
              text: 'Showing trainers qualified for special care',
            ),
          switch (trainers) {
            AsyncData(:final value) when value.isEmpty => FlowNote(
              icon: Icons.info_outline,
              text: restricted
                  ? 'No trainer qualified for special care teaches '
                        '${service.name} yet.'
                  : 'No trainer is approved for ${service.name} yet. Go back '
                        'and pick another service.',
            ),
            AsyncData(:final value) => Column(
              children: [
                for (final trainer in value)
                  TrainerChoiceTile(
                    trainer: trainer,
                    onSelect: () => _select(context, ref, trainer),
                  ),
              ],
            ),
            AsyncError(:final error) => FlowFailed(
              message: error.toString().replaceFirst('Exception: ', ''),
              onRetry: () => ref.invalidate(serviceTrainersProvider(key)),
            ),
            _ => const Padding(
              padding: EdgeInsets.only(top: 40),
              child: Center(
                child: CircularProgressIndicator(color: HFColors.primary),
              ),
            ),
          },
        ],
      ),
    );
  }
}

/// `GET /providers?serviceId=` — the providers approved for one service.
///
/// A record family, not a bare string, so a later filter (city, rating) can
/// join the key without changing every call site.
///
/// Read afresh for each booking, so a trainer just approved is seen. The start
/// screen holds it, so a step back to the packages does not read it again.
final serviceTrainersProvider = FutureProvider.autoDispose
    .family<List<ProviderSummary>, ({String serviceId, String questionIds})>((
      ref,
      key,
    ) async {
      final result = await ref
          .watch(providerRepositoryProvider)
          .search(serviceId: key.serviceId, questionIds: key.questionIds);

      return switch (result) {
        ApiSuccess(:final data) => data,
        ApiFailure(:final message) => throw Exception(message),
      };
    }, retry: noAutoRetry);
