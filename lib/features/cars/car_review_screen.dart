import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_back_button.dart';
import '../auth/auth_messages.dart';
import '../auth/auth_providers.dart';
import 'car.dart';
import 'car_labels.dart';
import 'cars_providers.dart';
import 'cars_repository.dart';
import 'name_match.dart';

/// Pre-filled values for the review screen. Empty for manual entry; filled by
/// the Istimara reader, with low-confidence fields highlighted.
class CarDraft {
  const CarDraft({
    this.make,
    this.model,
    this.year,
    this.plateNumber,
    this.ownerName,
    this.ownerNameLatin,
    this.registrationExpiry,
    this.color,
    this.bodyType,
    this.lowConfidence = const {},
  });

  final String? make;
  final String? model;
  final int? year;
  final String? plateNumber;
  final String? ownerName;

  /// The owner's name in English letters, from the reader. Lets an English
  /// account name match an Arabic Istimara name (SPEC §8). Never saved.
  final String? ownerNameLatin;
  final DateTime? registrationExpiry;
  final CarColor? color;
  final BodyType? bodyType;

  /// Field keys read with low confidence. Highlighted in the form: make,
  /// model, year, plate, owner, expiry.
  final Set<String> lowConfidence;
}

/// Screen 4: review / manual entry (FR-06, FR-08, FR-09, FR-10).
/// With [car], the same form edits a saved car (Settings, approved 8 Dec).
class CarReviewScreen extends ConsumerStatefulWidget {
  const CarReviewScreen({super.key, this.draft = const CarDraft(), this.car});
  final CarDraft draft;

  /// The car being edited, or null when adding a new one.
  final Car? car;

  static const minYear = 1980;
  static const maxYear = 2030;

  @override
  ConsumerState<CarReviewScreen> createState() => _CarReviewScreenState();
}

class _CarReviewScreenState extends ConsumerState<CarReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _make = TextEditingController(
    text: widget.car?.make ?? widget.draft.make,
  );
  late final _model = TextEditingController(
    text: widget.car?.model ?? widget.draft.model,
  );
  late final _plate = TextEditingController(
    text: widget.car?.plateNumber ?? widget.draft.plateNumber,
  );
  late final _odometer = TextEditingController(
    text: widget.car?.odometerKm?.toString(),
  );
  late final _owner = TextEditingController(
    text: widget.car?.ownerName ?? widget.draft.ownerName,
  );

  late int? _year = widget.car?.year ?? widget.draft.year;
  late DateTime? _expiry =
      widget.car?.registrationExpiry ?? widget.draft.registrationExpiry;
  late CarColor? _color = widget.car?.color ?? widget.draft.color;
  late BodyType? _body = widget.car?.bodyType ?? widget.draft.bodyType;
  late CarRelationship? _relationship = widget.car?.relationship;

  bool get _editing => widget.car != null;
  bool _submitted = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    for (final c in [_make, _model, _owner]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_make, _model, _plate, _odometer, _owner]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _shapesVisible =>
      _make.text.trim().isNotEmpty &&
      _model.text.trim().isNotEmpty &&
      _color != null;

  /// FR-09: ask the relationship unless the owner name matches the user's name.
  bool _needsRelationship(String? userName) {
    // Editing: the saved answer is shown and can be changed.
    if (_editing) return true;
    final owner = _owner.text.trim();
    if (owner.isEmpty || userName == null) return true;
    if (compareNames(userName, owner) == NameMatch.match) return false;
    // The Latin spelling only applies while the read owner name is unchanged.
    final latin = widget.draft.ownerNameLatin;
    return latin == null ||
        owner != widget.draft.ownerName?.trim() ||
        compareNames(userName, latin) != NameMatch.match;
  }

  Future<void> _pickExpiry() async {
    final now = DateTime.now();
    final first = DateTime(math.min(now.year - 5, _expiry?.year ?? now.year));
    final last = DateTime(
      math.max(now.year + 5, _expiry?.year ?? now.year),
      12,
      31,
    );
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiry ?? now,
      firstDate: first,
      lastDate: last,
    );
    if (picked != null) setState(() => _expiry = picked);
  }

  Future<void> _save(String? userName) async {
    setState(() => _submitted = true);
    final l10n = AppLocalizations.of(context);
    final needsRel = _needsRelationship(userName);
    final formOk = _formKey.currentState!.validate();
    if (!formOk ||
        _color == null ||
        _body == null ||
        (needsRel && _relationship == null)) {
      return;
    }

    final odometerText = toLatinDigits(_odometer.text.trim());
    final car = NewCar(
      make: _make.text.trim(),
      model: _model.text.trim(),
      year: _year!,
      plateNumber: _nullIfEmpty(_plate.text),
      odometerKm: odometerText.isEmpty ? null : int.parse(odometerText),
      ownerName: _nullIfEmpty(_owner.text),
      relationship: needsRel ? _relationship! : CarRelationship.owner,
      registrationExpiry: _expiry,
      color: _color!,
      bodyType: _body!,
    );

    setState(() => _saving = true);
    if (_editing) {
      await _update(car);
      return;
    }
    try {
      final saved = await ref.read(carsRepositoryProvider).addCar(car);
      if (!mounted) return;
      ref.invalidate(activeCarProvider);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.carSaved)));
      // Screen 4b: optional dates for the reminders (FR-17).
      context.go(Routes.carDates, extra: saved);
    } on CarsError catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.failure.message(l10n))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _update(NewCar car) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(carsRepositoryProvider).updateCar(widget.car!.id, car);
      ref
        ..invalidate(activeCarProvider)
        ..invalidate(carsListProvider);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.carUpdated)));
      if (mounted) Navigator.of(context).maybePop();
    } on CarsError catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.failure.message(l10n))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  static String? _nullIfEmpty(String v) => v.trim().isEmpty ? null : v.trim();

  InputDecoration _decoration(String key, String? hint) {
    final low = widget.draft.lowConfidence.contains(key);
    final l10n = AppLocalizations.of(context);
    if (!low) return InputDecoration(hintText: hint);
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
      borderSide: BorderSide(color: AppColors.soonDot, width: 1.5),
    );
    return InputDecoration(
      hintText: hint,
      fillColor: AppColors.noticeBg,
      enabledBorder: border,
      border: border,
      helperText: l10n.lowConfidence,
      helperStyle: const TextStyle(color: AppColors.soonText),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final userName = ref.watch(fullNameProvider).value;
    final needsRel = _needsRelationship(userName);
    final locale = Localizations.localeOf(context).languageCode;

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            children: [
              Row(
                children: [
                  const AppBackButton(),
                  const SizedBox(width: 12),
                  Text(
                    _editing ? l10n.editCarTitle : l10n.reviewTitle,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (!_editing) ...[
                Text(
                  l10n.reviewIntro,
                  style: const TextStyle(fontSize: 15, color: AppColors.slate),
                ),
                const SizedBox(height: 20),
              ],
              _Label(l10n.makeLabel),
              TextFormField(
                controller: _make,
                textInputAction: TextInputAction.next,
                decoration: _decoration('make', l10n.makeHint),
                validator: _required(l10n),
              ),
              const SizedBox(height: 16),
              _Label(l10n.modelLabel),
              TextFormField(
                controller: _model,
                textInputAction: TextInputAction.next,
                decoration: _decoration('model', l10n.modelHint),
                validator: _required(l10n),
              ),
              const SizedBox(height: 16),
              _Label(l10n.yearLabel),
              DropdownButtonFormField<int>(
                value: _year,
                decoration: _decoration('year', null),
                menuMaxHeight: 320,
                items: [
                  for (
                    var y = CarReviewScreen.maxYear;
                    y >= CarReviewScreen.minYear;
                    y--
                  )
                    DropdownMenuItem(value: y, child: Text('$y')),
                ],
                onChanged: (v) => setState(() => _year = v),
                validator: (v) => v == null ? l10n.fieldRequired : null,
              ),
              const SizedBox(height: 16),
              _Label(l10n.plateLabel, optional: l10n.optionalTag),
              TextFormField(
                controller: _plate,
                textInputAction: TextInputAction.next,
                decoration: _decoration('plate', l10n.plateHint),
              ),
              const SizedBox(height: 16),
              _Label(l10n.odometerLabel, optional: l10n.optionalTag),
              TextFormField(
                controller: _odometer,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: [
                  _LatinDigitsFormatter(),
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(7),
                ],
                decoration: _decoration('odometer', l10n.odometerHint),
              ),
              const SizedBox(height: 16),
              _Label(l10n.ownerLabel, optional: l10n.optionalTag),
              TextFormField(
                controller: _owner,
                textInputAction: TextInputAction.done,
                decoration: _decoration('owner', null),
              ),
              const SizedBox(height: 16),
              _Label(l10n.expiryLabel, optional: l10n.optionalTag),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: _pickExpiry,
                child: InputDecorator(
                  decoration: _decoration('expiry', null).copyWith(
                    suffixIcon: const Icon(
                      Icons.calendar_today_outlined,
                      size: 20,
                      color: AppColors.slate,
                    ),
                  ),
                  child: Text(
                    _expiry == null
                        ? l10n.expiryHint
                        : DateFormat.yMMMd(locale).format(_expiry!),
                    style: TextStyle(
                      fontSize: 15,
                      color: _expiry == null ? AppColors.slate : AppColors.navy,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _Label(l10n.colorLabel),
              _ColorPicker(
                selected: _color,
                onChanged: (c) => setState(() => _color = c),
              ),
              if (_submitted && _color == null) _ErrorText(l10n.colorRequired),
              const SizedBox(height: 24),
              _Label(l10n.shapeLabel),
              if (!_shapesVisible)
                Text(
                  l10n.shapeWaiting,
                  style: const TextStyle(fontSize: 13, color: AppColors.slate),
                )
              else ...[
                Text(
                  l10n.shapePick,
                  style: const TextStyle(fontSize: 13, color: AppColors.slate),
                ),
                const SizedBox(height: 10),
                _ShapePicker(
                  color: _color!,
                  selected: _body,
                  onChanged: (b) => setState(() => _body = b),
                ),
              ],
              if (_submitted && _body == null) _ErrorText(l10n.shapeRequired),
              if (needsRel) ...[
                const SizedBox(height: 24),
                _Label(l10n.relationshipQuestion),
                _RelationshipPicker(
                  selected: _relationship,
                  onChanged: (r) => setState(() => _relationship = r),
                ),
                if (_submitted && _relationship == null)
                  _ErrorText(l10n.relationshipRequired),
              ],
              const SizedBox(height: 28),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _saving ? null : () => _save(userName),
                child: _saving
                    ? const SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppColors.white,
                        ),
                      )
                    : Text(_editing ? l10n.saveChanges : l10n.saveCar),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static FormFieldValidator<String> _required(AppLocalizations l10n) =>
      (v) => (v == null || v.trim().isEmpty) ? l10n.fieldRequired : null;
}

class _Label extends StatelessWidget {
  const _Label(this.text, {this.optional});
  final String text;
  final String? optional;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text.rich(
        TextSpan(
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          children: [
            TextSpan(text: text),
            if (optional != null)
              TextSpan(
                text: '  ($optional)',
                style: const TextStyle(
                  fontWeight: FontWeight.w400,
                  color: AppColors.slate,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Text(
      text,
      style: const TextStyle(fontSize: 12, color: AppColors.overdueText),
    ),
  );
}

class _ColorPicker extends StatelessWidget {
  const _ColorPicker({required this.selected, required this.onChanged});
  final CarColor? selected;
  final ValueChanged<CarColor> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final c in CarColor.values)
          Semantics(
            button: true,
            selected: c == selected,
            label: c.label(l10n),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => onChanged(c),
              child: SizedBox.square(
                dimension: 48,
                child: Center(
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: c.swatch,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: c == selected
                            ? AppColors.primary
                            : AppColors.skyMuted,
                        width: c == selected ? 3 : 1,
                      ),
                    ),
                    child: c == selected
                        ? Icon(
                            Icons.check,
                            size: 18,
                            color: c.swatch.computeLuminance() > 0.5
                                ? AppColors.navy
                                : AppColors.white,
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Image-only cards (no visible names); the name is for screen readers.
class _ShapePicker extends StatelessWidget {
  const _ShapePicker({
    required this.color,
    required this.selected,
    required this.onChanged,
  });
  final CarColor color;
  final BodyType? selected;
  final ValueChanged<BodyType> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.45,
      children: [
        for (final b in BodyType.values)
          Semantics(
            button: true,
            selected: b == selected,
            label: b.label(l10n),
            excludeSemantics: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => onChanged(b),
              child: Ink(
                decoration: BoxDecoration(
                  color: b == selected ? AppColors.skyLight : AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: b == selected ? AppColors.primary : AppColors.sky,
                    width: b == selected ? 2 : 1,
                  ),
                ),
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Center(
                        child: Image.asset(
                          carImageAsset(b, color),
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.directions_car_outlined,
                            size: 48,
                            color: AppColors.skyMuted,
                          ),
                        ),
                      ),
                    ),
                    if (b == selected)
                      const PositionedDirectional(
                        top: 6,
                        end: 6,
                        child: CircleAvatar(
                          radius: 11,
                          backgroundColor: AppColors.primary,
                          child: Icon(
                            Icons.check,
                            size: 14,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _RelationshipPicker extends StatelessWidget {
  const _RelationshipPicker({required this.selected, required this.onChanged});
  final CarRelationship? selected;
  final ValueChanged<CarRelationship> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        for (final r in CarRelationship.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Semantics(
              button: true,
              selected: r == selected,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => onChanged(r),
                child: Ink(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: r == selected ? AppColors.skyLight : AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: r == selected ? AppColors.primary : AppColors.sky,
                      width: r == selected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        r == selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        size: 20,
                        color: r == selected
                            ? AppColors.primary
                            : AppColors.skyMuted,
                      ),
                      const SizedBox(width: 10),
                      Text(r.label(l10n), style: const TextStyle(fontSize: 15)),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _LatinDigitsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = toLatinDigits(newValue.text);
    return newValue.copyWith(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
