import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import 'car_dates_screen.dart' show reminderDateLabel;
import 'date_field.dart';
import 'reminder_summary.dart';
import 'reminder_texts.dart';

/// Opens the add / edit form (screen 8). Pops the edited reminder, or null.
Future<Reminder?> showReminderEditor(BuildContext context, Reminder start) =>
    showModalBottomSheet<Reminder>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.white,
      builder: (_) => ReminderEditor(start: start),
    );

/// The type is fixed; the date and the "notify before" choice can change.
class ReminderEditor extends StatefulWidget {
  const ReminderEditor({super.key, required this.start});
  final Reminder start;

  @override
  State<ReminderEditor> createState() => _ReminderEditorState();
}

class _ReminderEditorState extends State<ReminderEditor> {
  late DateTime? _date = widget.start.id == null ? null : widget.start.dueDate;
  late int _notify =
      Reminder.notifyChoices.contains(widget.start.notifyDaysBefore)
      ? widget.start.notifyDaysBefore
      : Reminder.defaultNotifyDays;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = widget.start.type;
    final date = _date;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.start.id == null
                  ? l10n.addReminderTitle(type.label(l10n))
                  : l10n.editReminderTitle(type.label(l10n)),
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 20),
            DateField(
              label: reminderDateLabel(l10n, type),
              value: date,
              help: type == ReminderType.maintenance
                  ? l10n.maintenanceDateHelp
                  : null,
              onChanged: (d) => setState(() => _date = d),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.notifyBeforeLabel,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final days in Reminder.notifyChoices)
                  ChoiceChip(
                    label: Text(notifyBeforeText(l10n, days)),
                    selected: _notify == days,
                    onSelected: (_) => setState(() => _notify = days),
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              l10n.notifyBeforeHelp,
              style: const TextStyle(fontSize: 12.5, color: AppColors.slate),
            ),
            const SizedBox(height: 24),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
              ),
              onPressed: date == null
                  ? null
                  : () => Navigator.pop(
                      context,
                      widget.start.copyWith(
                        dueDate: date,
                        notifyDaysBefore: _notify,
                      ),
                    ),
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
