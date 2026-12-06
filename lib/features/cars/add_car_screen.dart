import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_back_button.dart';

/// Screen 3 (design/screens/02-AddCar.html): scan the Istimara or enter
/// details manually (FR-06, FR-07).
class AddCarScreen extends StatelessWidget {
  const AddCarScreen({super.key});

  void _scan(BuildContext context) {
    // The AI reader (read-document) is built in the next step.
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.scanComingSoon)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bigButton = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight - 56),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        if (context.canPop()) ...[
                          const AppBackButton(),
                          const SizedBox(width: 12),
                        ],
                        Text(
                          l10n.addCarTitle,
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Text(
                      l10n.addCarIntro,
                      style: const TextStyle(
                          fontSize: 15, color: AppColors.slate, height: 1.7),
                    ),
                    const SizedBox(height: 22),
                    Container(
                      height: 300,
                      decoration: BoxDecoration(
                        color: AppColors.skyLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomPaint(
                            painter: _DashedFramePainter(),
                            child: SizedBox(
                              width: 280,
                              height: 176,
                              child: Center(
                                child: Text(
                                  l10n.istimaraFrame,
                                  style: const TextStyle(
                                      fontSize: 14, color: AppColors.slate),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            l10n.istimaraTip,
                            style: const TextStyle(
                                fontSize: 13, color: AppColors.slate),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(54),
                        shape: bigButton,
                      ),
                      onPressed: () => _scan(context),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: Text(l10n.scanIstimara),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        const Expanded(
                            child: Divider(color: AppColors.sky, height: 1)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            l10n.orDivider,
                            style: const TextStyle(
                                fontSize: 13, color: AppColors.slate),
                          ),
                        ),
                        const Expanded(
                            child: Divider(color: AppColors.sky, height: 1)),
                      ],
                    ),
                    const SizedBox(height: 22),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(54),
                        shape: bigButton,
                        foregroundColor: AppColors.navy,
                        side: const BorderSide(color: AppColors.royal),
                      ),
                      onPressed: () => context.push(Routes.carReview),
                      child: Text(l10n.manualEntry),
                    ),
                    const Spacer(),
                    const SizedBox(height: 22),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.sky),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.shield_outlined,
                              size: 20, color: AppColors.slate),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.privacyNote,
                              style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.slate,
                                  height: 1.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF6B6B6B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Offset.zero & size, const Radius.circular(14)));
    for (final metric in path.computeMetrics()) {
      for (double d = 0; d < metric.length; d += 12) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
