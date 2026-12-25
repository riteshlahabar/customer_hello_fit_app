import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_result.dart';
import '../../../core/network/no_auto_retry.dart';
import '../../../core/providers.dart';
import '../../catalog/data/catalog_models.dart';
import '../../catalog/data/package_models.dart';

/// The booking flow's first two questions, in the website's order:
/// `GET /services`, then `GET /packages?serviceId=` for the one picked.
///
/// Every live service, for the list. A failure throws, so the screen can tell
/// it from a catalogue with nothing published.
///
/// Held only while the start screen is on the stack: going on to the trainer
/// and back keeps it, and the next opening reads what the admin has now.
final bookableServicesProvider =
    FutureProvider.autoDispose<List<ServiceSummary>>((ref) async {
      final result = await ref.watch(catalogRepositoryProvider).services();

      return switch (result) {
        ApiSuccess(:final data) => data,
        ApiFailure(:final message) => throw Exception(message),
      };
    }, retry: noAutoRetry);

/// The packages sold on one service, **priced** — passing `serviceId` is what
/// fills `price` and `perSessionPrice`, because a package holds a percent and
/// the money is the service's rate.
///
/// A failure throws here too: a package is required, so
/// an empty-looking list would read as "this service cannot be booked" when
/// the truth is the request did not land.
///
/// **Page 15 reads it too** (04-12-2026) — `TrainerServicePackages` opens the
/// packages under a trainer's service through this same family, so the two
/// entry points share one definition of a priced package.
///
/// Read afresh for each booking, so a price the admin changed is seen. The
/// start screen holds it for as long as that screen is on the stack.
final servicePackagesProvider = FutureProvider.autoDispose
    .family<List<ServicePackage>, String>((ref, serviceId) async {
      final result = await ref
          .watch(catalogRepositoryProvider)
          .packages(serviceId: serviceId);

      return switch (result) {
        ApiSuccess(:final data) => data,
        ApiFailure(:final message) => throw Exception(message),
      };
    }, retry: noAutoRetry);
