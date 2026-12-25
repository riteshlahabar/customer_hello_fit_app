import 'package:customer_app/core/network/api_result.dart';
import 'package:customer_app/features/catalog/data/catalog_models.dart';
import 'package:customer_app/features/catalog/data/catalog_repository.dart';
import 'package:customer_app/features/catalog/data/package_models.dart';

/// The catalogue as `BE` answers it, with a switch for no network. Counts the
/// `GET /services` and `GET /packages` calls, so a test can tell a fresh read
/// from a held one.
class FakeCatalog implements CatalogRepository {
  static const down = 'Could not reach HelloFit.';

  bool offline = false;
  List<String> categoryNames = ['Yoga'];
  List<String> serviceNames = ['Hatha Yoga'];
  int serviceReads = 0;
  bool packagesDown = false;
  String packageName = 'Starter';
  int packageReads = 0;

  ApiResult<T> _answer<T>(T data) => offline
      ? const ApiFailure(code: 'NETWORK', message: down)
      : ApiSuccess(data);

  @override
  Future<ApiResult<List<ServiceCategory>>> categories() async => _answer([
    for (final name in categoryNames)
      ServiceCategory.fromJson({
        'id': name,
        'name': name,
        '_count': {'services': 1},
      }),
  ]);

  @override
  Future<ApiResult<List<ServiceSummary>>> services({
    String? categoryId,
    String? search,
  }) async {
    serviceReads++;
    return _answer([
      for (final name in serviceNames)
        ServiceSummary.fromJson({
          'id': name,
          'name': name,
          'durationMin': 60,
          'basePrice': 500,
          'category': {'id': 'Yoga', 'name': 'Yoga'},
        }),
    ]);
  }

  @override
  Future<ApiResult<List<ServicePackage>>> packages({String? serviceId}) async {
    packageReads++;
    if (packagesDown) return const ApiFailure(code: 'NETWORK', message: down);
    return _answer([
      ServicePackage.fromJson({
        'id': 'pack-1',
        'name': packageName,
        'sessionCount': 1,
        'price': 500,
      }),
    ]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
