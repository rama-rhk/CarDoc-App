import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';

/// A tappable date box with a clear button (car dates, reminder form).
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.help,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final String? help;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final v = value;
    final first = DateTime(now.year - 5);
    final last = DateTime(now.year + 15, 12, 31);
    final picked = await showDatePicker(
      context: context,
      initialDate: v == null || v.isBefore(first) || v.isAfter(last) ? now : v,
      firstDate: first,
      lastDate: last,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final v = value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Semantics(
          button: true,
          label:
              '$label: ${v == null ? l10n.pickDate : DateFormat.yMMMd(locale).format(v)}',
          excludeSemantics: true,
          child: Material(
            color: v == null ? AppColors.white : AppColors.inputActiveBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: v == null ? AppColors.skyMuted : AppColors.royal,
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _pick(context),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: Row(
                  children: [
                    const SizedBox(width: 14),
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                      color: AppColors.slate,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        v == null
                            ? l10n.pickDate
                            : DateFormat.yMMMd(locale).format(v),
                        style: TextStyle(
                          fontSize: 15,
                          color: v == null ? AppColors.slate : AppColors.navy,
                        ),
                      ),
                    ),
                    if (v != null)
                      IconButton(
                        tooltip: l10n.clearDate,
                        onPressed: () => onChanged(null),
                        icon: const Icon(
                          Icons.close,
                          size: 20,
                          color: AppColors.slate,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (help != null) ...[
          const SizedBox(height: 4),
          Text(
            help!,
            style: const TextStyle(fontSize: 12.5, color: AppColors.slate),
          ),
        ],
      ],
    );
  }
}
