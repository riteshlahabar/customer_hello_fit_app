import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/dates/hf_date.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/hf_page_title.dart';
import '../../../core/widgets/hf_primary_button.dart';
import 'booking_draft.dart';
import 'booking_flow_providers.dart';
import 'booking_summary_screen.dart';
import 'slot_labels.dart';
import 'widgets/flow_failed.dart';
import 'widgets/flow_parts.dart';
import 'widgets/slot_calendar.dart';
import 'widgets/slot_grid.dart';

/// Page 19, Select Date & Time — the second step, after the address.
///
/// **One time control.** The design shows a start time and derives
/// "Session ends at …" from it; the end is the slot's own `toMinute`, never
/// recomputed from the duration, so the strip cannot disagree with the window
/// the server offered.
///
/// The grid is `GET /slots` for the chosen day — see [bookingSlotsProvider].
/// Changing the day re-queries, and changing the address on page 17 drops any
/// slot already picked.
class BookingDateScreen extends ConsumerStatefulWidget {
  const BookingDateScreen({super.key});

  static Future<void> push(BuildContext context) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const BookingDateScreen()));

  @override
  ConsumerState<BookingDateScreen> createState() => _State();
}

class _State extends ConsumerState<BookingDateScreen> {
  late DateTime _month = ref.read(bookingDraftProvider)?.date ?? DateTime.now();

  /// The design opens with a day already chosen: the first one that can be
  /// booked, unless the customer's own choice is still open.
  void _settle(Set<DateTime> open) {
    final date = ref.read(bookingDraftProvider)?.date;
    if (open.isEmpty || open.contains(date)) return;

    final first = open.reduce((a, b) => a.isBefore(b) ? a : b);
    ref.read(bookingDraftProvider.notifier).setDate(first);
    setState(() => _month = first);
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(bookingDraftProvider);
    final slots = ref.watch(bookingSlotsProvider);
    final openDates = ref.watch(bookingOpenDatesProvider);
    final open = openDates.value ?? const <DateTime>{};
    final dateOpen = open.contains(draft?.date);

    ref.listen(bookingOpenDatesProvider, (_, next) {
      if (next case AsyncData(:final value)) _settle(value);
    });

    if (draft == null) return const SizedBox.shrink();

    final place = [
      draft.address?.areaName,
      draft.address?.cityName,
    ].whereType<String>().where((p) => p.isNotEmpty).join(', ');

    return Scaffold(
      backgroundColor: HFColors.ivory,
      appBar: flowAppBar('SELECT DATE & TIME'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, HFSpacing.lg),
        children: [
          const HFPageTitle(
            eyebrow: 'PLAN YOUR SESSION',
            sub:
                'Pick a start time your trainer is free for. The times below '
                'are the ones that fit your address.',
          ),
          FlowFactStrip(
            icon: Icons.fitness_center,
            title: draft.serviceName,
            sub: [
              draft.instructorName == null
                  ? 'Any available trainer'
                  : 'With ${draft.instructorName}',
              if (place.isNotEmpty) place,
            ].join(' · '),
          ),
          const SizedBox(height: 18),
          SlotCalendar(
            month: _month,
            openDays: open,
            selected: draft.date,
            onMonth: (delta) => setState(
              () => _month = DateTime(_month.year, _month.month + delta, 1),
            ),
            onPick: (date) =>
                ref.read(bookingDraftProvider.notifier).setDate(date),
          ),
          FlowSectionHead(
            'Available Time Slots',
            trailing: dateOpen ? HfDate.format(draft.date!) : null,
          ),
          switch (slots) {
            _ when openDates.hasError => FlowFailed(
              message: openDates.error.toString(),
              onRetry: () => ref.invalidate(bookingOpenDatesProvider),
            ),
            _ when openDates.hasValue && open.isEmpty => const _NoSlots(
              'This trainer hasn\'t opened enough slots for this package yet. '
              'Please pick another trainer or check back soon.',
            ),
            AsyncData(:final value) when dateOpen && value.isEmpty =>
              const _NoSlots(
                'No start time is free on this day for your address.\n'
                'Try another day.',
              ),
            AsyncData(:final value) when dateOpen => SlotGrid(
              slots: value,
              selected: draft.slot,
              showPool: draft.instructorId == null,
              onPick: (slot) =>
                  ref.read(bookingDraftProvider.notifier).setSlot(slot),
            ),
            AsyncError(:final error) => FlowFailed(
              message: error.toString().replaceFirst('Exception: ', ''),
              onRetry: () => ref.invalidate(bookingSlotsProvider),
            ),
            _ => const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: CircularProgressIndicator(color: HFColors.primary),
              ),
            ),
          },
          if (draft.date case final date? when dateOpen && draft.slot != null)
            Padding(
              padding: const EdgeInsets.only(top: 17),
              child: FlowFactStrip(
                icon: Icons.event_available_outlined,
                title: HfDate.format(date),
                sub:
                    '${clock12(draft.slot!.fromMinute)} – '
                    '${clock12(draft.slot!.toMinute)} · '
                    '${draft.durationMin} minutes',
              ),
            ),
          const SizedBox(height: HFSpacing.lg),
          HFPrimaryButton(
            label: 'Confirm Date & Time',
            onPressed: dateOpen && draft.hasSlot
                ? () => BookingSummaryScreen.push(context)
                : null,
          ),
        ],
      ),
    );
  }
}

class _NoSlots extends StatelessWidget {
  const _NoSlots(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 6),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: HFFonts.body,
          fontSize: 11,
          height: 1.7,
          color: HFColors.muted,
        ),
      ),
    );
  }
}
