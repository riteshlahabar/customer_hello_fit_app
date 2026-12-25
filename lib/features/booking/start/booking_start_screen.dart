import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/hf_page_title.dart';
import '../../../core/widgets/hf_primary_button.dart';
import '../../catalog/data/catalog_models.dart';
import '../../catalog/data/package_models.dart';
import '../../questionnaire/data/question_models.dart';
import '../../questionnaire/domain/before_trainer_answers.dart';
import '../../questionnaire/presentation/before_trainer_gate.dart';
import '../../questionnaire/presentation/questionnaire_providers.dart';
import '../flow/widgets/flow_parts.dart';
import 'category_services_provider.dart';
import 'start_providers.dart';
import 'trainer_pick_screen.dart';
import 'widgets/package_list.dart';
import 'widgets/service_section.dart';

/// The booking flow's first screen — service, then package (client,
/// 28-11-2026: *"first show services dropdown then show packages and after
/// that trainer, like in customer web booking"*).
///
/// It is the app's copy of the website's `/packages`: `ServicePicker` over
/// `PackageCards`, and the CTA carries both choices on to the trainer list,
/// exactly as `PackageCards` pushes `/find-a-trainer?service=&package=`.
///
/// The way in for a customer with no trainer in mind (client, 04-12-2026);
/// page 15 books a known trainer through a package instead — a booking with
/// no package mispriced it. → `providers/trainer_booking_start.dart`
class BookingStartScreen extends ConsumerStatefulWidget {
  const BookingStartScreen({super.key, this.category, this.categoryAnswers});

  /// Set from an Explore category card (client, 11-12-2026): the dropdown
  /// lists only this category's services that [categoryAnswers] — asked on
  /// the card — allow, and the answers go with whichever one is picked.
  final ServiceCategory? category;
  final BeforeTrainerAnswers? categoryAnswers;

  static Future<void> push(
    BuildContext context, {
    ServiceCategory? category,
    BeforeTrainerAnswers? categoryAnswers,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BookingStartScreen(
        category: category,
        categoryAnswers: categoryAnswers,
      ),
    ),
  );

  @override
  ConsumerState<BookingStartScreen> createState() => _State();
}

class _State extends ConsumerState<BookingStartScreen> {
  ServiceSummary? _service;
  ServicePackage? _pack;

  /// The trainer list last opened from here.
  ({String serviceId, String questionIds})? _trainersKey;

  @override
  void initState() {
    super.initState();
    // A fresh flow with no service picked yet: answers are per booking, so
    // nothing left over from an abandoned flow may ride on this one.
    if (widget.categoryAnswers == null) {
      Future.microtask(
        () => ref.read(beforeTrainerAnswersProvider.notifier).clear(),
      );
    }
  }

  ({String categoryId, String questionIds}) _categoryKey(ServiceCategory c) => (
    categoryId: c.id,
    questionIds: widget.categoryAnswers?.questionIdsKey ?? '',
  );

  /// The category list is built from the other two reads, and either may be
  /// the one that failed; on its own it would only repeat their old failure.
  void _retry() {
    ref.invalidate(bookableServicesProvider);
    if (widget.category case final category?) {
      ref.invalidate(questionsProvider(QuestionStage.beforeTrainer));
      ref.invalidate(categoryServicesProvider(_categoryKey(category)));
    }
  }

  /// Changing the service drops the package: its price was worked against the
  /// old rate, and it may not even be sold on the new service.
  void _selectService(ServiceSummary service) {
    // Re-bound so "Choose Trainer" finds them and does not ask again.
    if (widget.categoryAnswers case final held?) {
      ref
          .read(beforeTrainerAnswersProvider.notifier)
          .set(held.forServiceId(service.id));
    }
    setState(() {
      _service = service;
      _pack = null;
    });
  }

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
      categoryId: service.categoryId,
      reuse: true,
    );
    if (answers == null || !mounted) return;

    final key = (serviceId: service.id, questionIds: answers.questionIdsKey);
    setState(() => _trainersKey = key);
    TrainerPickScreen.push(
      context,
      service: service,
      pack: pack,
      questionIds: key.questionIds,
    );
  }

  @override
  Widget build(BuildContext context) {
    final category = widget.category;
    final services = category == null
        ? ref.watch(bookableServicesProvider)
        : ref.watch(categoryServicesProvider(_categoryKey(category)));
    final service = _service;

    // Held for this booking: neither a scroll nor a step back reads them again.
    if (service != null) {
      ref.listen(servicePackagesProvider(service.id), (_, _) {});
    }
    if (_trainersKey case final key?) {
      ref.listen(serviceTrainersProvider(key), (_, _) {});
    }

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
          ServiceSection(
            services: services,
            emptyText: category == null
                ? 'No service is published yet, so nothing can be booked.'
                : 'No trainer in this category matches your answers yet.',
            selected: service,
            onSelect: _selectService,
            onRetry: _retry,
          ),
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
