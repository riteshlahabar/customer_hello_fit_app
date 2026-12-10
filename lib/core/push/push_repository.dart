import '../network/api_client.dart';
import '../network/api_result.dart';
import 'device_identity.dart';

/// The one call the push layer makes: `PUT /app/devices/token`.
///
/// Separate from `AuthRepository` because it is hit outside a login too —
/// every cold start and every FCM token rotation — and because it needs a
/// bearer, which the OTP routes deliberately do not.
class PushRepository {
  PushRepository({required ApiClient api, DeviceIdentity? identity})
      : _api = api,
        _identity = identity ?? DeviceIdentity();

  final ApiClient _api;
  final DeviceIdentity _identity;

  DeviceIdentity get identity => _identity;

  /// Idempotent by design — the backend upserts on `(userId, deviceId)`, so
  /// replaying the same token costs one request and changes nothing.
  Future<ApiResult<void>> registerToken(String fcmToken) async {
    return _api.put<void>(
      '/app/devices/token',
      body: {
        'platform': _identity.platform,
        'deviceId': await _identity.deviceId(),
        'fcmToken': fcmToken,
      },
      parse: (_) {},
    );
  }
}
