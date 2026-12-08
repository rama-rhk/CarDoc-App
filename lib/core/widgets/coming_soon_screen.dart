import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import 'app_back_button.dart';

/// TEMPORARY page for screens not built yet (assistant, maintenance,
/// workshops, settings, emergency). [extra] adds widgets under the message,
/// e.g. sign-out on the settings tab until the settings screen exists.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({
    super.key,
    required this.title,
    required this.icon,
    this.extra = const [],
  });

  final String title;
  final IconData icon;
  final List<Widget> extra;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (context.canPop()) ...[
                    const AppBackButton(),
                    const SizedBox(width: 12),
                  ],
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Icon(icon, size: 64, color: AppColors.skyMuted),
              const SizedBox(height: 16),
              Text(
                l10n.comingSoonTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.comingSoonBody,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, color: AppColors.slate),
              ),
              const Spacer(),
              ...extra,
            ],
          ),
        ),
      ),
    );
  }
}
