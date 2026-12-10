import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/auth_controller.dart';
import '../providers.dart';

/// Ties the push service to the session: start it once the customer is in,
/// stop it the moment they are out.
///
/// It exists as a provider rather than a `ref.listen` inside the auth gate so
/// that the rule lives in one place and the gate stays a widget that only
/// picks a screen. Watch it once, high up; it has no value of its own.
final pushBinderProvider = Provider<void>((ref) {
  final service = ref.watch(pushServiceProvider);
  final signedIn = ref.watch(authControllerProvider) is AuthSignedIn;

  if (signedIn) {
    // Not awaited: the shell must draw now, and a token that registers a
    // moment later is not something the customer can perceive.
    service.start();
  } else {
    service.stop();
  }
});
