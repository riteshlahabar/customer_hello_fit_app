import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../../booking/flow/widgets/flow_failed.dart';
import '../../booking/start/booking_start_screen.dart';
import '../../catalog/catalog_providers.dart';
import '../../catalog/data/catalog_models.dart';
import '../../questionnaire/presentation/before_trainer_gate.dart';
import 'explore_category_row.dart';
import 'explore_category_search.dart';

/// The Explore tab body — `HelloFit_Explore_Services_Row_Design_v2.html`
/// (client, 11-12-2026), without the headline block above the search (client,
/// same day). Categories come from `GET /categories`, nothing hard-coded.
///
/// A row asks the BEFORE_TRAINER questions, then opens "Book a session" with
/// only that category's services: service next, then package, then trainer.
class ExploreServices extends ConsumerStatefulWidget {
  const ExploreServices({super.key});

  @override
  ConsumerState<ExploreServices> createState() => _State();
}

class _State extends ConsumerState<ExploreServices> {
  String _query = '';

  Future<void> _open(ServiceCategory category) async {
    final answers = await askBeforeTrainer(
      context,
      ref,
      serviceId: category.id,
      serviceName: category.name,
      categoryId: category.id,
    );
    if (answers == null || !mounted) return;
    await BookingStartScreen.push(
      context,
      category: category,
      categoryAnswers: answers,
    );
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(serviceCategoriesProvider);
    final all = async.value ?? const <ServiceCategory>[];
    // Rows already here stay up when a refresh fails.
    final failed = async.hasError && all.isEmpty;
    final q = _query.trim().toLowerCase();
    final shown = q.isEmpty
        ? all
        : all.where((c) => c.name.toLowerCase().contains(q)).toList();

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExploreCategorySearch(onChanged: (v) => setState(() => _query = v)),
          const SizedBox(height: 17),
          _ListLabel(count: failed ? null : shown.length),
          const SizedBox(height: 9),
          if (failed)
            FlowFailed(
              message: async.error.toString().replaceFirst('Exception: ', ''),
              onRetry: () => ref.invalidate(serviceCategoriesProvider),
            )
          else if (async.isLoading && all.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 40),
              child: Center(
                child: CircularProgressIndicator(color: HFColors.primary),
              ),
            )
          else if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 30),
              child: Text(
                all.isEmpty
                    ? 'No category is published yet.'
                    : 'No category matches "${_query.trim()}".',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: HFFonts.body,
                  fontSize: 11,
                  color: HFColors.muted,
                ),
              ),
            )
          else
            for (final (i, c) in shown.indexed) ...[
              if (i > 0) const SizedBox(height: 8),
              ExploreCategoryRow(
                category: c,
                index: all.indexOf(c),
                onTap: () => _open(c),
              ),
            ],
        ],
      ),
    );
  }
}

/// "ALL CATEGORIES" left, "9 categories" right — no number when the list
/// could not be read, because "0 categories" would be a wrong answer.
class _ListLabel extends StatelessWidget {
  const _ListLabel({required this.count});

  final int? count;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 2),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'ALL CATEGORIES',
          style: TextStyle(
            fontFamily: HFFonts.body,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.9,
            color: HFColors.ink,
          ),
        ),
        if (count != null)
          Text(
            count == 1 ? '1 category' : '$count categories',
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 10,
              color: Color(0xFF8D8379),
            ),
          ),
      ],
    ),
  );
}
