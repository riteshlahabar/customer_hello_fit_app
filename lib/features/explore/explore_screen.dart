import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../booking/start/start_providers.dart';
import '../catalog/catalog_providers.dart';
import 'widgets/explore_services.dart';

/// The Explore tab — **services only** (client, 11-12-2026). Trainers are
/// seen only after the service's questions are answered: service card ->
/// BEFORE_TRAINER questions -> package -> trainer. The old page 10 trainer
/// search (header, search, location, chips, sort, results) is off this tab.
///
/// Was: page 10, Search Trainers.
///
/// The design's `.screen` scrolls its header away with the results, so there
/// is no AppBar; `CustomerShell` supplies the bottom nav and the ivory
/// ground. Sections in the design's order: header, search, location, filter
/// chips, sort row, results.
///
/// **This is the app's one search.** Page 09's search box hands off here
/// rather than querying, so there is a single `q` implementation.
///
/// Not reached from here: page 11 Search Filters, which is a sheet over this
/// screen and is unbuilt — page 10 draws no filter button of its own, only
/// the chip rail, so nothing is missing from this conversion.
class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // No `SafeArea` here: `CustomerShell` owns the status-bar inset for
    // every tab (client, 27-11-2026 — one app bar for all screens).
    return RefreshIndicator(
      color: HFColors.primary,
      onRefresh: () async {
        ref.invalidate(serviceCategoriesProvider);
        ref.invalidate(bookableServicesProvider);
        // The list shows its own failure; the pull only has to end.
        try {
          await ref.read(serviceCategoriesProvider.future);
        } catch (_) {}
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, HFSpacing.lg),
        children: const [ExploreServices()],
      ),
    );
  }
}
