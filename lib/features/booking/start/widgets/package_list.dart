import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/tokens.dart';
import '../../../catalog/data/package_models.dart';
import '../../flow/widgets/flow_failed.dart';
import '../../flow/widgets/flow_parts.dart';
import '../start_providers.dart';
import 'package_option.dart';

/// The packages sold on the picked service, priced for it.
///
/// A service with no published package **cannot be booked** — the package is
/// required, so this says so plainly instead of leaving the CTA dead with no
/// explanation. That is the website's own wording on `ChosenService`.
class PackageList extends ConsumerWidget {
  const PackageList({
    super.key,
    required this.serviceId,
    required this.serviceName,
    required this.selectedId,
    required this.onSelect,
  });

  final String serviceId;
  final String serviceName;
  final String? selectedId;
  final ValueChanged<ServicePackage> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packages = ref.watch(servicePackagesProvider(serviceId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FlowSectionHead('Choose your package'),
        switch (packages) {
          AsyncData(:final value) when value.isEmpty => FlowNote(
            icon: Icons.info_outline,
            text:
                'No package is published for $serviceName yet, so it cannot '
                'be booked. Pick another service.',
          ),
          AsyncData(:final value) => Column(
            children: [
              for (final pack in value)
                PackageOption(
                  pack: pack,
                  selected: pack.id == selectedId,
                  onTap: () => onSelect(pack),
                ),
            ],
          ),
          AsyncError(:final error) => FlowFailed(
            message: error.toString().replaceFirst('Exception: ', ''),
            onRetry: () => ref.invalidate(servicePackagesProvider(serviceId)),
          ),
          _ => const Padding(
            padding: EdgeInsets.symmetric(vertical: 26),
            child: Center(
              child: CircularProgressIndicator(color: HFColors.primary),
            ),
          ),
        },
      ],
    );
  }
}
