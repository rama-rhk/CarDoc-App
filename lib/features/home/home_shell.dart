import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/l10n/locale_provider.dart';
import '../auth/auth_providers.dart';
import '../reminders/reminders_providers.dart';

/// The bottom bar (SPEC §3): Home · Assistant · Maintenance · Workshops ·
/// Settings. Each tab keeps its own state (go_router StatefulShellRoute).
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  @override
  void initState() {
    super.initState();
    _start();
  }

  /// FR-04: the language saved on the account follows the user to any
  /// device. FR-19: then the scheduled notifications are brought up to date
  /// (reminders may have changed on another device), in that language.
  Future<void> _start() async {
    try {
      final code = await ref.read(authRepositoryProvider).fetchLanguage();
      if (mounted && (code == 'ar' || code == 'en')) {
        ref.read(localeProvider.notifier).set(Locale(code!));
      }
    } catch (_) {
      // Offline: keep the current language.
    }
    if (mounted) await ref.read(reminderSyncProvider).sync();
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    final l10n = AppLocalizations.of(context);
    final tabs = [
      (Icons.home_outlined, Icons.home, l10n.navHome),
      (Icons.chat_bubble_outline, Icons.chat_bubble, l10n.navAssistant),
      (Icons.assignment_outlined, Icons.assignment, l10n.navMaintenance),
      (Icons.location_on_outlined, Icons.location_on, l10n.navWorkshops),
      (Icons.settings_outlined, Icons.settings, l10n.navSettings),
    ];

    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.sky)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 72,
            child: Row(
              children: [
                for (var i = 0; i < tabs.length; i++)
                  Expanded(
                    child: _Tab(
                      icon: tabs[i].$1,
                      selectedIcon: tabs[i].$2,
                      label: tabs[i].$3,
                      selected: shell.currentIndex == i,
                      // Tapping the current tab goes back to its first page.
                      onTap: () => shell.goBranch(
                        i,
                        initialLocation: i == shell.currentIndex,
                      ),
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

class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.navy : AppColors.slate;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(selected ? selectedIcon : icon, size: 24, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                color: color,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
