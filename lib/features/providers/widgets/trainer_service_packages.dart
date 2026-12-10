import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/hf_primary_button.dart';
import '../../booking/flow/widgets/flow_failed.dart';
import '../../booking/flow/widgets/flow_parts.dart';
import '../../booking/start/start_providers.dart';
import '../../booking/start/widgets/package_option.dart';
import '../../catalog/data/package_models.dart';
import '../data/provider_models.dart';
import '../trainer_booking_start.dart';

/// The packages sold on one of the trainer's services, opened under its row
/// on page 15 (client, 04-12-2026).
///
/// It reads the same `GET /packages?serviceId=` as the booking flow's own
/// `PackageList` — through the very same `servicePackagesProvider`, so a
/// service opened here and then booked the other way does not fetch twice —
/// and draws the same `PackageOption` cards, so a package is described
/// identically wherever the customer meets it. **No new backend**: the
/// profile call gives the services, this gives their packages.
///
/// Prices arrive filled because `serviceId` is passed; a package holds a
/// percent, and the money is the service's admin-set rate.
class TrainerServicePackages extends ConsumerStatefulWidget {
  const TrainerServicePackages({
    super.key,
    required this.trainer,
    required this.service,
  });

  final ProviderDetail trainer;
  final ProviderService service;

  @override
  ConsumerState<TrainerServicePackages> createState() => _State();
}

class _State extends ConsumerState<TrainerServicePackages> {
  ServicePackage? _pack;

  void _book() {
    final pack = _pack;
    if (pack == null) return;

    startBookingFromTrainer(
      context,
      ref,
      trainer: widget.trainer,
      service: widget.service,
      pack: pack,
    );
  }

  @override
  Widget build(BuildContext context) {
    final serviceId = widget.service.id;
    final packages = ref.watch(servicePackagesProvider(serviceId));

    return Padding(
      padding: const EdgeInsets.only(top: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          switch (packages) {
            AsyncData(:final value) when value.isEmpty => FlowNote(
              icon: Icons.info_outline,
              // A package is required, so a service with none cannot be
              // booked at all — said plainly rather than left as a dead CTA.
              text:
                  'No package is published for ${widget.service.name} yet, '
                  'so it cannot be booked.',
            ),
            AsyncData(:final value) => Column(
              children: [
                for (final pack in value)
                  PackageOption(
                    pack: pack,
                    selected: pack.id == _pack?.id,
                    onTap: () => setState(() => _pack = pack),
                  ),
                const SizedBox(height: 4),
                HFPrimaryButton(
                  label: 'Book Session',
                  onPressed: _pack == null ? null : _book,
                ),
                _Footnote(chosen: _pack != null),
              ],
            ),
            AsyncError(:final error) => FlowFailed(
              message: error.toString().replaceFirst('Exception: ', ''),
              onRetry: () => ref.invalidate(servicePackagesProvider(serviceId)),
            ),
            _ => const Padding(
              padding: EdgeInsets.symmetric(vertical: 22),
              child: Center(
                child: CircularProgressIndicator(color: HFColors.primary),
              ),
            ),
          },
        ],
      ),
    );
  }
}

class _Footnote extends StatelessWidget {
  const _Footnote({required this.chosen});

  final bool chosen;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        chosen
            // Never "confirmed": §4.7 has the trainer accept or decline, and
            // payment comes after that.
            ? 'Next you pick the address, the day and the time. The request '
                  'goes to this trainer, who accepts or declines it.'
            : 'Choose a package first — it sets the price, the session count '
                  'and the group size.',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: HFFonts.body,
          fontSize: 9,
          height: 1.5,
          color: HFColors.faintMuted,
        ),
      ),
    );
  }
}
