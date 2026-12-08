import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_back_button.dart';
import 'cars_providers.dart';
import 'istimara_reader.dart';

/// Screen 3 (design/screens/02-AddCar.html): scan the Istimara or enter
/// details manually (FR-06, FR-07).
class AddCarScreen extends ConsumerWidget {
  const AddCarScreen({super.key});

  Future<void> _scan(BuildContext context, WidgetRef ref) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (context) => const _SourceSheet(),
    );
    if (source == null || !context.mounted) return;

    XFile? photo;
    try {
      photo = await ImagePicker().pickImage(source: source);
    } catch (_) {
      return; // No camera, or access was refused.
    }
    if (photo == null || !context.mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _ReadingDialog(),
    );
    ReadFailure? failure;
    try {
      final draft = await ref.read(istimaraReaderProvider).read(photo);
      if (!context.mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      context.push(Routes.carReview, extra: draft);
      return;
    } on ReadError catch (e) {
      failure = e.failure;
    }
    if (!context.mounted) return;
    Navigator.of(context, rootNavigator: true).pop();

    final again = await showDialog<bool>(
      context: context,
      builder: (_) => _ReadFailedDialog(failure!),
    );
    if (!context.mounted) return;
    if (again == true) {
      await _scan(context, ref);
    } else if (again == false) {
      context.push(Routes.carReview);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 56,
              ),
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
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Text(
                      l10n.addCarIntro,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.slate,
                        height: 1.7,
                      ),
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
                                    fontSize: 14,
                                    color: AppColors.slate,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            l10n.istimaraTip,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.slate,
                            ),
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
                      onPressed: () => _scan(context, ref),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: Text(l10n.scanIstimara),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        const Expanded(
                          child: Divider(color: AppColors.sky, height: 1),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            l10n.orDivider,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.slate,
                            ),
                          ),
                        ),
                        const Expanded(
                          child: Divider(color: AppColors.sky, height: 1),
                        ),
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
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.sky),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.shield_outlined,
                            size: 20,
                            color: AppColors.slate,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.privacyNote,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.slate,
                                height: 1.6,
                              ),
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

class _SourceSheet extends StatelessWidget {
  const _SourceSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: Text(
                l10n.scanSourceTitle,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            ListTile(
              minTileHeight: 56,
              leading: const Icon(
                Icons.photo_camera_outlined,
                color: AppColors.primary,
              ),
              title: Text(l10n.scanFromCamera),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              minTileHeight: 56,
              leading: const Icon(
                Icons.photo_library_outlined,
                color: AppColors.primary,
              ),
              title: Text(l10n.scanFromGallery),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadingDialog extends StatelessWidget {
  const _ReadingDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            const SizedBox.square(
              dimension: 28,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
            const SizedBox(width: 18),
            Expanded(child: Text(l10n.readingIstimara)),
          ],
        ),
      ),
    );
  }
}

/// Pops true for "try again", false for manual entry.
class _ReadFailedDialog extends StatelessWidget {
  const _ReadFailedDialog(this.failure);
  final ReadFailure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (title, body) = switch (failure) {
      ReadFailure.unclear => (l10n.readUnclearTitle, l10n.readUnclearBody),
      ReadFailure.wrongDocument => (
        l10n.readWrongDocTitle,
        l10n.readWrongDocBody,
      ),
      ReadFailure.dailyLimit => (l10n.readLimitTitle, l10n.readLimitBody),
      ReadFailure.noInternet => (
        l10n.readNoInternetTitle,
        l10n.errorNoInternet,
      ),
      ReadFailure.generic => (l10n.readFailedTitle, l10n.readFailedBody),
    };
    final canRetry = failure != ReadFailure.dailyLimit;
    return AlertDialog(
      title: Text(title),
      content: Text(body, style: const TextStyle(height: 1.6)),
      actions: [
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.manualEntry),
        ),
        if (canRetry)
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.retryScan),
          ),
      ],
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
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14)),
      );
    for (final metric in path.computeMetrics()) {
      for (double d = 0; d < metric.length; d += 12) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
