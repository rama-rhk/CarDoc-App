import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/open_url.dart';

/// A service the user can look for near them in Google Maps.
enum WorkshopService {
  general(Icons.build_outlined, 'ورشة سيارات', 'car repair'),
  oil(Icons.oil_barrel_outlined, 'تغيير زيت سيارات', 'oil change'),
  tires(Icons.tire_repair, 'محل إطارات سيارات', 'tire shop'),
  battery(Icons.battery_charging_full, 'بطاريات سيارات', 'car battery shop'),
  ac(Icons.ac_unit, 'صيانة مكيف سيارات', 'car AC repair'),
  brakes(Icons.album_outlined, 'صيانة فرامل سيارات', 'brake repair');

  const WorkshopService(this.icon, this.queryAr, this.queryEn);
  final IconData icon;
  final String queryAr;
  final String queryEn;

  String label(AppLocalizations l10n) => switch (this) {
    general => l10n.workshopGeneral,
    oil => l10n.workshopOil,
    tires => l10n.workshopTires,
    battery => l10n.workshopBattery,
    ac => l10n.workshopAc,
    brakes => l10n.workshopBrakes,
  };

  /// A Google Maps search link (Maps URLs: no key, no billing). With no place
  /// in the query, Maps looks near the user's current location, so the app
  /// itself never asks for or sees the location.
  Uri mapsUrl(String languageCode) => Uri.https(
    'www.google.com',
    '/maps/search/',
    {'api': '1', 'query': languageCode == 'ar' ? queryAr : queryEn},
  );
}

/// Opens a Maps search, with a message when no app can open it.
Future<void> openWorkshopSearch(
  BuildContext context,
  UrlOpener open, [
  WorkshopService service = WorkshopService.general,
]) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final language = Localizations.localeOf(context).languageCode;
  if (!await open(service.mapsUrl(language))) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.cannotOpenOnDevice)));
  }
}

/// Screen 10: nearby workshops by service type. Each card opens a Google Maps
/// search near the user's location (FR-27, FR-28; approved 8 Dec).
class WorkshopsScreen extends StatelessWidget {
  const WorkshopsScreen({super.key, this.open = openExternally});
  final UrlOpener open;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          children: [
            Text(
              l10n.workshopsTitle,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.workshopsIntro,
              style: const TextStyle(fontSize: 14, color: AppColors.slate),
            ),
            const SizedBox(height: 20),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.35,
              children: [
                for (final s in WorkshopService.values)
                  _ServiceCard(
                    service: s,
                    onTap: () => openWorkshopSearch(context, open, s),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 18,
                  color: AppColors.slate,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.workshopsNote,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.slate,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service, required this.onTap});
  final WorkshopService service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = service.label(l10n);
    return Semantics(
      button: true,
      label: l10n.workshopOpenIn(label),
      excludeSemantics: true,
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Ink(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.sky),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: AppColors.skyLight,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(service.icon, color: AppColors.primary),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.open_in_new,
                      size: 18,
                      color: AppColors.slate,
                    ),
                  ],
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
