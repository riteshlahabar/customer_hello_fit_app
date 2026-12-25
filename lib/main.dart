import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/customer_shell.dart';
import 'app/session_scope.dart';
import 'app/shells.dart';
import 'core/push/push_binder.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_controller.dart';
import 'features/auth/data/auth_models.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/onboarding/onboarding_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/auth/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Android reads android/app/google-services.json at build time, so no
  // options are passed here. A failure must not stop the app: a handset with
  // no Play Services still has to open, just without push.
  try {
    await Firebase.initializeApp();
  } catch (error) {
    debugPrint('Firebase did not start — push is off this run: $error');
  }

  runApp(const SessionScope(child: HelloFitApp()));
}

class HelloFitApp extends StatelessWidget {
  const HelloFitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HelloFit',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const _AuthGate(),
    );
  }
}

/// The single place that decides which screen is the root. Pages 01-07 are
/// all reached from here except the OTP step, which the login screen pushes
/// so that "Edit" and the back gesture mean the same thing.
class _AuthGate extends ConsumerWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authControllerProvider);

    // Starts push on sign-in, stops it on sign-out. No value of its own.
    ref.watch(pushBinderProvider);

    return switch (state) {
      AuthLoading() => const SplashScreen(),
      AuthNeedsOnboarding() => const OnboardingScreen(),
      AuthSignedOut() => const LoginScreen(),
      AuthNeedsRegistration(:final user) =>
        RegisterScreen(mobile: user.mobile),
      AuthNeedsModeChoice() => const ModeChooserScreen(),
      // The customer shell is page 09's design; the instructor half is
      // Phase-1 leftover in `shells.dart` and is not this app's target.
      AuthSignedIn(:final mode) => mode == AppMode.instructor
          ? const ScaffoldWithBottomNav(
              tabs: instructorTabs,
              title: 'HelloFit Teacher',
            )
          : const CustomerShell(),
    };
  }
}
