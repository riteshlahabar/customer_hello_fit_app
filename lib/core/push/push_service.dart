import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'push_repository.dart';

/// Firebase Cloud Messaging, start to finish: ask for permission, hand the
/// token to the backend, keep handing it over when FCM rotates it, and turn
/// an arriving message into a deep link the router can follow.
///
/// Nothing here draws anything. A foreground message is published on
/// [messages] and a tapped one on [deepLinks]; what the customer sees is the
/// shell's business, not this file's.
class PushService {
  PushService({required PushRepository repository, FirebaseMessaging? messaging})
      : _repository = repository,
        _messaging = messaging ?? FirebaseMessaging.instance;

  final PushRepository _repository;
  final FirebaseMessaging _messaging;

  final _messages = StreamController<RemoteMessage>.broadcast();
  final _deepLinks = StreamController<String>.broadcast();

  StreamSubscription<String>? _tokenRefresh;
  StreamSubscription<RemoteMessage>? _foreground;
  StreamSubscription<RemoteMessage>? _opened;

  /// Messages that arrived while the app was in front. Android shows no
  /// system notification for these — it is the app's job to surface them.
  Stream<RemoteMessage> get messages => _messages.stream;

  /// The `deepLink` the backend's `FcmPushSender` puts in `data`, emitted when
  /// a notification is tapped. The router listens; this has no opinion.
  Stream<String> get deepLinks => _deepLinks.stream;

  /// What the login call should send as its `device`, read before there is a
  /// session to register against.
  ///
  /// Login needs this even though [start] registers the token a moment later:
  /// the backend puts `device.deviceId` into the access token, and
  /// `POST /auth/logout` uses it to revoke the row and null its FCM token.
  /// Sign in without it and signing out leaves the handset still receiving
  /// that account's push.
  ///
  /// Returns a plain record, not a `DeviceInfo` — that type belongs to the
  /// auth feature, and core must not depend on a feature.
  Future<({String platform, String deviceId, String? fcmToken})>
      deviceSnapshot() async {
    String? token;
    try {
      token = await _messaging.getToken();
    } catch (error) {
      debugPrint('PushService: no FCM token at login — $error');
    }

    return (
      platform: _repository.identity.platform,
      deviceId: await _repository.identity.deviceId(),
      fcmToken: token,
    );
  }

  /// Call once, after the user is signed in — registering a token for a
  /// signed-out app would 401, and there is no user to attach it to.
  ///
  /// Safe to call again on a later sign-in: every listener is replaced, never
  /// stacked, so a second login does not deliver each message twice.
  Future<void> start() async {
    await _requestPermission();
    await _registerCurrentToken();

    await _tokenRefresh?.cancel();
    _tokenRefresh = _messaging.onTokenRefresh.listen(_onToken);

    await _foreground?.cancel();
    _foreground = FirebaseMessaging.onMessage.listen(_messages.add);

    await _opened?.cancel();
    _opened = FirebaseMessaging.onMessageOpenedApp.listen(_onOpened);

    // A notification that launched the app from cold is not delivered through
    // onMessageOpenedApp — it is waiting here instead, exactly once.
    final initial = await _messaging.getInitialMessage();
    if (initial != null) _onOpened(initial);
  }

  /// Drops the listeners at sign-out. The token itself is cleared server-side
  /// by `POST /auth/logout`, so there is nothing to unregister from here.
  Future<void> stop() async {
    await _tokenRefresh?.cancel();
    await _foreground?.cancel();
    await _opened?.cancel();
    _tokenRefresh = null;
    _foreground = null;
    _opened = null;
  }

  Future<void> _requestPermission() async {
    // Android 13+ needs POST_NOTIFICATIONS at runtime; below that this is a
    // no-op that still returns authorized. iOS shows the system sheet.
    await _messaging.requestPermission();
  }

  Future<void> _registerCurrentToken() async {
    try {
      final token = await _messaging.getToken();
      if (token != null) await _onToken(token);
    } catch (error) {
      // No Play Services, no network, a simulator — push simply does not work
      // on this handset. Never fatal: the app has to open regardless.
      debugPrint('PushService: could not read FCM token — $error');
    }
  }

  Future<void> _onToken(String token) async {
    await _repository.registerToken(token);
  }

  void _onOpened(RemoteMessage message) {
    final link = message.data['deepLink'];
    if (link is String && link.isNotEmpty) _deepLinks.add(link);
  }

  void dispose() {
    unawaited(stop());
    unawaited(_messages.close());
    unawaited(_deepLinks.close());
  }
}
