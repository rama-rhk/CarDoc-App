import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../auth/auth_messages.dart';
import '../auth/auth_providers.dart';
import '../cars/car.dart';
import '../cars/cars_providers.dart';
import '../cars/cars_repository.dart';
import '../reminders/reminder_summary.dart';
import '../reminders/reminders_providers.dart';
import 'car_card.dart';

/// Screen 5 (design/screens/03-Home.html): greeting, car card, assistant
/// and emergency buttons.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final name = ref.watch(fullNameProvider).value ?? '';
    final activeCar = ref.watch(activeCarProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(activeCarProvider);
            ref.invalidate(carRemindersProvider);
            await ref.read(activeCarProvider.future).catchError((_) => null);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.homeHello(name),
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.slate,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.homeQuestion,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SvgPicture.asset(
                    'assets/brand/CarDoc-icon.svg',
                    width: 44,
                    height: 44,
                    excludeFromSemantics: true,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              activeCar.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 80),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 60),
                  child: Text(
                    e is CarsError
                        ? e.failure.message(l10n)
                        : l10n.errorGeneric,
                    textAlign: TextAlign.center,
                  ),
                ),
                data: (car) => car == null ? const _NoCar() : _ActiveCar(car),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: _bigButton(),
                      onPressed: () => context.go(Routes.assistant),
                      icon: const Icon(Icons.chat_bubble_outline, size: 20),
                      label: Text(l10n.assistantButton),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: _bigButton().copyWith(
                        foregroundColor: const WidgetStatePropertyAll(
                          AppColors.navy,
                        ),
                        side: const WidgetStatePropertyAll(
                          BorderSide(color: AppColors.royal, width: 2),
                        ),
                      ),
                      onPressed: () => context.push(Routes.emergency),
                      icon: const Icon(Icons.warning_amber_rounded, size: 20),
                      label: Text(l10n.emergencyButton),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static ButtonStyle _bigButton() => ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size.fromHeight(64)),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    textStyle: const WidgetStatePropertyAll(
      TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
    ),
  );
}

class _ActiveCar extends ConsumerWidget {
  const _ActiveCar(this.car);
  final Car car;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final reminders = ref.watch(carRemindersProvider(car.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CarCard(
          car: car,
          reminders: reminders.whenOrNull(
            data: (list) => ReminderSummary.of(list, DateTime.now()),
          ),
          onOdometerTap: () => _updateOdometer(context, ref),
          onRemindersTap: () => context.push(Routes.reminders),
        ),
        const SizedBox(height: 8),
        // Until the settings screen can switch cars (FR-12).
        TextButton.icon(
          style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          onPressed: () => context.push(Routes.addCar),
          icon: const Icon(Icons.add, size: 20),
          label: Text(l10n.addAnotherCar),
        ),
      ],
    );
  }

  Future<void> _updateOdometer(BuildContext context, WidgetRef ref) async {
    final km = await showDialog<int>(
      context: context,
      builder: (_) => OdometerDialog(current: car.odometerKm),
    );
    if (km == null || !context.mounted) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(carsRepositoryProvider).updateOdometer(car.id, km);
      ref.invalidate(activeCarProvider);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.odometerUpdated)));
    } on CarsError catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.failure.message(l10n))));
    }
  }
}

/// FR-13: pops the new odometer reading in km, or null when cancelled.
class OdometerDialog extends StatefulWidget {
  const OdometerDialog({super.key, this.current});
  final int? current;

  @override
  State<OdometerDialog> createState() => _OdometerDialogState();
}

class _OdometerDialogState extends State<OdometerDialog> {
  late final _controller = TextEditingController(
    text: widget.current?.toString() ?? '',
  );
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, int.parse(toLatinDigits(_controller.text.trim())));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.odometerUpdateTitle),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _save(),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩۰-۹]')),
            LengthLimitingTextInputFormatter(7),
          ],
          decoration: InputDecoration(hintText: l10n.odometerHint),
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

/// SPEC §3 special case: no car added yet.
class _NoCar extends StatelessWidget {
  const _NoCar();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
      decoration: BoxDecoration(
        color: AppColors.skyLight,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.directions_car_outlined,
            size: 64,
            color: AppColors.skyMuted,
          ),
          const SizedBox(height: 16),
          Text(
            l10n.noCarTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => context.push(Routes.addCar),
            child: Text(l10n.addCar),
          ),
        ],
      ),
    );
  }
}
