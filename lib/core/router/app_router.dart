import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/assistant/assistant_screen.dart';
import '../../features/auth/auth_providers.dart';
import '../../features/auth/auth_repository.dart';
import '../../features/auth/otp_screen.dart';
import '../../features/auth/splash_screen.dart';
import '../../features/auth/welcome_screen.dart';
import '../../features/cars/add_car_screen.dart';
import '../../features/cars/car.dart';
import '../../features/cars/car_review_screen.dart';
import '../../features/emergency/emergency_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/home/home_shell.dart';
import '../../features/maintenance/maintenance_screen.dart';
import '../../features/reminders/car_dates_screen.dart';
import '../../features/reminders/reminders_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/workshops/workshops_screen.dart';
import '../config/preview.dart';
import '../l10n/app_localizations.dart';

abstract final class Routes {
  static const splash = '/';
  static const welcome = '/welcome';
  static const otp = '/otp';
  static const home = '/home';
  static const assistant = '/assistant';
  static const maintenance = '/maintenance';
  static const workshops = '/workshops';
  static const settings = '/settings';
  static const emergency = '/emergency';
  static const addCar = '/cars/add';
  static const carReview = '/cars/review';
  static const carDates = '/cars/dates';
  static const reminders = '/reminders';
  static const editCar = '/cars/edit';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  // Development preview: no sign-in, start on Home (core/config/preview.dart).
  final auth = kPreview ? null : ref.watch(authRepositoryProvider);
  final refresh = auth == null ? null : _AuthRefresh(auth);
  if (refresh != null) ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: kPreview ? Routes.home : Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      if (auth == null) return null;
      final loc = state.matchedLocation;
      if (loc == Routes.splash) return null; // Splash decides on its own.
      final signedIn = auth.currentSession != null;
      final onAuthPage = loc == Routes.welcome || loc == Routes.otp;
      if (signedIn && onAuthPage) return Routes.home;
      if (!signedIn && !onAuthPage) return Routes.welcome;
      // The OTP screen needs the email from the welcome screen.
      if (loc == Routes.otp && state.extra is! OtpArgs) return Routes.welcome;
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: Routes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: Routes.otp,
        builder: (context, state) => OtpScreen(args: state.extra! as OtpArgs),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(shell: shell),
        branches: [
          _branch(Routes.home, (_) => const HomeScreen()),
          _branch(Routes.assistant, (_) => const AssistantScreen()),
          _branch(Routes.maintenance, (_) => const MaintenanceScreen()),
          _branch(Routes.workshops, (_) => const WorkshopsScreen()),
          _branch(Routes.settings, (_) => const SettingsScreen()),
        ],
      ),
      GoRoute(
        path: Routes.emergency,
        builder: (context, state) => const EmergencyScreen(),
      ),
      GoRoute(
        path: Routes.addCar,
        builder: (context, state) => const AddCarScreen(),
      ),
      GoRoute(
        path: Routes.carReview,
        builder: (context, state) => CarReviewScreen(
          draft: state.extra is CarDraft
              ? state.extra! as CarDraft
              : const CarDraft(),
        ),
      ),
      GoRoute(
        path: Routes.carDates,
        // Needs the saved car; without it there is nothing to date.
        redirect: (context, state) => state.extra is Car ? null : Routes.home,
        builder: (context, state) => CarDatesScreen(car: state.extra! as Car),
      ),
      GoRoute(
        path: Routes.editCar,
        redirect: (context, state) =>
            state.extra is Car ? null : Routes.settings,
        builder: (context, state) => CarReviewScreen(car: state.extra! as Car),
      ),
      GoRoute(
        path: Routes.reminders,
        builder: (context, state) => const RemindersScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

StatefulShellBranch _branch(
  String path,
  Widget Function(AppLocalizations l10n) page,
) => StatefulShellBranch(
  routes: [
    GoRoute(
      path: path,
      builder: (context, state) => page(AppLocalizations.of(context)),
    ),
  ],
);

/// Re-runs the router redirect whenever the auth state changes
/// (sign-in, sign-out, session expiry).
class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh(AuthRepository auth) {
    _sub = auth.authChanges.listen((_) => notifyListeners());
  }
  late final StreamSubscription<Object?> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
