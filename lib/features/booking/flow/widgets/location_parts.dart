import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/tokens.dart';
import '../../../profile/addresses_screen.dart';
import '../../../profile/data/profile_models.dart';
import '../booking_draft.dart';
import 'address_option_row.dart';
import 'flow_parts.dart';

/// Page 17's three blocks, split out of the screen under the 200-line rule.
///
/// The list, the empty panel and the local search box. They are page 17's
/// alone: page 20's address card is a summary row, not a picker.
class AddressOptionList extends ConsumerWidget {
  const AddressOptionList({
    super.key,
    required this.addresses,
    required this.selectedId,
  });

  final List<Address> addresses;
  final String? selectedId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (addresses.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 26),
        child: Text(
          'No saved address matches that.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: HFFonts.body,
            fontSize: 11,
            color: HFColors.muted,
          ),
        ),
      );
    }

    return Column(
      children: [
        const FlowSectionHead('Your addresses'),
        for (final address in addresses)
          AddressOptionRow(
            address: address,
            selected: address.id == selectedId,
            onTap: () =>
                ref.read(bookingDraftProvider.notifier).setAddress(address),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => AddressesScreen.push(context),
            icon: const Icon(Icons.add, size: 15, color: HFColors.primary),
            label: const Text(
              'ADD A NEW ADDRESS',
              style: TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
                color: HFColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class NoAddressPanel extends StatelessWidget {
  const NoAddressPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 30),
      child: Column(
        children: [
          const Text(
            'You have no saved address yet.\nAdd one and the trainer knows '
            'where to come.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 11,
              height: 1.7,
              color: HFColors.muted,
            ),
          ),
          const SizedBox(height: HFSpacing.sm),
          TextButton(
            onPressed: () => AddressesScreen.push(context),
            child: const Text(
              'MY ADDRESSES',
              style: TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
                color: HFColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AddressSearchBox extends StatelessWidget {
  const AddressSearchBox({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: HFColors.tileFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: HFColors.searchBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 33,
            height: 33,
            decoration: BoxDecoration(
              color: HFColors.searchFill,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.place_outlined,
              size: 16,
              color: HFColors.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: const TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 11,
                color: HFColors.ink,
              ),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'Search your saved addresses',
                hintStyle: TextStyle(
                  fontFamily: HFFonts.body,
                  fontSize: 11,
                  color: HFColors.softMuted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
