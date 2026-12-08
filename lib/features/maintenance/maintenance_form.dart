import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../auth/auth_messages.dart' show toLatinDigits;
import '../reminders/date_field.dart';
import 'maintenance_record.dart';
import 'maintenance_texts.dart';

/// Opens the add / edit form (FR-14). Pops the record to save, or null.
Future<MaintenanceRecord?> showMaintenanceForm(
  BuildContext context, {
  required String carId,
  MaintenanceRecord? record,
  int? initialOdometerKm,
  String? title,
}) => showModalBottomSheet<MaintenanceRecord>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: AppColors.white,
  builder: (_) => MaintenanceForm(
    carId: carId,
    record: record,
    initialOdometerKm: initialOdometerKm,
    title: title,
  ),
);

class MaintenanceForm extends StatefulWidget {
  const MaintenanceForm({
    super.key,
    required this.carId,
    this.record,
    this.initialOdometerKm,
    this.title,
  });
  final String carId;
  final MaintenanceRecord? record;

  /// Prefilled mileage for a new record (the car's current odometer).
  final int? initialOdometerKm;

  /// Replaces the default title (closing a maintenance reminder).
  final String? title;

  @override
  State<MaintenanceForm> createState() => _MaintenanceFormState();
}

class _MaintenanceFormState extends State<MaintenanceForm> {
  late MaintenanceType? _type = widget.record?.type;
  late DateTime? _date = widget.record?.serviceDate ?? _today;
  late final _km = TextEditingController(
    text:
        (widget.record?.odometerKm ?? widget.initialOdometerKm)?.toString() ??
        '',
  );
  late final _notes = TextEditingController(text: widget.record?.notes ?? '');

  static DateTime get _today {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  bool get _futureDate => _date?.isAfter(_today) ?? false;

  @override
  void dispose() {
    _km.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    final km = toLatinDigits(_km.text.trim());
    final notes = _notes.text.trim();
    Navigator.pop(
      context,
      MaintenanceRecord(
        id: widget.record?.id,
        carId: widget.carId,
        type: _type!,
        serviceDate: _date!,
        odometerKm: km.isEmpty ? null : int.tryParse(km),
        notes: notes.isEmpty ? null : notes,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canSave = _type != null && _date != null && !_futureDate;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.title ??
                    (widget.record == null
                        ? l10n.addMaintenanceTitle
                        : l10n.editMaintenanceTitle),
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.maintenanceTypeLabel,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in MaintenanceType.values)
                    ChoiceChip(
                      label: Text(t.label(l10n)),
                      selected: _type == t,
                      onSelected: (_) => setState(() => _type = t),
                      materialTapTargetSize: MaterialTapTargetSize.padded,
                    ),
                ],
              ),
              if (_type == MaintenanceType.other) ...[
                const SizedBox(height: 4),
                Text(
                  l10n.maintenanceOtherHelp,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.slate,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              DateField(
                label: l10n.maintenanceDateLabel,
                value: _date,
                onChanged: (d) => setState(() => _date = d),
              ),
              if (_futureDate) ...[
                const SizedBox(height: 4),
                Text(
                  l10n.maintenanceFutureDate,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.overdueText,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Text(
                l10n.maintenanceOdometerLabel,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _km,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩۰-۹]')),
                  LengthLimitingTextInputFormatter(7),
                ],
                decoration: InputDecoration(hintText: l10n.odometerHint),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.maintenanceNotesLabel,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _notes,
                minLines: 2,
                maxLines: 4,
                maxLength: MaintenanceRecord.notesMaxLength,
                decoration: InputDecoration(
                  hintText: l10n.maintenanceNotesHint,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                ),
                onPressed: canSave ? _save : null,
                child: Text(l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
