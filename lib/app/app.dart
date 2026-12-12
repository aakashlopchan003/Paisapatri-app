import 'package:flutter/material.dart';

import '../features/app_lock/presentation/screens/create_pin_screen.dart';
import '../features/app_lock/presentation/screens/enter_pin_screen.dart';
import '../features/onboarding/presentation/screens/choose_banks_screen.dart';
import '../features/onboarding/presentation/screens/done_screen.dart';
import '../features/onboarding/presentation/screens/notification_access_screen.dart';
import '../features/onboarding/presentation/screens/pay_day_screen.dart';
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
    this.hasChosenBanks = false,
    this.hasAnsweredPayDay = false,
  });

  /// Only for tests, so they can open a screen directly.
  final Widget? home;

  /// Read from the database in `main.dart` before the app starts.
  final bool hasConsent;
  final bool hasPin;
  final bool hasChosenBanks;
  final bool hasAnsweredPayDay;

  /// The screen after the splash.
  /// First time: Welcome, Notification access, Choose banks, Pay day,
  /// Create PIN, Done, tabs.
  /// Setup interrupted: the same steps, starting from the first unfinished one.
  /// Setup finished: Enter PIN, tabs.
  Widget _afterSplash() {
    const shell = AppShell();
    if (hasConsent && hasPin) return const EnterPinScreen(next: shell);

    const done = DoneScreen(next: shell);
    final createPin = CreatePinScreen(next: done);
    final payDay = hasAnsweredPayDay
        ? createPin
        : PayDayScreen(next: createPin);
    final banks = hasChosenBanks ? payDay : ChooseBanksScreen(next: payDay);

    if (!hasConsent) {
      return WelcomeScreen(next: NotificationAccessScreen(next: banks));
    }
    // Agreed earlier but did not finish: resume at the first unfinished step.
    if (hasChosenBanks) return payDay;
    return NotificationAccessScreen(next: banks);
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
