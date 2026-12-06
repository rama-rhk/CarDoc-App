import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_providers.dart';
import '../../features/auth/auth_repository.dart';
import '../../features/auth/otp_screen.dart';
import '../../features/auth/splash_screen.dart';
import '../../features/auth/welcome_screen.dart';
import '../../features/cars/add_car_screen.dart';
import '../../features/cars/car_review_screen.dart';
import '../../features/home/home_placeholder_screen.dart';

abstract final class Routes {
  static const splash = '/';
  static const welcome = '/welcome';
  static const otp = '/otp';
  static const home = '/home';
  static const addCar = '/cars/add';
  static const carReview = '/cars/review';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authRepositoryProvider);
  final refresh = _AuthRefresh(auth);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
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
      GoRoute(
        path: Routes.home,
        builder: (context, state) => const HomePlaceholderScreen(),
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
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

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
