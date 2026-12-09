import 'package:flutter/material.dart';

import '../features/app_lock/presentation/screens/create_pin_screen.dart';
import '../features/app_lock/presentation/screens/enter_pin_screen.dart';
import '../features/onboarding/presentation/screens/choose_banks_screen.dart';
import '../features/onboarding/presentation/screens/notification_access_screen.dart';
import '../features/onboarding/presentation/screens/splash_screen.dart';
import '../features/onboarding/presentation/screens/welcome_screen.dart';
import 'app_shell.dart';
import 'theme/app_theme.dart';

/// The root widget. It sets the theme and opens the first screen.
/// It must sit inside a `ProviderScope` (see `main.dart`).
class PaisaPatriApp extends StatelessWidget {
  const PaisaPatriApp({
    super.key,
    this.home,
    this.hasConsent = false,
    this.hasPin = false,
  });

  /// Only for tests, so they can open a screen directly.
  final Widget? home;

  /// Read from the database in `main.dart` before the app starts.
  final bool hasConsent;
  final bool hasPin;

  /// The screen after the splash.
  /// First time: Welcome, Notification access, Choose banks, Create PIN, tabs.
  /// After that: Enter PIN, tabs.
  Widget _afterSplash() {
    const shell = AppShell();
    if (!hasConsent) {
      return const WelcomeScreen(
        next: NotificationAccessScreen(
          next: ChooseBanksScreen(next: CreatePinScreen(next: shell)),
        ),
      );
    }
    // Agreed earlier but closed the app before making a PIN.
    if (!hasPin) return const CreatePinScreen(next: shell);
    return const EnterPinScreen(next: shell);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PaisaPatri',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: home ?? SplashScreen(next: _afterSplash()),
    );
  }
}
