import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_result.dart';
import '../../../core/providers.dart';
import '../../catalog/data/catalog_models.dart';
import 'start_providers.dart';

/// The services an Explore category offers, filtered by the health answers
/// (client, 11-12-2026): category -> questions -> services -> package ->
/// trainer.
///
/// Services carry no tier, so "filtered by the answers" means: a service is
/// shown only if at least one trainer the answers allow offers it — the same
/// `GET /providers?serviceId=&questionIds=` the trainer list then runs, so a
/// shown service never leads to an empty trainer list.
///
/// No restricting answer (`questionIds` '') → every service of the category.
/// A search that fails keeps its service: the trainer list shows the error
/// with a retry, rather than a service vanishing on a network blip.
final categoryServicesProvider =
    FutureProvider.family<
      List<ServiceSummary>,
      ({String categoryId, String questionIds})
    >((ref, key) async {
      final all = await ref.watch(bookableServicesProvider.future);
      final inCategory = all
          .where((s) => s.categoryId == key.categoryId)
          .toList();
      if (key.questionIds.isEmpty) return inCategory;

      final repo = ref.watch(providerRepositoryProvider);
      final kept = await Future.wait(
        inCategory.map((service) async {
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
    });
