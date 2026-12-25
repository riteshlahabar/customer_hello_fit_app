import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_result.dart';
import '../../core/network/no_auto_retry.dart';
import '../../core/providers.dart';
import 'data/catalog_models.dart';

/// `GET /categories`, live rows only — shared, because two tabs want the same
/// list: page 09's four tiles and page 10's filter chips.
///
/// It sits here rather than in either feature because `CustomerShell` keeps
/// every tab alive in an `IndexedStack`, so a copy per feature would fire the
/// same request twice on every launch.
///
/// Empty categories are dropped: a tile or a chip that leads to no services
/// is a dead end. A failure throws: Explore shows it with a retry, since an
/// empty list there reads as "nothing published". The dashboard and the chips
/// read `.value`, so for them a failure still only hides the section.
final serviceCategoriesProvider =
    FutureProvider<List<ServiceCategory>>((ref) async {
  final result = await ref.watch(catalogRepositoryProvider).categories();

  return switch (result) {
    ApiSuccess(:final data) =>
      data.where((c) => c.serviceCount > 0).toList(growable: false),
    ApiFailure(:final message) => throw Exception(message),
  };
}, retry: noAutoRetry);
