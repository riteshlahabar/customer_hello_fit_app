import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../data/provider_models.dart';

/// Page 15's service list — what this trainer is approved to teach, each at
/// its own admin-set price.
///
/// **Prices are the admin's** (client, 17-11-2026), so a provider profile
/// shows the service rate, not a figure they chose.
///
/// **Read-only since 28-11-2026** (client). Each row used to carry a `BOOK`
/// button that started the flow on this trainer and this service, and it was
/// the only entry point there was. It started a draft with **no package**,
/// so every booking made from here was priced at one session, one person,
/// full rate — the website sells the same service cheaper on a package, and
/// the two surfaces disagreed on what one session costs. The flow now starts
/// at the service and package picker and reaches the trainer last, as on the
/// website, so page 15 is a profile you read: the rates below are what the
/// packages apply their percent to.
class TrainerServicesBlock extends StatelessWidget {
  const TrainerServicesBlock({super.key, required this.trainer});

  final ProviderDetail trainer;

  @override
  Widget build(BuildContext context) {
    if (trainer.services.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Head('Services'),
        for (final service in trainer.services) _Row(service: service),
        if (trainer.areas.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'Trains in ${trainer.areas.map((a) => a.name).join(', ')}',
              style: const TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 9,
                color: HFColors.softMuted,
              ),
            ),
          ),
      ],
    );
  }
}

class _Head extends StatelessWidget {
  const _Head(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 9),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: HFFonts.display,
          fontWeight: FontWeight.w400,
          fontSize: 18,
          color: HFColors.ink,
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.service});

  final ProviderService service;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: HFColors.listCardFill,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: HFColors.listCardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name,
                  style: const TextStyle(
                    fontFamily: HFFonts.body,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: HFColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${service.categoryName} · ${service.durationMin} min',
                  style: const TextStyle(
                    fontFamily: HFFonts.body,
                    fontSize: 9,
                    color: HFColors.muted,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\u20b9${service.price.round()}',
                style: const TextStyle(
                  fontFamily: HFFonts.display,
                  fontWeight: FontWeight.w400,
                  fontSize: 17,
                  color: HFColors.ink,
                ),
              ),
              const Text(
                'per session',
                style: TextStyle(
                  fontFamily: HFFonts.body,
                  fontSize: 8,
                  color: HFColors.softMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
