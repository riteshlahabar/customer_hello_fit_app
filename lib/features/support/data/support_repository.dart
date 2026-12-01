import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import '../../../core/network/json.dart';

/// §3.11's "support contact information", as the API configures it.
///
/// Every field is nullable because every one is a setting an operator may
/// leave blank — and a blank one arrives as null rather than as `''`, so the
/// screen hides the row instead of drawing an empty one.
class SupportContact {
  const SupportContact({
    this.phone,
    this.whatsapp,
    this.email,
    this.hours,
    this.address,
  });

  factory SupportContact.fromJson(Map<String, dynamic> json) => SupportContact(
    phone: _text(json['phone']),
    whatsapp: _text(json['whatsapp']),
    email: _text(json['email']),
    hours: _text(json['hours']),
    address: _text(json['address']),
  );

  static String? _text(Object? value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }

  final String? phone;

  /// Digits only, as `wa.me/` wants them.
  final String? whatsapp;
  final String? email;
  final String? hours;
  final String? address;

  /// False when every channel is blank, which is a misconfiguration rather
  /// than a state the screen should pretend is normal.
  bool get hasAnyChannel => phone != null || whatsapp != null || email != null;
}

/// §3.11. **Contact only** (client, 27-11-2026): there is no inquiry or
/// ticket route to call, so this repository reads and never writes.
class SupportRepository {
  SupportRepository({required ApiClient api}) : _api = api;

  final ApiClient _api;

  /// Public on the API, so it answers before sign-in — which is when someone
  /// who cannot get in needs it.
  Future<ApiResult<SupportContact>> contact() => _api.get(
    '/support/contact',
    skipAuth: true,
    parse: (data) => SupportContact.fromJson(asMap(data)),
  );
}
