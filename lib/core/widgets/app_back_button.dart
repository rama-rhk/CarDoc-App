import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

/// Square 48px back button with a light border (design screens 01b, 02).
/// The arrow follows the reading direction (points right in Arabic).
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).back,
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.sky),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap ?? () => context.pop(),
          child: const SizedBox.square(
            dimension: 48,
            child: Icon(Icons.arrow_back, color: AppColors.navy, size: 22),
          ),
        ),
      ),
    );
  }
}
