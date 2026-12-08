import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/preview.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/locale_provider.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../auth/auth_messages.dart';
import '../auth/auth_providers.dart';
import '../auth/auth_repository.dart';
import '../cars/car.dart';
import '../cars/cars_providers.dart';
import '../cars/cars_repository.dart';
import '../maintenance/maintenance_providers.dart';
import '../reminders/reminders_providers.dart';

/// Screen 11: account, language, cars, sign-out and account deletion
/// (FR-03, FR-04, FR-05, FR-12).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          children: [
            Text(
              l10n.navSettings,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 20),
            _SectionTitle(l10n.settingsAccount),
            const _AccountCard(),
            const SizedBox(height: 24),
            _SectionTitle(l10n.settingsLanguage),
            const _LanguagePicker(),
            const SizedBox(height: 24),
            _SectionTitle(l10n.settingsCars),
            const _CarsList(),
            const SizedBox(height: 32),
            const _SignOutButton(),
            const SizedBox(height: 8),
            const _DeleteAccountButton(),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.slateDark,
        ),
      ),
    ),
  );
}

BoxDecoration _card() => BoxDecoration(
  color: AppColors.white,
  borderRadius: BorderRadius.circular(16),
  border: Border.all(color: AppColors.sky),
);

void _snack(ScaffoldMessengerState m, String text) => m
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));

String _errorText(AppLocalizations l10n, Object e) => switch (e) {
  CarsError(:final failure) => failure.message(l10n),
  AuthError(:final failure) => failure.message(l10n),
  _ => l10n.errorGeneric,
};

// ───────────── Account (FR-04) ─────────────

class _AccountCard extends ConsumerWidget {
  const _AccountCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final name = ref.watch(fullNameProvider).value ?? '';
    final email = ref.watch(authRepositoryProvider).email;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 4, 12),
      decoration: _card(),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.skyLight,
            child: Icon(Icons.person_outline, color: AppColors.royal),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (email != null)
                  Text(
                    email,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.slate,
                    ),
                  ),
              ],
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => _rename(context, ref, name),
            child: Text(l10n.edit),
          ),
        ],
      ),
    );
  }

  Future<void> _rename(BuildContext context, WidgetRef ref, String now) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _NameDialog(current: now),
    );
    if (name == null || name == now) return;
    try {
      await ref.read(authRepositoryProvider).updateFullName(name);
      ref.invalidate(fullNameProvider);
      _snack(messenger, l10n.nameUpdated);
    } catch (e) {
      _snack(messenger, _errorText(l10n, e));
    }
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.current});
  final String current;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _controller = TextEditingController(text: widget.current);
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(context, _controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.editNameTitle),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _save(),
          inputFormatters: [LengthLimitingTextInputFormatter(50)],
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? l10n.fieldRequired : null,
        ),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }
}

// ───────────── Language (FR-04) ─────────────

class _LanguagePicker extends ConsumerWidget {
  const _LanguagePicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(localeProvider).languageCode;
    return SegmentedButton<String>(
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      segments: const [
        // Each language is written in itself.
        ButtonSegment(value: 'ar', label: Text('العربية')),
        ButtonSegment(value: 'en', label: Text('English')),
      ],
      selected: {current},
      onSelectionChanged: (s) => _change(context, ref, s.first, current),
    );
  }

  Future<void> _change(
    BuildContext context,
    WidgetRef ref,
    String code,
    String before,
  ) async {
    if (code == before) return;
    final messenger = ScaffoldMessenger.of(context);
    ref.read(localeProvider.notifier).set(Locale(code));
    try {
      await ref.read(authRepositoryProvider).updateLanguage(code);
    } catch (e) {
      // Not saved: go back so the screen matches the account.
      ref.read(localeProvider.notifier).set(Locale(before));
      final l10n = lookupAppLocalizations(Locale(before));
      _snack(messenger, _errorText(l10n, e));
      return;
    }
    // Notification texts follow the language.
    await ref.read(reminderSyncProvider).sync();
  }
}

// ───────────── Cars (FR-12) ─────────────

class _CarsList extends ConsumerWidget {
  const _CarsList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cars = ref.watch(carsListProvider);
    final activeId = ref.watch(activeCarProvider).value?.id;
    return cars.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Text(_errorText(l10n, e)),
      data: (list) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final car in list)
            _CarTile(car: car, active: car.id == activeId),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              foregroundColor: AppColors.navy,
              side: const BorderSide(color: AppColors.skyMuted),
            ),
            onPressed: () => context.push(Routes.addCar),
            icon: const Icon(Icons.add, size: 20),
            label: Text(l10n.addCar),
          ),
        ],
      ),
    );
  }
}

/// After the cars change: every screen that shows the active car reloads.
void _carsChanged(WidgetRef ref) {
  ref
    ..invalidate(carsListProvider)
    ..invalidate(activeCarProvider)
    ..invalidate(carRemindersProvider)
    ..invalidate(maintenanceRecordsProvider);
}

enum _CarAction { edit, delete }

class _CarTile extends ConsumerWidget {
  const _CarTile({required this.car, required this.active});
  final Car car;
  final bool active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final image = car.imageAsset;
    final subtitle = [
      if (car.year != null) '${car.year}',
      if (car.plateNumber != null) car.plateNumber!,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        selected: active,
        child: Material(
          color: active ? AppColors.skyLight : AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: active ? AppColors.primary : AppColors.sky,
              width: active ? 2 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: active ? null : () => _makeActive(context, ref),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 4, 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 64,
                    height: 44,
                    child: image == null
                        ? const Icon(
                            Icons.directions_car_outlined,
                            color: AppColors.skyMuted,
                            size: 32,
                          )
                        : Image.asset(
                            image,
                            fit: BoxFit.contain,
                            excludeFromSemantics: true,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.directions_car_outlined,
                              color: AppColors.skyMuted,
                              size: 32,
                            ),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${car.make} ${car.model}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (subtitle.isNotEmpty)
                          Text(
                            subtitle,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.slate,
                            ),
                          ),
                        if (active)
                          Text(
                            l10n.activeCarBadge,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  PopupMenuButton<_CarAction>(
                    tooltip: l10n.moreOptions,
                    icon: const Icon(Icons.more_vert, color: AppColors.slate),
                    onSelected: (a) => a == _CarAction.edit
                        ? context.push(Routes.editCar, extra: car)
                        : _delete(context, ref),
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: _CarAction.edit,
                        child: Text(l10n.edit),
                      ),
                      PopupMenuItem(
                        value: _CarAction.delete,
                        child: Text(l10n.delete),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _makeActive(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(carsRepositoryProvider).setActiveCar(car.id);
      _carsChanged(ref);
      _snack(messenger, l10n.activeCarChanged('${car.make} ${car.model}'));
    } catch (e) {
      _snack(messenger, _errorText(l10n, e));
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.deleteCarTitle('${car.make} ${car.model}')),
        content: Text(l10n.deleteCarBody),
        actions: [
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => Navigator.pop(c, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.overdueText,
            ),
            onPressed: () => Navigator.pop(c, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(carsRepositoryProvider).deleteCar(car.id);
      _carsChanged(ref);
      // Its reminders are gone: drop their notifications.
      await ref.read(reminderSyncProvider).sync();
      _snack(messenger, l10n.carDeleted);
    } catch (e) {
      _snack(messenger, _errorText(l10n, e));
    }
  }
}

// ───────────── Sign-out (FR-03) and account deletion (FR-05) ─────────────

class _SignOutButton extends ConsumerWidget {
  const _SignOutButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        foregroundColor: AppColors.navy,
        side: const BorderSide(color: AppColors.royal),
      ),
      onPressed: () async {
        final messenger = ScaffoldMessenger.of(context);
        if (kPreview) return _snack(messenger, l10n.previewDisabled);
        try {
          // No notifications for a signed-out user on this device.
          await ref
              .read(notificationsServiceProvider)
              .cancelAll()
              .catchError((_) {});
          await ref.read(authRepositoryProvider).signOut();
        } catch (e) {
          _snack(messenger, _errorText(l10n, e));
        }
      },
      icon: const Icon(Icons.logout, size: 20),
      label: Text(l10n.signOut),
    );
  }
}

class _DeleteAccountButton extends ConsumerWidget {
  const _DeleteAccountButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return TextButton(
      style: TextButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        foregroundColor: AppColors.overdueText,
      ),
      onPressed: () async {
        final messenger = ScaffoldMessenger.of(context);
        final ok = await showDialog<bool>(
          context: context,
          builder: (_) => const DeleteAccountDialog(),
        );
        if (ok != true) return;
        if (kPreview) return _snack(messenger, l10n.previewDisabled);
        try {
          await ref.read(authRepositoryProvider).deleteAccount();
          await ref
              .read(notificationsServiceProvider)
              .cancelAll()
              .catchError((_) {});
        } catch (e) {
          _snack(messenger, _errorText(l10n, e));
        }
      },
      child: Text(l10n.deleteAccount),
    );
  }
}

/// Pops true only after the confirmation word is typed (FR-05).
class DeleteAccountDialog extends StatefulWidget {
  const DeleteAccountDialog({super.key});

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final word = l10n.deleteAccountWord;
    final typed = _controller.text.trim().toLowerCase() == word.toLowerCase();
    return AlertDialog(
      title: Text(l10n.deleteAccountTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.deleteAccountBody, style: const TextStyle(height: 1.6)),
          const SizedBox(height: 12),
          Text(
            l10n.deleteAccountType(word),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextField(controller: _controller, autofocus: true),
        ],
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.overdueText),
          onPressed: typed ? () => Navigator.pop(context, true) : null,
          child: Text(l10n.deleteAccountConfirm),
        ),
      ],
    );
  }
}
