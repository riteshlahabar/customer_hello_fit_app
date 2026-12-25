import 'package:customer_app/core/network/api_result.dart';
import 'package:customer_app/core/providers.dart';
import 'package:customer_app/core/theme/app_theme.dart';
import 'package:customer_app/features/booking/flow/booking_date_screen.dart';
import 'package:customer_app/features/booking/flow/booking_draft.dart';
import 'package:customer_app/features/booking/flow/booking_location_screen.dart';
import 'package:customer_app/features/booking/flow/booking_summary_screen.dart';
import 'package:customer_app/features/booking/flow/widgets/flow_failed.dart';
import 'package:customer_app/features/booking/flow/widgets/location_parts.dart';
import 'package:customer_app/features/booking/flow/widgets/slot_grid.dart';
import 'package:customer_app/features/booking/flow/widgets/summary_body.dart';
import 'package:customer_app/features/booking/start/trainer_pick_screen.dart';
import 'package:customer_app/features/booking/start/widgets/package_list.dart';
import 'package:customer_app/features/booking/start/widgets/package_option.dart';
import 'package:customer_app/features/booking/start/widgets/trainer_choice_tile.dart';
import 'package:customer_app/features/catalog/data/catalog_models.dart';
import 'package:customer_app/features/catalog/data/package_models.dart';
import 'package:customer_app/features/profile/data/profile_models.dart';
import 'package:customer_app/features/profile/data/profile_repository.dart';
import 'package:customer_app/features/providers/data/provider_models.dart';
import 'package:customer_app/features/providers/widgets/trainer_service_packages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_booking.dart';
import 'fake_catalog.dart';
import 'fake_providers.dart';

/// Riverpod re-runs a failed read by itself, ten times over some 38 seconds.
/// The customer must see the message and its "Try again" at once, not a
/// spinner until the last of them.
void main() {
  late FakeCatalog catalog;
  late FakeProviders providers;
  late FakeBooking booking;
  late _Addresses addresses;

  setUp(() {
    catalog = FakeCatalog();
    providers = FakeProviders();
    booking = FakeBooking();
    addresses = _Addresses();
  });

  final service = ServiceSummary.fromJson(const {'id': 's', 'name': 'Yoga'});
  final pack = ServicePackage.fromJson(const {'id': 'p', 'name': 'Starter'});
  final trainer = ProviderDetail.fromJson(const {
    'id': 't',
    'name': 'Asha Rao',
    'services': [
      {'id': 's', 'name': 'Yoga', 'price': 500},
    ],
  });

  final reads = <String, ({Widget screen, void Function(bool) down, Type ok})>{
    'the packages of a service': (
      screen: Scaffold(
        body: PackageList(
          serviceId: 's',
          serviceName: 'Yoga',
          selectedId: null,
          onSelect: (_) {},
        ),
      ),
      down: (down) => catalog.packagesDown = down,
      ok: PackageOption,
    ),
    'the packages on a trainer profile': (
      screen: Scaffold(
        body: TrainerServicePackages(
          trainer: trainer,
          service: trainer.services.first,
        ),
      ),
      down: (down) => catalog.packagesDown = down,
      ok: PackageOption,
    ),
    'the trainers': (
      screen: TrainerPickScreen(service: service, pack: pack),
      down: (down) => providers.offline = down,
      ok: TrainerChoiceTile,
    ),
    'the address list': (
      screen: const BookingLocationScreen(),
      down: (down) => addresses.down = down,
      ok: AddressOptionList,
    ),
    'the open days': (
      screen: const BookingDateScreen(),
      down: (down) => booking.datesDown = down,
      ok: SlotGrid,
    ),
    'the start times': (
      screen: const BookingDateScreen(),
      down: (down) => booking.slotsDown = down,
      ok: SlotGrid,
    ),
    'the price': (
      screen: const BookingSummaryScreen(),
      down: (down) => booking.quoteDown = down,
      ok: SummaryBody,
    ),
  };

  for (final MapEntry(key: name, value: read) in reads.entries) {
    testWidgets('$name: a failure shows at once, and the retry recovers', (
      tester,
    ) async {
      // Tall enough for the start times under the calendar to be built.
      tester.view.physicalSize = const Size(1200, 4800);
      addTearDown(tester.view.reset);
      read.down(true);

      final container = ProviderContainer(
        overrides: [
          catalogRepositoryProvider.overrideWithValue(catalog),
          providerRepositoryProvider.overrideWithValue(providers),
          bookingRepositoryProvider.overrideWithValue(booking),
          profileRepositoryProvider.overrideWithValue(addresses),
        ],
      );
      addTearDown(container.dispose);
      container.read(bookingDraftProvider.notifier).start(fakeDraft());
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(theme: AppTheme.light(), home: read.screen),
        ),
      );
      // Well inside the 200 ms before Riverpod's own first retry.
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pump(const Duration(milliseconds: 20));

      expect(find.byType(FlowFailed), findsOneWidget);
      expect(find.text(FakeCatalog.down), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      read.down(false);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.byType(FlowFailed), findsNothing);
      expect(find.byType(read.ok), findsOneWidget);
    });
  }
}

/// `GET /addresses` with one saved address, and a switch for no network.
class _Addresses implements ProfileRepository {
  bool down = false;

  @override
  Future<ApiResult<List<Address>>> addresses() async => down
      ? const ApiFailure(code: 'NETWORK', message: FakeCatalog.down)
      : ApiSuccess([fakeDraft().address!]);

  @override
  dynamic noSuchMethod(Invocation call) => super.noSuchMethod(call);
}
