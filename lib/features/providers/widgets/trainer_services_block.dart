import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../data/provider_models.dart';
import 'trainer_service_row.dart';

/// Page 15's service list — what this trainer is approved to teach, each at
/// its own admin-set price, and **each opening onto the packages it is sold
/// on** (client, 04-12-2026: *"when customer click on trainer then its
/// services shown, under this services show its packages and customer able
/// to also book session from this"*).
///
/// **Prices are the admin's** (client, 17-11-2026), so a provider profile
/// shows the service rate, not a figure they chose. The packages underneath
/// apply their percent to that rate.
///
/// ## Why it is bookable again
///
/// Each row used to carry a `BOOK` button, deleted 28-11-2026, because it
/// started a draft with **no package**: every booking made from here was
/// priced at one session, one person, full rate, the website sold the same
/// service cheaper on a package, and the two surfaces disagreed on what one
/// session costs. The block became a read-only rate list and page 27's pill
/// became the only way in.
///
/// Booking lives here again, and that fault cannot return: the customer
/// picks a **package** under the service before anything is pushed, so the
/// draft is born with `packageId`, `sessionCount` and `persons` exactly as
/// the service-first flow builds it. → `trainer_booking_start.dart`
///
/// The service-first flow is untouched (client, 04-12-2026) — page 27's pill
/// still runs service → package → trainer for a customer with no trainer in
/// mind. This is the second way in, not a replacement.
class TrainerServicesBlock extends StatefulWidget {
  const TrainerServicesBlock({super.key, required this.trainer});

  final ProviderDetail trainer;

  @override
  State<TrainerServicesBlock> createState() => _State();
}

class _State extends State<TrainerServicesBlock> {
  /// Which row is open, or null. **One at a time** — see `TrainerServiceRow`.
  String? _openServiceId;

  void _toggle(String serviceId) => setState(
    () => _openServiceId = _openServiceId == serviceId ? null : serviceId,
  );

  @override
  Widget build(BuildContext context) {
    final trainer = widget.trainer;
    if (trainer.services.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Head('Services'),
        const _Hint(),
        for (final service in trainer.services)
          TrainerServiceRow(
            trainer: trainer,
            service: service,
            open: _openServiceId == service.id,
            onToggle: () => _toggle(service.id),
          ),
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
      padding: const EdgeInsets.only(top: 20, bottom: 4),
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

/// The rows no longer only inform, so they say they can be opened — an
/// accordion with no affordance reads as a list that happens to move.
class _Hint extends StatelessWidget {
  const _Hint();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: 9),
      child: Text(
        'Tap a service to see its packages and book a session.',
        style: TextStyle(
          fontFamily: HFFonts.body,
          fontSize: 9,
          color: HFColors.muted,
        ),
      ),
    );
  }
}
