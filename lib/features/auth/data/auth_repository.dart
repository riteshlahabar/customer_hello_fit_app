import '../../../core/auth/firebase_phone_auth.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import '../../../core/storage/token_store.dart';
import 'auth_models.dart';
import 'server_otp.dart';

/// All auth calls in one place. Returns ApiResult so the controller decides
/// what the user sees — the repository never throws for an expected failure
/// such as a wrong OTP.
///
/// **The OTP moved to Firebase on 03-12-2026** (client). The method names and
/// return types are unchanged on purpose: the screens, the controller and
/// every error branch keep working, and what changed is only who checks the
/// code. `sendOtp` now asks Firebase for an SMS; `verifyOtp` checks the code
/// with Firebase and trades the resulting ID token for this backend's session
/// at `POST /auth/firebase/verify`.
class AuthRepository {
  AuthRepository({
    required ApiClient api,
    required TokenStore tokenStore,
    required FirebasePhoneAuth phoneAuth,
  }) : _api = api,
       _tokenStore = tokenStore,
       _phoneAuth = phoneAuth,
       _serverOtp = ServerOtp(api);

  final ApiClient _api;
  final TokenStore _tokenStore;
  final FirebasePhoneAuth _phoneAuth;
  final ServerOtp _serverOtp;

  /// Asks Firebase to send the SMS.
  ///
  /// `expiresAt` is Firebase's own 60s auto-retrieval window rather than a
  /// value from a server, and `devCode` is gone with the backend OTP — a test
  /// number configured in the Firebase console takes its place.
  Future<ApiResult<OtpSendResult>> sendOtp(
    String mobile, {
    bool resend = false,
  }) async {
    // A test number (API `OTP_TEST_NUMBERS`, client 11-12-2026) skips
    // Firebase: the API's own OTP, fixed code 123456.
    if (!resend) {
      final checked = await _serverOtp.check({'mobile': mobile});
      if (checked case ApiFailure<void>(:final code, :final message)) {
        return ApiFailure<OtpSendResult>(code: code, message: message);
      }
    }

    if (_serverOtp.isServer(mobile)) {
      final sent = await _serverOtp.send({'mobile': mobile});
      if (sent case ApiFailure<void>(:final code, :final message)) {
        return ApiFailure<OtpSendResult>(code: code, message: message);
      }
      return ApiSuccess(
        OtpSendResult(
          sent: true,
          expiresAt: DateTime.now().add(const Duration(seconds: 60)),
        ),
      );
    }

    try {
      await _phoneAuth.start(mobile, resend: resend);

      return ApiSuccess(
        OtpSendResult(
          sent: true,
          expiresAt: DateTime.now().add(const Duration(seconds: 60)),
        ),
      );
    } on PhoneAuthFailure catch (failure) {
      return ApiFailure<OtpSendResult>(
        code: failure.code,
        message: failure.message,
      );
    }
  }

  /// Checks the code with Firebase, then exchanges the ID token for a session
  /// and persists the pair.
  Future<ApiResult<AuthSession>> verifyOtp({
    required String mobile,
    required String code,
    DeviceInfo? device,
  }) async {
    if (_serverOtp.isServer(mobile)) {
      final result = await _api.post<AuthSession>(
        '/auth/otp/verify',
        skipAuth: true,
        body: {
          'mobile': mobile,
          'code': code,
          if (device != null) 'device': device.toJson(),
        },
        parse: (data) => AuthSession.fromJson(data as Map<String, dynamic>),
      );
      return _store(result);
    }

    final String idToken;

    try {
      idToken = await _phoneAuth.verify(code);
    } on PhoneAuthFailure catch (failure) {
      return ApiFailure<AuthSession>(
        code: failure.code,
        message: failure.message,
      );
    }

    // `mobile` is deliberately not sent: the backend reads the number out of
    // the signed token and refuses a body that tries to name one.
    final result = await _api.post<AuthSession>(
      '/auth/firebase/verify',
      skipAuth: true,
      body: {'idToken': idToken, if (device != null) 'device': device.toJson()},
      parse: (data) => AuthSession.fromJson(data as Map<String, dynamic>),
    );

    return _store(result);
  }

  Future<ApiResult<AuthSession>> _store(ApiResult<AuthSession> result) async {
    if (result case ApiSuccess<AuthSession>(:final data)) {
      await _tokenStore.saveTokens(
        accessToken: data.accessToken,
        refreshToken: data.refreshToken,
      );
    }
    return result;
  }

  /// Revokes the refresh token server-side, then clears local storage even if
  /// the call fails — the user asked to sign out and must end up signed out.
  ///
  /// The Firebase session is cleared too. It is not this app's session, but
  /// leaving it open would let a stale credential verify a later login.
  Future<void> logout() async {
    final refreshToken = await _tokenStore.readRefreshToken();

    if (refreshToken != null) {
      await _api.post<dynamic>(
        '/auth/logout',
        body: {'refreshToken': refreshToken},
      );
    }

    await _tokenStore.clear();
    await _phoneAuth.reset();
    _serverOtp.reset();
  }

  Future<bool> hasStoredSession() async =>
      await _tokenStore.readRefreshToken() != null;
}

class OtpSendResult {
  const OtpSendResult({required this.sent, this.expiresAt, this.devCode});

  factory OtpSendResult.fromJson(Map<String, dynamic> json) => OtpSendResult(
    sent: (json['sent'] as bool?) ?? false,
    expiresAt: json['expiresAt'] == null
        ? null
        : DateTime.tryParse(json['expiresAt'] as String),
    devCode: json['devCode'] as String?,
  );

  final bool sent;
  final DateTime? expiresAt;

  /// Was the backend's development-only code. Firebase never returns one —
  /// a test number in the Firebase console does that job now. Kept so the
  /// OTP screen's `devCode` branch still compiles; always null.
  final String? devCode;
}
