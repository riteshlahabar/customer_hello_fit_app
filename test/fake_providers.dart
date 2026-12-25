import 'package:customer_app/core/network/api_result.dart';
import 'package:customer_app/features/providers/data/provider_models.dart';
import 'package:customer_app/features/providers/data/provider_repository.dart';

import 'fake_catalog.dart';

/// `GET /providers` as `BE` answers it, with a switch for no network and a
/// count of the reads.
class FakeProviders implements ProviderRepository {
  bool offline = false;
  List<String> trainerNames = ['Asha Rao'];
  int reads = 0;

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
