import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/open_url.dart';
import '../auth/auth_messages.dart';
import '../cars/car.dart';
import '../cars/cars_providers.dart';
import '../cars/cars_repository.dart';
import '../workshops/workshops_screen.dart' show openWorkshopSearch;
import 'assistant_providers.dart';
import 'assistant_reply.dart';
import 'assistant_repository.dart';

/// Screen 6 (design/screens/04-Assistant.html): chat about the active car
/// (FR-22 to FR-25). The chat lives in this screen's memory only: it is
/// never saved, and it is cleared by "New chat", a change of car, or closing
/// the app.
class AssistantScreen extends ConsumerWidget {
  const AssistantScreen({super.key, this.open = openExternally});
  final UrlOpener open;

  /// Messages per day (NFR-13); the server enforces it.
  static const dailyLimit = 30;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final car = ref.watch(activeCarProvider);
    return Scaffold(
      body: SafeArea(
        child: car.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => _Centered(
            text: e is CarsError ? e.failure.message(l10n) : l10n.errorGeneric,
          ),
          data: (car) => car == null
              ? _Centered(
                  text: l10n.assistantNoCar,
                  action: l10n.addCar,
                  onAction: () => context.push(Routes.addCar),
                )
              // A new car starts a new chat.
              : _Chat(key: ValueKey(car.id), car: car, open: open),
        ),
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.text, this.action, this.onAction});
  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, color: AppColors.slateDark),
          ),
          if (action != null) ...[
            const SizedBox(height: 16),
            FilledButton(onPressed: onAction, child: Text(action!)),
          ],
        ],
      ),
    ),
  );
}

class _Chat extends ConsumerStatefulWidget {
  const _Chat({super.key, required this.car, required this.open});
  final Car car;
  final UrlOpener open;

  @override
  ConsumerState<_Chat> createState() => _ChatState();
}

class _ChatState extends ConsumerState<_Chat> {
  final _turns = <ChatTurn>[];
  final _input = TextEditingController();
  final _scroll = ScrollController();
  bool _sending = false;
  AssistantFailure? _failure;

  /// The message whose reply failed, for "Try again".
  String? _failed;

  @override
  void initState() {
    super.initState();
    _input.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(String text) {
    final message = text.trim();
    if (message.isEmpty || _sending) return;
    _input.clear();
    setState(() {
      _turns.add(UserTurn(message));
      _failure = null;
      _failed = null;
    });
    _request(message);
  }

  Future<void> _request(String message) async {
    // Everything before this message's own turn.
    final history = _turns.sublist(0, _turns.length - 1);
    setState(() => _sending = true);
    _scrollToEnd();
    try {
      final reply = await ref
          .read(assistantRepositoryProvider)
          .send(carId: widget.car.id, message: message, history: history);
      if (!mounted) return;
      setState(() => _turns.add(AssistantTurn(reply)));
    } on AssistantError catch (e) {
      if (!mounted) return;
      setState(() {
        _failure = e.failure;
        _failed = message;
      });
    } finally {
      if (mounted) setState(() => _sending = false);
      _scrollToEnd();
    }
  }

  void _retry() {
    final message = _failed;
    if (message == null || _sending) return;
    setState(() {
      _failure = null;
      _failed = null;
    });
    _request(message);
  }

  void _newChat() => setState(() {
    _turns.clear();
    _failure = null;
    _failed = null;
    _input.clear();
  });

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  String _carSummary(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final car = widget.car;
    return [
      [car.make, car.model, if (car.year != null) '${car.year}'].join(' '),
      if (car.odometerKm != null)
        l10n.odometerValue(
          NumberFormat.decimalPattern(locale).format(car.odometerKm),
        ),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        // Title, the car the assistant knows, and "New chat".
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.assistantTitle,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.skyLight,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        l10n.assistantKnowsCar(_carSummary(context)),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.slateDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_turns.isNotEmpty)
                IconButton(
                  tooltip: l10n.assistantNewChat,
                  onPressed: _sending ? null : _newChat,
                  icon: const Icon(Icons.add_comment_outlined),
                  color: AppColors.navy,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            children: [
              if (_turns.isEmpty) _Welcome(onPick: _send),
              for (final t in _turns)
                switch (t) {
                  UserTurn(:final text) => _UserBubble(text),
                  AssistantTurn(:final reply) => _AssistantBubble(
                    reply: reply,
                    open: widget.open,
                  ),
                },
              if (_sending) const _Thinking(),
              if (_failure != null)
                _FailureNote(
                  failure: _failure!,
                  onRetry: _failure == AssistantFailure.dailyLimit
                      ? null
                      : _retry,
                ),
            ],
          ),
        ),
        _Composer(
          controller: _input,
          enabled: !_sending,
          onSend: () => _send(_input.text),
        ),
      ],
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.onPick});
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final suggestions = [
      l10n.assistantSuggestion1,
      l10n.assistantSuggestion2,
      l10n.assistantSuggestion3,
      l10n.assistantSuggestion4,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.assistantIntro,
          style: const TextStyle(
            fontSize: 15,
            height: 1.6,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.assistantNotSaved,
          style: const TextStyle(fontSize: 12.5, color: AppColors.slate),
        ),
        const SizedBox(height: 20),
        Text(
          l10n.assistantSuggestionsTitle,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in suggestions)
              ActionChip(
                label: Text(s),
                onPressed: () => onPick(s),
                backgroundColor: AppColors.white,
                side: const BorderSide(color: AppColors.skyMuted),
                labelStyle: const TextStyle(
                  fontSize: 13.5,
                  color: AppColors.navy,
                ),
                materialTapTargetSize: MaterialTapTargetSize.padded,
              ),
          ],
        ),
      ],
    );
  }
}

class _UserBubble extends StatelessWidget {
  const _UserBubble(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      constraints: const BoxConstraints(maxWidth: 280),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadiusDirectional.only(
          topStart: Radius.circular(16),
          topEnd: Radius.circular(16),
          bottomEnd: Radius.circular(16),
          bottomStart: Radius.circular(4),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 14.5, color: AppColors.white),
      ),
    ),
  );
}

class _AssistantBubble extends StatelessWidget {
  const _AssistantBubble({required this.reply, required this.open});
  final AssistantReply reply;
  final UrlOpener open;

  /// A plain answer (or an off-topic apology) needs no diagnosis rows.
  bool get _isDiagnosis =>
      reply.possibleCauses.isNotEmpty ||
      reply.severity != Severity.low ||
      reply.safeToDrive != SafeToDrive.yes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const label = TextStyle(fontWeight: FontWeight.w700);
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: AppColors.skyLight,
                borderRadius: BorderRadiusDirectional.only(
                  topStart: Radius.circular(16),
                  topEnd: Radius.circular(16),
                  bottomStart: Radius.circular(16),
                  bottomEnd: Radius.circular(4),
                ),
              ),
              child: DefaultTextStyle.merge(
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: AppColors.navy,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Emergency first (SPEC §7).
                    if (reply.isUrgent) ...[
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.overdueText,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: () => context.push(Routes.emergency),
                        icon: const Icon(Icons.warning_amber_rounded),
                        label: Text(l10n.assistantEmergency),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Text(reply.reply),
                    if (reply.possibleCauses.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(l10n.assistantCauses, style: label),
                      for (final c in reply.possibleCauses) Text('• $c'),
                    ],
                    if (_isDiagnosis) ...[
                      const SizedBox(height: 8),
                      _SeverityRow(severity: reply.severity),
                    ],
                    if (reply.nextStep.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(l10n.assistantNextStep, style: label),
                      Text(reply.nextStep),
                    ],
                    if (_isDiagnosis) ...[
                      const SizedBox(height: 8),
                      Text(switch (reply.safeToDrive) {
                        SafeToDrive.yes => l10n.safeToDriveYes,
                        SafeToDrive.caution => l10n.safeToDriveCaution,
                        SafeToDrive.no => l10n.safeToDriveNo,
                      }, style: label),
                      const SizedBox(height: 8),
                      Text(
                        l10n.assistantDisclaimer,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.slate,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (reply.needsWorkshop) _NearbyWorkshops(open: open),
          ],
        ),
      ),
    );
  }
}

class _SeverityRow extends StatelessWidget {
  const _SeverityRow({required this.severity});
  final Severity severity;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (dot, text) = switch (severity) {
      Severity.low => (AppColors.onTimeDot, l10n.severityLow),
      Severity.medium => (AppColors.soonDot, l10n.severityMedium),
      Severity.high => (AppColors.overdueDot, l10n.severityHigh),
      Severity.emergency => (AppColors.overdueDot, l10n.severityEmergency),
    };
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          '${l10n.assistantSeverity} $text',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _Thinking extends StatelessWidget {
  const _Thinking();

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.skyLight,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 10),
            Text(
              AppLocalizations.of(context).assistantThinking,
              style: const TextStyle(fontSize: 13.5, color: AppColors.slate),
            ),
          ],
        ),
      ),
    ),
  );
}

class _FailureNote extends StatelessWidget {
  const _FailureNote({required this.failure, this.onRetry});
  final AssistantFailure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = switch (failure) {
      AssistantFailure.noInternet => l10n.assistantNoInternet,
      AssistantFailure.dailyLimit => l10n.assistantDailyLimit(
        AssistantScreen.dailyLimit,
      ),
      AssistantFailure.cannotAnswer => l10n.assistantCannotAnswer,
      AssistantFailure.generic => l10n.assistantError,
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.noticeBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.noticeBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text,
              style: const TextStyle(fontSize: 14, color: AppColors.navy),
            ),
            if (failure == AssistantFailure.noInternet) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                ),
                onPressed: () => context.push(Routes.emergency),
                icon: const Icon(Icons.warning_amber_rounded),
                label: Text(l10n.assistantEmergency),
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: 4),
              TextButton(
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: onRetry,
                child: Text(l10n.retry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.enabled,
    required this.onSend,
  });
  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canSend = enabled && controller.text.trim().isNotEmpty;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.sky)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 4,
              maxLength: AssistantRepository.maxMessageLength,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => canSend ? onSend() : null,
              decoration: InputDecoration(
                hintText: l10n.assistantHint,
                counterText: '',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: AppColors.skyMuted),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: AppColors.skyMuted),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            tooltip: l10n.assistantSend,
            onPressed: canSend ? onSend : null,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              minimumSize: const Size(48, 48),
            ),
            // The arrow follows the reading direction.
            icon: const Icon(Icons.send),
          ),
        ],
      ),
    );
  }
}

/// FR-25: "Nearby workshops" inside the chat. The button opens a Google Maps
/// search near the user's location (approved 8 Dec).
class _NearbyWorkshops extends StatelessWidget {
  const _NearbyWorkshops({required this.open});
  final UrlOpener open;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.royal, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.nearbyWorkshopsTitle,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.nearbyWorkshopsBody,
            style: const TextStyle(fontSize: 12.5, color: AppColors.slate),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () => openWorkshopSearch(context, open),
            icon: const Icon(Icons.map_outlined),
            label: Text(l10n.openWorkshopsInMaps),
          ),
        ],
      ),
    );
  }
}
