import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/hf_page_title.dart';
import '../../../core/widgets/hf_primary_button.dart';
import '../../catalog/data/catalog_models.dart';
import '../../catalog/data/package_models.dart';
import '../../questionnaire/presentation/before_trainer_gate.dart';
import '../../questionnaire/presentation/questionnaire_providers.dart';
import '../flow/widgets/flow_failed.dart';
import '../flow/widgets/flow_parts.dart';
import 'start_providers.dart';
import 'trainer_pick_screen.dart';
import 'widgets/package_list.dart';
import 'widgets/service_dropdown.dart';

/// The booking flow's first screen — service, then package (client,
/// 28-11-2026: *"first show services dropdown then show packages and after
/// that trainer, like in customer web booking"*).
///
/// It is the app's copy of the website's `/packages`: `ServicePicker` over
/// `PackageCards`, and the CTA carries both choices on to the trainer list,
/// exactly as `PackageCards` pushes `/find-a-trainer?service=&package=`.
///
/// **This flow is unchanged** (client, 04-12-2026) — it is the way in for a
/// customer with no trainer in mind, and page 15 gained a second one beside
/// it: a service there opens its packages and books on that trainer. What is
/// still true is why page 15's old per-service `BOOK` went on 28-11-2026 — it
/// started a flow with no package, so it priced every booking at one session,
/// one person, full rate, cheaper deals the website sells were unreachable,
/// and the two surfaces disagreed on what the same session costs. Page 15
/// books through a package now. → `providers/trainer_booking_start.dart`
class BookingStartScreen extends ConsumerStatefulWidget {
  const BookingStartScreen({super.key, this.initialService});

  /// Set from an Explore service card, whose health questions were already
  /// answered on the way here.
  final ServiceSummary? initialService;

  static Future<void> push(
    BuildContext context, {
    ServiceSummary? initialService,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BookingStartScreen(initialService: initialService),
    ),
  );

  @override
  ConsumerState<BookingStartScreen> createState() => _State();
}

class _State extends ConsumerState<BookingStartScreen> {
  late ServiceSummary? _service = widget.initialService;
  ServicePackage? _pack;

  @override
  void initState() {
    super.initState();
    // A fresh flow with no service picked yet: answers are per booking, so
    // nothing left over from an abandoned flow may ride on this one.
    if (widget.initialService == null) {
      Future.microtask(
        () => ref.read(beforeTrainerAnswersProvider.notifier).clear(),
      );
    }
  }

  /// Changing the service drops the package: its price was worked against the
  /// old rate, and it may not even be sold on the new service.
  void _selectService(ServiceSummary service) => setState(() {
    _service = service;
    _pack = null;
  });

  /// The BEFORE_TRAINER questions sit here, before any trainer is listed
  /// (client, 10-12-2026) — unless already answered for this service.
  Future<void> _continue() async {
    final service = _service;
    final pack = _pack;
    if (service == null || pack == null) return;

    final answers = await askBeforeTrainer(
      context,
      ref,
      serviceId: service.id,
      serviceName: service.name,
      reuse: true,
    );
    if (answers == null || !mounted) return;

    TrainerPickScreen.push(
      context,
      service: service,
      pack: pack,
      questionIds: answers.questionIdsKey,
    );
  }

  @override
  Widget build(BuildContext context) {
    final services = ref.watch(bookableServicesProvider);
    final service = _service;

    return Scaffold(
      backgroundColor: HFColors.ivory,
      appBar: flowAppBar('BOOK A SESSION'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, HFSpacing.lg),
        children: [
          const HFPageTitle(
            eyebrow: 'WHAT WOULD YOU LIKE',
            sub:
                'Pick the service, then the package that sets your price, '
                'session count and group size. The trainer comes next.',
          ),
          switch (services) {
            AsyncData(:final value) when value.isEmpty => const FlowNote(
              icon: Icons.info_outline,
              text: 'No service is published yet, so nothing can be booked.',
            ),
            AsyncData(:final value) => ServiceDropdown(
              services: value,
              selected: service,
              onSelect: _selectService,
            ),
            AsyncError(:final error) => FlowFailed(
              message: error.toString().replaceFirst('Exception: ', ''),
              onRetry: () => ref.invalidate(bookableServicesProvider),
            ),
            _ => const _Loading(),
          },
          if (service != null)
            PackageList(
              serviceId: service.id,
              serviceName: service.name,
              selectedId: _pack?.id,
              onSelect: (pack) => setState(() => _pack = pack),
            ),
          const SizedBox(height: HFSpacing.lg),
          HFPrimaryButton(
            label: 'Choose Trainer',
            onPressed: _service != null && _pack != null ? _continue : null,
          ),
          if (_service != null && _pack == null)
            const Padding(
              padding: EdgeInsets.only(top: 9),
              child: Text(
                'Choose a package first — it sets the price.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: HFFonts.body,
                  fontSize: 9,
                  color: HFColors.faintMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(top: 40),
    child: Center(child: CircularProgressIndicator(color: HFColors.primary)),
  );
}
