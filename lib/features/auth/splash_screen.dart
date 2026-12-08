import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/env.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import 'auth_providers.dart';

/// Screen 0 (design/screens/00-Splash.html). Opens Home when a saved session
/// exists, otherwise Welcome (FR-03).
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    if (Env.isConfigured) _continue();
  }

  Future<void> _continue() async {
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    final signedIn = ref.read(authRepositoryProvider).currentSession != null;
    context.go(signedIn ? Routes.home : Routes.welcome);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primary, AppColors.royal, AppColors.navy],
            stops: [0, 0.55, 1],
          ),
        ),
        padding: const EdgeInsets.fromLTRB(28, 0, 28, 56),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              SvgPicture.asset(
                'assets/brand/CarDoc-icon.svg',
                width: 112,
                height: 112,
                semanticsLabel: 'CarDoc',
              ),
              const SizedBox(height: 22),
              const Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  'CarDoc',
                  style: TextStyle(
                    fontFamily: 'IBMPlexSans',
                    fontSize: 40,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.appTagline,
                style: const TextStyle(fontSize: 16, color: AppColors.sky),
              ),
              const Spacer(),
              if (Env.isConfigured)
                Semantics(label: l10n.loading, child: const _LoadingDots())
              else
                const Text(
                  Env.missingMessage,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(color: AppColors.white, fontSize: 13),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingDots extends StatefulWidget {
  const _LoadingDots();

  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const levels = [1.0, 0.55, 0.25];
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final shift = (_controller.value * 3).floor();
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            return Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.white.withValues(
                  alpha: levels[(i + shift) % 3],
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
