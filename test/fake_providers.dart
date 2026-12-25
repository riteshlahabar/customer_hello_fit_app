import 'package:customer_app/core/network/api_result.dart';
import 'package:customer_app/features/providers/data/provider_models.dart';
import 'package:customer_app/features/providers/data/provider_repository.dart';

import 'fake_catalog.dart';

/// `GET /providers` and `GET /providers/:id` as `BE` answers them, with a
/// switch for no network and a count of the reads of each.
class FakeProviders implements ProviderRepository {
  bool offline = false;
  List<String> trainerNames = ['Asha Rao'];
  int reads = 0;
  int rate = 500;
  int profileReads = 0;

  @override
  Future<ApiResult<ProviderDetail>> provider(String id) async {
    profileReads++;
    if (offline) {
      return const ApiFailure(code: 'NETWORK', message: FakeCatalog.down);
    }
    return ApiSuccess(
      ProviderDetail.fromJson({
        'id': id,
        'name': 'Asha Rao',
        'services': [
          {'id': 's', 'name': 'Hatha Yoga', 'price': rate},
        ],
      }),
    );
  }

  @override
  dynamic noSuchMethod(Invocation call) {
    if (call.memberName != #search) return super.noSuchMethod(call);
    reads++;
    return Future<ApiResult<List<ProviderSummary>>>.value(
      offline
          ? const ApiFailure(code: 'NETWORK', message: FakeCatalog.down)
          : ApiSuccess([
              for (final name in trainerNames)
                ProviderSummary.fromJson({'id': name, 'name': name}),
            ]),
    );
  }
}
