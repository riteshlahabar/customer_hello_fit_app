import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../catalog/data/catalog_models.dart';
import 'radio_dot.dart';

/// "Choose your service" as radio cards (client, 11-12-2026 — was a
/// dropdown), drawn like the package cards under it.
///
/// **Nothing is selected until the customer picks**: a package shows no money
/// until a service supplies the rate its percent applies to, so a
/// pre-selected service would price packages the customer never chose.
class ServiceRadioList extends StatelessWidget {
  const ServiceRadioList({
    super.key,
    required this.services,
    required this.selected,
    required this.onSelect,
  });

  final List<ServiceSummary> services;
  final ServiceSummary? selected;
  final ValueChanged<ServiceSummary> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'CHOOSE YOUR SERVICE',
          style: TextStyle(
            fontFamily: HFFonts.body,
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: .9,
            color: HFColors.muted,
          ),
        ),
        const SizedBox(height: 8),
        for (final service in services)
          _ServiceOption(
            service: service,
            selected: service.id == selected?.id,
            onTap: () => onSelect(service),
          ),
      ],
    );
  }
}

class _ServiceOption extends StatelessWidget {
  const _ServiceOption({
    required this.service,
    required this.selected,
    required this.onTap,
  });

  final ServiceSummary service;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Material(
        color: selected ? HFColors.panelSoft : HFColors.listCardFill,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? HFColors.primary : HFColors.listCardBorder,
                width: selected ? 1.4 : 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RadioDot(selected: selected),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.name,
                        style: const TextStyle(
                          fontFamily: HFFonts.body,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: HFColors.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${service.durationMin} minutes per session · '
                        '₹${service.basePrice.round()} session rate',
                        style: const TextStyle(
                          fontFamily: HFFonts.body,
                          fontSize: 9,
                          height: 1.45,
                          color: HFColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
