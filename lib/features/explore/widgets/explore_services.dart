import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../../booking/start/booking_start_screen.dart';
import '../../catalog/catalog_providers.dart';
import '../../catalog/data/catalog_models.dart';
import '../../questionnaire/presentation/before_trainer_gate.dart';

/// The categories, as tappable cards, at the head of the Explore tab (client,
/// 11-12-2026: categories here, not services). Admin-managed — whatever
/// `GET /categories` returns, nothing hard-coded.
///
/// A tap asks the BEFORE_TRAINER questions, then opens "Book a session" with
/// only that category's services: service next, then package, then trainer.
class ExploreServices extends ConsumerWidget {
  const ExploreServices({super.key});

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    ServiceCategory category,
  ) async {
    final answers = await askBeforeTrainer(
      context,
      ref,
      serviceId: category.id,
      serviceName: category.name,
    );
    if (answers == null || !context.mounted) return;
    await BookingStartScreen.push(
      context,
      category: category,
      categoryAnswers: answers,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(serviceCategoriesProvider).value ?? const [];
    if (categories.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'EXPLORE SERVICES',
            style: TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.7,
              color: HFColors.primary,
            ),
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.7,
            children: [
              for (final c in categories)
                _CategoryCard(category: c, onTap: () => _open(context, ref, c)),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category, required this.onTap});

  final ServiceCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: HFColors.listCardFill,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: HFColors.listCardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              category.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 12,
                height: 1.3,
                fontWeight: FontWeight.w700,
                color: HFColors.ink,
              ),
            ),
            Text(
              category.serviceCount == 1
                  ? '1 service'
                  : '${category.serviceCount} services',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 9,
                color: HFColors.muted,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
