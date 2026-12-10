import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../../booking/start/booking_start_screen.dart';
import '../../booking/start/start_providers.dart';
import '../../catalog/data/catalog_models.dart';
import '../../questionnaire/presentation/before_trainer_gate.dart';

/// The services, as tappable cards, at the head of the Explore tab (client,
/// 10-12-2026). Admin-managed — whatever `GET /services` returns, nothing
/// hard-coded.
///
/// A tap asks the BEFORE_TRAINER questions, then opens "Book a session" with
/// the service already picked: package next, trainer after.
class ExploreServices extends ConsumerWidget {
  const ExploreServices({super.key});

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    ServiceSummary service,
  ) async {
    final answers = await askBeforeTrainer(
      context,
      ref,
      serviceId: service.id,
      serviceName: service.name,
    );
    if (answers == null || !context.mounted) return;
    await BookingStartScreen.push(context, initialService: service);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final services = ref.watch(bookableServicesProvider).value ?? const [];
    if (services.isEmpty) return const SizedBox.shrink();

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
              for (final s in services)
                _ServiceCard(service: s, onTap: () => _open(context, ref, s)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service, required this.onTap});

  final ServiceSummary service;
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
              service.name,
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
              '${service.categoryName} · ${service.durationMin} min',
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
