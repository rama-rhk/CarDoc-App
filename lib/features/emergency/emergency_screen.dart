import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/open_url.dart';
import '../../core/widgets/app_back_button.dart';

/// Official Najm app listings, checked on the stores (8 Dec).
abstract final class NajmLinks {
  static final playMarket = Uri.parse('market://details?id=com.najm.najm');
  static final playWeb = Uri.parse(
    'https://play.google.com/store/apps/details?id=com.najm.najm',
  );
  static final appStore = Uri.parse('https://apps.apple.com/app/id953140409');
  static final website = Uri.parse('https://najm.sa');
}

/// Screen 9 (design/screens/05-Emergency.html, FR-30, FR-31, NFR-11).
/// Everything here is built into the app, so it works offline.
class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key, this.open = openExternally});
  final UrlOpener open;

  Future<void> _call(BuildContext context, String number) async {
    // Opens the phone's dialer with the number ready (no CALL_PHONE permission).
    final ok = await open(Uri(scheme: 'tel', path: number));
    if (!ok && context.mounted) _cannotOpen(context);
  }

  Future<void> _openNajm(BuildContext context) async {
    final ios = Theme.of(context).platform == TargetPlatform.iOS;
    final links = ios
        ? [NajmLinks.appStore, NajmLinks.website]
        : [NajmLinks.playMarket, NajmLinks.playWeb, NajmLinks.website];
    for (final uri in links) {
      if (await open(uri)) return;
    }
    if (context.mounted) _cannotOpen(context);
  }

  void _cannotOpen(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).cannotOpenOnDevice),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final numbers = [
      (l10n.emAmbulance, l10n.emAmbulanceBy, '997', true),
      (l10n.emUnified, l10n.emUnifiedBy, '911', true),
      (l10n.emTraffic, l10n.emTrafficBy, '993', false),
      (l10n.emHighway, l10n.emHighwayBy, '996', false),
      (l10n.emNajm, l10n.emNajmBy, '199033', false),
    ];
    final steps = [
      l10n.safetyStep1,
      l10n.safetyStep2,
      l10n.safetyStep3,
      l10n.safetyStep4,
    ];
    final bigButton = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          children: [
            Row(
              children: [
                if (Navigator.of(context).canPop()) ...[
                  const AppBackButton(),
                  const SizedBox(width: 12),
                ],
                Text(
                  l10n.emergencyTitle,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: AppColors.skyLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.safetyFirst,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  for (var i = 0; i < steps.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 20,
                            child: Text(
                              '${i + 1}.',
                              style: const TextStyle(fontSize: 13, height: 1.7),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              steps[i],
                              style: const TextStyle(fontSize: 13, height: 1.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.emergencyNumbers,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            for (final (title, by, number, main) in numbers) ...[
              _NumberTile(
                title: title,
                by: by,
                number: number,
                emphasized: main,
                onTap: () => _call(context, number),
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 4),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: bigButton,
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onPressed: () => _openNajm(context),
              child: Text(l10n.najmAppButton),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: bigButton,
                foregroundColor: AppColors.navy,
                side: const BorderSide(color: AppColors.royal),
                textStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onPressed: () => context.go(Routes.workshops),
              child: Text(l10n.nearestWorkshopsButton),
            ),
          ],
        ),
      ),
    );
  }
}

class _NumberTile extends StatelessWidget {
  const _NumberTile({
    required this.title,
    required this.by,
    required this.number,
    required this.emphasized,
    required this.onTap,
  });

  final String title;
  final String by;
  final String number;
  final bool emphasized;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14);
    return Semantics(
      button: true,
      label: '$title، $by، $number',
      excludeSemantics: true,
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: emphasized
              ? const BorderSide(color: AppColors.royal, width: 2)
              : const BorderSide(color: AppColors.skyMuted),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 54),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.navy,
                          ),
                        ),
                        Text(
                          by,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.slate,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    number,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.phone_outlined,
                    size: 20,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
