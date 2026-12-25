import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_result.dart';
import '../../../core/network/no_auto_retry.dart';
import '../../../core/providers.dart';
import '../../catalog/data/catalog_models.dart';
import '../../questionnaire/data/question_models.dart';
import '../../questionnaire/presentation/questionnaire_providers.dart';
import 'service_tier.dart';
import 'start_providers.dart';

/// The services an Explore category offers, filtered by the health answers
/// (client, 11-12-2026): category -> questions -> services -> package ->
/// trainer.
///
/// "Filtered by the answers" means: a service named after a tier needs that
/// tier allowed ([serviceInTiers]), and every service, tiered or not, needs at
/// least one trainer the answers allow to offer it — the same
/// `GET /providers?serviceId=&questionIds=` the trainer list then runs, so a
/// shown service never leads to an empty trainer list.
///
/// Read afresh each time the start screen opens, like the list it filters.
///
/// No restricting answer (`questionIds` '') → every service of the category.
/// A search that fails keeps its service: the trainer list shows the error
/// with a retry, rather than a service vanishing on a network blip.
final categoryServicesProvider = FutureProvider.autoDispose
    .family<List<ServiceSummary>, ({String categoryId, String questionIds})>((
      ref,
      key,
    ) async {
      final all = await ref.watch(bookableServicesProvider.future);
      final inCategory = all
          .where((s) => s.categoryId == key.categoryId)
          .toList();
      if (key.questionIds.isEmpty) return inCategory;

      // Of the services named after a tier, only the tiers the "Yes" answers
      // allow (client, 11-12-2026). One with no tier in its name stays.
      final questions = await ref.watch(
        questionsProvider(QuestionStage.beforeTrainer).future,
      );
      final tiers = allowedTiers(questions, key.questionIds.split(','));
      final fitting = tiers == null
          ? inCategory
          : inCategory.where((s) => serviceInTiers(s.name, tiers)).toList();

      final repo = ref.watch(providerRepositoryProvider);
      final kept = await Future.wait(
        fitting.map((service) async {
          final result = await repo.search(
            serviceId: service.id,
            questionIds: key.questionIds,
            limit: 1,
          );
          return switch (result) {
            ApiSuccess(:final data) => data.isEmpty ? null : service,
            ApiFailure() => service,
          };
        }),
      );
      return kept.whereType<ServiceSummary>().toList(growable: false);
    }, retry: noAutoRetry);
