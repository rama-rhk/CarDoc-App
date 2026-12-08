import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../cars/car.dart';
import '../cars/car_labels.dart';
import '../reminders/reminder_summary.dart';
import '../reminders/reminder_texts.dart';

/// Card colours per car colour (design/screens/CarCard-component.html).
class CarCardPalette {
  const CarCardPalette(
    this.bg,
    this.bg2,
    this.ink,
    this.sub,
    this.body,
    this.stroke,
    this.rim,
    this.win,
  );
  final Color bg, bg2, ink, sub, body, stroke, rim, win;

  static CarCardPalette of(CarColor? color) => switch (color) {
    CarColor.silver => const CarCardPalette(
      Color(0xFFE8ECF1),
      Color(0xFFD5DBE3),
      Color(0xFF03195B),
      Color(0xFF4A5B85),
      Color(0xFFC3CBD6),
      Color(0xFF8A95A5),
      Color(0xFFEAF5FE),
      Color(0xFF2E3D66),
    ),
    CarColor.black => const CarCardPalette(
      Color(0xFF2E3D66),
      Color(0xFF24304F),
      Color(0xFFFFFFFF),
      Color(0xFFCBE9FD),
      Color(0xFF11151F),
      Color(0xFF05070C),
      Color(0xFFA9C8F5),
      Color(0xFF4A5B85),
    ),
    CarColor.red => const CarCardPalette(
      Color(0xFFF7DEDE),
      Color(0xFFF0C9C9),
      Color(0xFF4A1218),
      Color(0xFF7A3A3F),
      Color(0xFFC7303A),
      Color(0xFF8E1F27),
      Color(0xFFF7DEDE),
      Color(0xFF2E3D66),
    ),
    CarColor.blue => const CarCardPalette(
      Color(0xFFCBE9FD),
      Color(0xFFA9D4F7),
      Color(0xFF03195B),
      Color(0xFF2E3D66),
      Color(0xFF1951FC),
      Color(0xFF0B2CB1),
      Color(0xFFCBE9FD),
      Color(0xFF03195B),
    ),
    CarColor.grey => const CarCardPalette(
      Color(0xFFE1E4E8),
      Color(0xFFCDD2D8),
      Color(0xFF1F2633),
      Color(0xFF4A5263),
      Color(0xFF5F6876),
      Color(0xFF3F4651),
      Color(0xFFE1E4E8),
      Color(0xFF2E3D66),
    ),
    CarColor.beige => const CarCardPalette(
      Color(0xFFF4ECDD),
      Color(0xFFEADDC4),
      Color(0xFF3D3020),
      Color(0xFF6B5A3E),
      Color(0xFFCDB07A),
      Color(0xFF9C8152),
      Color(0xFFF4ECDD),
      Color(0xFF2E3D66),
    ),
    CarColor.green => const CarCardPalette(
      Color(0xFFDDEDE2),
      Color(0xFFC8E0CF),
      Color(0xFF14301F),
      Color(0xFF3D5E48),
      Color(0xFF2F7A50),
      Color(0xFF1E5537),
      Color(0xFFDDEDE2),
      Color(0xFF2E3D66),
    ),
    CarColor.white || null => const CarCardPalette(
      Color(0xFFEAF5FE),
      Color(0xFFD6EAFB),
      Color(0xFF03195B),
      Color(0xFF4A5B85),
      Color(0xFFFFFFFF),
      Color(0xFFA9C8F5),
      Color(0xFFCBE9FD),
      Color(0xFF2E3D66),
    ),
  };
}

/// The car card on Home (SPEC §3, approved 3 Dec).
class CarCard extends StatelessWidget {
  const CarCard({
    super.key,
    required this.car,
    required this.reminders,
    required this.onOdometerTap,
    this.onRemindersTap,
  });

  final Car car;

  /// Null while loading or when reminders could not be read.
  final ReminderSummary? reminders;
  final VoidCallback onOdometerTap;
  final VoidCallback? onRemindersTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = CarCardPalette.of(car.color);
    final details = [
      if (car.year != null) '${car.year}',
      if (car.bodyType != null) car.bodyType!.label(l10n),
      if (car.plateNumber != null) car.plateNumber!,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Name, model and details.
        Container(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          decoration: BoxDecoration(
            color: p.bg,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                car.make,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                  color: p.ink,
                ),
              ),
              Text(
                car.model,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: p.sub,
                ),
              ),
              if (details.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  details.join('   ·   '),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: p.ink,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 4),
        // Picture with the odometer.
        Container(
          height: 160,
          decoration: BoxDecoration(
            color: p.bg2,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Semantics(
                image: true,
                label: l10n.carImageLabel,
                child: _CarPicture(car: car, palette: p),
              ),
              PositionedDirectional(
                end: 6,
                bottom: 0,
                child: _OdometerChip(km: car.odometerKm, onTap: onOdometerTap),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        _RemindersSlot(
          summary: reminders,
          border: p.bg2,
          onTap: onRemindersTap,
        ),
      ],
    );
  }
}

class _CarPicture extends StatelessWidget {
  const _CarPicture({required this.car, required this.palette});
  final Car car;
  final CarCardPalette palette;

  @override
  Widget build(BuildContext context) {
    final fallback = _Silhouette(body: car.bodyType, palette: palette);
    final asset = car.imageAsset;
    if (asset == null) return fallback;
    return Image.asset(
      asset,
      width: 300,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => fallback,
    );
  }
}

/// Drawn car used when there is no photo for this body type and colour.
class _Silhouette extends StatelessWidget {
  const _Silhouette({required this.body, required this.palette});
  final BodyType? body;
  final CarCardPalette palette;

  static const _shapes = {
    'sedan': (
      'M14 88 L14 70 Q16 62 30 60 L92 56 L120 34 Q126 30 136 30 L196 30 Q206 30 214 36 L240 56 L276 60 Q288 62 288 72 L288 88 Q288 92 284 92 L250 92 A22 22 0 0 0 206 92 L94 92 A22 22 0 0 0 50 92 L18 92 Q14 92 14 88 Z',
      'M100 56 L124 36 Q128 34 134 34 L160 34 L160 56 Z M166 34 L196 34 Q204 34 210 40 L230 56 L166 56 Z',
      72,
      228,
    ),
    'suv': (
      'M14 86 L14 64 Q16 56 30 54 L70 50 L96 24 Q100 20 110 20 L250 20 Q262 20 268 30 L284 54 Q290 58 290 66 L290 86 Q290 92 284 92 L252 92 A22 22 0 0 0 208 92 L94 92 A22 22 0 0 0 50 92 L20 92 Q14 92 14 86 Z',
      'M78 50 L100 26 Q103 24 110 24 L170 24 L170 50 Z M176 24 L248 24 Q258 24 262 32 L274 50 L176 50 Z',
      72,
      230,
    ),
    'hatchback': (
      'M24 88 L24 68 Q26 60 40 58 L94 54 L122 32 Q128 28 138 28 L218 28 Q230 28 238 40 L266 62 Q274 66 274 76 L274 88 Q274 92 270 92 L246 92 A22 22 0 0 0 202 92 L104 92 A22 22 0 0 0 60 92 L28 92 Q24 92 24 88 Z',
      'M102 54 L126 34 Q130 32 136 32 L166 32 L166 54 Z M172 32 L216 32 Q226 32 232 42 L248 56 L172 56 Z',
      82,
      224,
    ),
    'pickup': (
      'M14 86 L14 62 Q16 54 30 52 L72 48 L96 22 Q100 18 110 18 L170 18 Q178 18 180 26 L182 52 L286 52 Q290 52 290 56 L290 86 Q290 92 284 92 L254 92 A22 22 0 0 0 210 92 L94 92 A22 22 0 0 0 50 92 L20 92 Q14 92 14 86 Z',
      'M80 48 L100 24 Q103 22 110 22 L170 22 Q174 22 175 28 L176 48 Z',
      72,
      232,
    ),
    'van': (
      'M14 86 L14 56 Q16 48 26 44 L60 20 Q66 16 76 16 L276 16 Q288 16 288 28 L288 86 Q288 92 282 92 L254 92 A22 22 0 0 0 210 92 L94 92 A22 22 0 0 0 50 92 L20 92 Q14 92 14 86 Z',
      'M36 46 L64 24 Q68 21 76 21 L110 21 L110 46 Z M116 21 L200 21 L200 46 L116 46 Z',
      72,
      232,
    ),
  };

  static String _hex(Color c) =>
      '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  @override
  Widget build(BuildContext context) {
    final key = switch (body) {
      BodyType.suvMid || BodyType.suvLarge => 'suv',
      BodyType.pickup => 'pickup',
      BodyType.hatchback => 'hatchback',
      BodyType.van => 'van',
      _ => 'sedan',
    };
    final (bodyPath, winPath, w1, w2) = _shapes[key]!;
    String wheel(int x) =>
        '<g transform="translate($x 92)"><circle r="21" fill="#151A26"/>'
        '<circle r="13" fill="${_hex(palette.rim)}"/><circle r="3" fill="#151A26"/></g>';
    final svg =
        '<svg viewBox="0 0 304 116" xmlns="http://www.w3.org/2000/svg">'
        '<ellipse cx="152" cy="104" rx="140" ry="6" fill="#000000" opacity="0.12"/>'
        '<path d="$bodyPath" fill="${_hex(palette.body)}" stroke="${_hex(palette.stroke)}" stroke-width="1.5"/>'
        '<path d="$winPath" fill="${_hex(palette.win)}" opacity="0.9"/>'
        '${wheel(w1)}${wheel(w2)}</svg>';
    return SvgPicture.string(svg, width: 290);
  }
}

class _OdometerChip extends StatelessWidget {
  const _OdometerChip({required this.km, required this.onTap});
  final int? km;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final text = km == null
        ? l10n.odometerAdd
        : l10n.odometerValue(NumberFormat.decimalPattern(locale).format(km));
    return Semantics(
      button: true,
      label: '${l10n.odometerUpdateTitle}: $text',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        // 48 px touch target around the small chip (NFR-15).
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Container(
            constraints: const BoxConstraints(minHeight: 32),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.edit_outlined,
                  size: 14,
                  color: AppColors.slate,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RemindersSlot extends StatelessWidget {
  const _RemindersSlot({
    required this.summary,
    required this.border,
    required this.onTap,
  });

  final ReminderSummary? summary;
  final Color border;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = summary;
    final top = s?.top;
    final status = top?.status(DateTime.now()) ?? ReminderStatus.later;
    final (dot, ink) = switch (status) {
      ReminderStatus.overdue => (AppColors.overdueDot, AppColors.overdueText),
      ReminderStatus.soon => (AppColors.soonDot, AppColors.soonText),
      ReminderStatus.later => (AppColors.onTimeDot, AppColors.onTimeText),
    };
    final text = s == null
        ? '…'
        : top == null
        ? l10n.remindersAllGood
        : '${top.type.label(l10n)} · ${_due(l10n, top)}';

    return Semantics(
      button: onTap != null,
      label:
          '${l10n.remindersLabel}: $text'
          '${(s?.more ?? 0) > 0 ? ' +${s!.more}' : ''}',
      excludeSemantics: true,
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: border),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: s == null ? AppColors.skyMuted : dot,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.remindersLabel,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.slate,
                        ),
                      ),
                      Text(
                        text,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: s == null ? AppColors.slate : ink,
                        ),
                      ),
                    ],
                  ),
                ),
                if ((s?.more ?? 0) > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.skyLight,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '+${s!.more}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: AppColors.slate,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _due(AppLocalizations l10n, Reminder r) =>
      dueText(l10n, r, DateTime.now());
}
