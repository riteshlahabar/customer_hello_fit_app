import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/hf_page_title.dart';
import '../../../core/widgets/hf_primary_button.dart';
import '../../profile/data/profile_models.dart';
import '../../profile/profile_providers.dart';
import 'booking_date_screen.dart';
import 'booking_draft.dart';
import 'widgets/flow_failed.dart';
import 'widgets/flow_parts.dart';
import 'widgets/location_parts.dart';

/// Page 17, Choose Your Location — the **first** step of the booking flow.
///
/// **Location comes before the day and the time** (the same order the client
/// gave the website on 23-11-2026, and what these designs already draw):
/// `GET /slots` is computed against the session address, so the grid on page
/// 19 is empty until this is answered.
///
/// Three design elements are left out rather than invented:
///
/// - **"Use my current location"** — the app asks for no location permission
///   and the PDF asks for none; `POST /bookings` takes an `addressId`, not a
///   coordinate, and there is no reverse-geocode route to turn one into an
///   address.
/// - **The map** — no map SDK is bundled and no key is configured, and a
///   static picture of a map that cannot be panned would be a lie about what
///   the screen does.
/// - **`.distance`** — no distance field exists (as page 10).
///
/// The rows are the saved address book instead, filtered **locally** like page
/// 43's search: `GET /addresses` takes no `q`, and the list is small.
class BookingLocationScreen extends ConsumerStatefulWidget {
  const BookingLocationScreen({super.key});

  static Future<void> push(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const BookingLocationScreen()),
  );

  @override
  ConsumerState<BookingLocationScreen> createState() => _State();
}

class _State extends ConsumerState<BookingLocationScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// The customer's **default** address is pre-selected, which is what a
  /// returning customer books to almost every time.
  void _preselect(List<Address> addresses) {
    final draft = ref.read(bookingDraftProvider);
    if (draft == null || draft.address != null || addresses.isEmpty) return;

    final preferred = addresses.firstWhere(
      (a) => a.isDefault,
      orElse: () => addresses.first,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(bookingDraftProvider.notifier).setAddress(preferred);
    });
  }

  List<Address> _visible(List<Address> addresses) {
    if (_query.isEmpty) return addresses;
    final q = _query.toLowerCase();

    return addresses
        .where(
          (a) => [
            a.label,
            a.line1,
            a.line2 ?? '',
            a.areaName ?? '',
            a.cityName ?? '',
            a.pincode,
          ].join(' ').toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(bookingDraftProvider);
    final addresses = ref.watch(customerAddressesProvider);

    if (addresses case AsyncData(:final value)) _preselect(value);

    return Scaffold(
      backgroundColor: HFColors.ivory,
      appBar: flowAppBar('CHOOSE LOCATION'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, HFSpacing.lg),
        children: [
          const HFPageTitle(
            eyebrow: 'MAKE IT CLOSER',
            sub:
                'Your session is held at this address, and it decides which '
                'start times the trainer can offer.',
          ),
          AddressSearchBox(
            controller: _search,
            onChanged: (value) => setState(() => _query = value.trim()),
          ),
          // `hasError` first, as page 19: it is true from the first failure,
          // while Riverpod still tries again behind the message.
          switch (addresses) {
            _ when addresses.hasError => FlowFailed(
              message: addresses.error.toString().replaceFirst(
                'Exception: ',
                '',
              ),
              onRetry: () => ref.invalidate(customerAddressesProvider),
            ),
            AsyncData(:final value) when value.isEmpty =>
              const NoAddressPanel(),
            AsyncData(:final value) => AddressOptionList(
              addresses: _visible(value),
              selectedId: draft?.address?.id,
            ),
            _ => const Padding(
              padding: EdgeInsets.only(top: 40),
              child: Center(
                child: CircularProgressIndicator(color: HFColors.primary),
              ),
            ),
          },
          const FlowNote(
            icon: Icons.info_outline,
            text:
                'Your location helps us show the trainers and start times '
                'that can reach you. You can change it any time before paying.',
          ),
          const SizedBox(height: HFSpacing.lg),
          HFPrimaryButton(
            label: 'Confirm Location',
            onPressed: draft?.hasLocation ?? false
                ? () => BookingDateScreen.push(context)
                : null,
          ),
        ],
      ),
    );
  }
}
