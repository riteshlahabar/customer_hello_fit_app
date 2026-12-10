import 'dart:io';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The handset's own identity, as the backend's `devices` table wants it.
///
/// `deviceId` is ours, not the platform's: Android's `ANDROID_ID` and iOS's
/// `identifierForVendor` both need an extra plugin, and neither is stable
/// across the cases that matter here. A random id written once to the keystore
/// is stable for the life of the install, which is exactly the lifetime of an
/// FCM token — the two are replaced together on a reinstall, so the backend
/// never ends up with a live row pointing at a dead token.
class DeviceIdentity {
  DeviceIdentity({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _deviceIdKey = 'hf_device_id';

  /// ANDROID or IOS — must match the backend's `DevicePlatform` enum.
  String get platform => Platform.isIOS ? 'IOS' : 'ANDROID';

  /// Reads the stored id, minting one on first call.
  Future<String> deviceId() async {
    final stored = await _storage.read(key: _deviceIdKey);
    if (stored != null && stored.isNotEmpty) return stored;

    final fresh = _randomId();
    await _storage.write(key: _deviceIdKey, value: fresh);
    return fresh;
  }

  /// 32 hex characters from the platform's secure RNG. Not a UUID, and not
  /// meant to be: nothing parses it, it only has to be unique per install.
  String _randomId() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }
}
