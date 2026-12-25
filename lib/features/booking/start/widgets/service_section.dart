import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/tokens.dart';
import '../../../catalog/data/catalog_models.dart';
import '../../flow/widgets/flow_failed.dart';
import '../../flow/widgets/flow_parts.dart';
import 'service_radio_list.dart';

/// The start screen's service list in its four states: loading, failed with
/// a retry, nothing to offer ([emptyText]), and the services themselves.
class ServiceSection extends StatelessWidget {
  const ServiceSection({
    super.key,
    required this.services,
    required this.emptyText,
    required this.selected,
    required this.onSelect,
    required this.onRetry,
  });

  final AsyncValue<List<ServiceSummary>> services;
  final String emptyText;
  final ServiceSummary? selected;
  final ValueChanged<ServiceSummary> onSelect;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => switch (services) {
    AsyncData(:final value) when value.isEmpty => FlowNote(
      icon: Icons.info_outline,
      text: emptyText,
    ),
    AsyncData(:final value) => ServiceRadioList(
      services: value,
      selected: selected,
      onSelect: onSelect,
    ),
    AsyncError(:final error) => FlowFailed(
      message: error.toString().replaceFirst('Exception: ', ''),
      onRetry: onRetry,
    ),
    _ => const Padding(
      padding: EdgeInsets.only(top: 40),
      child: Center(child: CircularProgressIndicator(color: HFColors.primary)),
    ),
  };
}
