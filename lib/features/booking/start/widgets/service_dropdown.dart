import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../catalog/data/catalog_models.dart';

/// "Choose your service" — the website's `ServicePicker`, as a dropdown
/// (client, 28-11-2026: *"first show services dropdown"*).
///
/// **Nothing is selected until the customer picks**, as on the site: a
/// package shows no money until a service supplies the rate its percent
/// applies to, so a pre-selected service would price packages the customer
/// never chose.
class ServiceDropdown extends StatelessWidget {
  const ServiceDropdown({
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
      crossAxisAlignment: CrossAxisAlignment.start,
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
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: HFColors.listCardFill,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: HFColors.listCardBorder),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selected?.id,
              isExpanded: true,
              borderRadius: BorderRadius.circular(13),
              icon: const Icon(
                Icons.keyboard_arrow_down,
                color: HFColors.muted,
              ),
              hint: const Text(
                'Select a service…',
                style: TextStyle(
                  fontFamily: HFFonts.body,
                  fontSize: 12,
                  color: HFColors.softMuted,
                ),
              ),
              items: [
                for (final service in services)
                  DropdownMenuItem(
                    value: service.id,
                    child: Text(
                      service.name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: HFFonts.body,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: HFColors.ink,
                      ),
                    ),
                  ),
              ],
              onChanged: (id) {
                if (id == null) return;
                onSelect(services.firstWhere((s) => s.id == id));
              },
            ),
          ),
        ),
        if (selected != null)
          Padding(
            padding: const EdgeInsets.only(top: 7),
            child: Text(
              '${selected!.categoryName} · ${selected!.durationMin} minutes '
              'per session · ₹${selected!.basePrice.round()} session rate',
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
