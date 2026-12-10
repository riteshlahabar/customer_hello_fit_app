import 'package:flutter/material.dart';

import '../../../core/text/money.dart';
import '../../../core/theme/tokens.dart';
import '../data/provider_models.dart';
import 'trainer_service_packages.dart';

/// One service on page 15 — the rate the admin set, and the packages it is
/// sold on folded underneath it (client, 04-12-2026).
///
/// Only one row is open at a time, which is why [open] is told to the row
/// rather than held by it: two open accordions would mean two package lists
/// each with its own `Book Session`, and the customer could not see which
/// one they were about to act on.
class TrainerServiceRow extends StatelessWidget {
  const TrainerServiceRow({
    super.key,
    required this.trainer,
    required this.service,
    required this.open,
    required this.onToggle,
  });

  final ProviderDetail trainer;
  final ProviderService service;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: open ? HFColors.panelSoft : HFColors.listCardFill,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: open ? HFColors.primary : HFColors.listCardBorder,
          width: open ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(13),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(child: _Title(service: service)),
                  _Price(service: service),
                  const SizedBox(width: 4),
                  // Rotating one icon, rather than swapping two, so the row
                  // keeps its width as it opens.
                  AnimatedRotation(
                    turns: open ? .5 : 0,
                    duration: const Duration(milliseconds: 160),
                    child: const Icon(
                      Icons.expand_more,
                      size: 19,
                      color: HFColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (open)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: TrainerServicePackages(trainer: trainer, service: service),
            ),
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.service});

  final ProviderService service;

  @override
  Widget build(BuildContext context) {
    return Column(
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
    );
  }
}

class _Price extends StatelessWidget {
  const _Price({required this.service});

  final ProviderService service;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          rupees(service.price),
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
    );
  }
}
