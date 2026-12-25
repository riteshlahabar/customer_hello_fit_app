import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/hf_date.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/hf_page_title.dart';
import '../../data/booking_models.dart';
import '../booking_draft.dart';
import '../slot_labels.dart';
import 'coupon_row.dart';
import 'price_details.dart';
import 'summary_parts.dart';
import 'summary_people.dart';

/// Page 20's scrolling half: the four cards the design draws.
///
/// **"Change" pops rather than pushing.** The trainer, the day and the address
/// each belong to a screen already on the stack behind this one, so the
/// control goes back to it — pushing a second copy of page 17 would leave two
/// pickers disagreeing about the same answer.
class SummaryBody extends ConsumerWidget {
  const SummaryBody({super.key, required this.draft, required this.quote});

  final BookingDraft draft;
  final BookingQuote quote;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slot = draft.slot;
    final address = draft.address;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, HFSpacing.lg),
      children: [
        const HFPageTitle(
          eyebrow: 'ALMOST THERE',
          sub:
              'Check the session before you send the request. Payment comes '
              'next, then your trainer accepts or declines it.',
        ),
        if (draft.instructorName case final name?)
          SummaryCard(
            title: 'Your Trainer',
            actionLabel: 'CHANGE',
            onAction: () => Navigator.of(context).pop(),
            child: SummaryTrainerRow(
              name: name,
              sub: '${draft.categoryName} · ${draft.serviceName}',
              photoUrl: draft.instructorPhotoUrl,
            ),
          ),
        SummaryCard(
          title: 'Session Details',
          actionLabel: 'EDIT',
          onAction: () => Navigator.of(context).pop(),
          child: Column(
            children: [
              SummaryFactRow(
                icon: Icons.event_outlined,
                label: 'Date',
                value: draft.date == null ? '--' : HfDate.format(draft.date!),
              ),
              SummaryFactRow(
                icon: Icons.schedule_outlined,
                label: 'Time & duration',
                value: slot == null
                    ? '--'
                    : '${clock12(slot.fromMinute)} · '
                          '${draft.durationMin} minutes',
              ),
              SummaryFactRow(
                icon: Icons.fitness_center,
                label: 'Training type',
                value: '${draft.serviceName} · ${draft.categoryName}',
              ),
              // The package is what the price is worked from (28-11-2026),
              // so page 20 states it where the customer can still change it.
              SummaryFactRow(
                icon: Icons.card_giftcard_outlined,
                label: 'Package',
                value:
                    '${draft.packageName} · ${draft.sessionCount} '
                    '${draft.sessionCount == 1 ? 'session' : 'sessions'}'
                    '${draft.persons > 1 ? ' · ${draft.persons} people' : ''}',
              ),
              SummaryFactRow(
                icon: Icons.place_outlined,
                label: 'Session location',
                value: [
                  address?.areaName,
                  address?.cityName,
                ].whereType<String>().where((p) => p.isNotEmpty).join(', '),
                last: true,
              ),
            ],
          ),
        ),
        if (address != null)
          SummaryCard(
            title: 'Address',
            actionLabel: 'CHANGE',
            onAction: () => Navigator.of(context)
              ..pop()
              ..pop(),
            child: SummaryAddress(address: address),
          ),
        CouponRow(amount: quote.payable),
        const SizedBox(height: 13),
        SummaryCard(
          title: 'Price Details',
          child: PriceDetails(quote: quote),
        ),
        const Row(
          children: [
            Icon(Icons.lock_outline, size: 13, color: HFColors.softMuted),
            SizedBox(width: 7),
            Expanded(
              child: Text(
                'No money is taken yet. Payment comes next, then your trainer '
                'confirms the slot.',
                style: TextStyle(
                  fontFamily: HFFonts.body,
                  fontSize: 9,
                  height: 1.5,
                  color: HFColors.bodyMuted,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
