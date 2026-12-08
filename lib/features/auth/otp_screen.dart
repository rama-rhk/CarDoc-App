import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/locale_provider.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import 'auth_messages.dart';
import 'auth_providers.dart';
import 'auth_repository.dart';

class OtpArgs {
  const OtpArgs({required this.email, required this.fullName});
  final String email;
  final String fullName;
}

/// Screen 2 (design/screens/01b-OTP.html): 6-digit code, spam notice,
/// resend after 60 seconds, code valid for one hour (FR-02).
class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, required this.args});
  final OtpArgs args;

  static const codeLength = 6;
  static const resendSeconds = 60;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _code = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _secondsLeft = OtpScreen.resendSeconds;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startTimer();
    _code.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = OtpScreen.resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) t.cancel();
      setState(() => _secondsLeft--);
    });
  }

  String get _timeLabel {
    final m = _secondsLeft ~/ 60;
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _verify() async {
    final code = _code.text;
    if (_busy || code.length != OtpScreen.codeLength) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .verifyCode(email: widget.args.email, code: code);
      if (!mounted) return;
      ref.invalidate(fullNameProvider);
      context.go(Routes.home);
    } on AuthError catch (e) {
      if (!mounted) return;
      setState(() => _error = e.failure.message(AppLocalizations.of(context)));
      _code.clear();
      _focus.requestFocus();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    if (_busy || _secondsLeft > 0) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .sendCode(
            email: widget.args.email,
            fullName: widget.args.fullName,
            language: ref.read(localeProvider).languageCode,
          );
      if (!mounted) return;
      _code.clear();
      _startTimer();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.codeResent)));
    } on AuthError catch (e) {
      if (!mounted) return;
      setState(() => _error = e.failure.message(l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canResend = _secondsLeft <= 0;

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
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _BackButton(
                        label: l10n.back,
                        onTap: () => context.canPop()
                            ? context.pop()
                            : context.go(Routes.welcome),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      l10n.otpTitle,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text.rich(
                      TextSpan(
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.slate,
                          height: 1.7,
                        ),
                        children: [
                          TextSpan(text: '${l10n.otpSentTo} '),
                          TextSpan(
                            text: '\u2066${widget.args.email}\u2069',
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    _CodeInput(
                      controller: _code,
                      focusNode: _focus,
                      digitLabel: l10n.otpDigitLabel,
                      onCompleted: _verify,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.overdueText,
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    _SpamNotice(text: l10n.spamNotice),
                    const SizedBox(height: 22),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(54),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed:
                          (_busy || _code.text.length != OtpScreen.codeLength)
                          ? null
                          : _verify,
                      child: _busy
                          ? const SizedBox.square(
                              dimension: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.white,
                              ),
                            )
                          : Text(l10n.confirm),
                    ),
                    const SizedBox(height: 14),
                    if (canResend)
                      TextButton(
                        onPressed: _busy ? null : _resend,
                        child: Text(l10n.resendCode),
                      )
                    else
                      SizedBox(
                        height: 48,
                        child: Center(
                          child: Text.rich(
                            TextSpan(
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.slate,
                              ),
                              children: [
                                TextSpan(text: '${l10n.resendInLabel} '),
                                TextSpan(
                                  text: '\u2066$_timeLabel\u2069',
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    const Spacer(),
                    const SizedBox(height: 16),
                    Text(
                      l10n.codeValidHour,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.slate,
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

class _BackButton extends StatelessWidget {
  const _BackButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.sky),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: const SizedBox.square(
            dimension: 48,
            // Arrow follows reading direction: points right in Arabic.
            child: Icon(Icons.arrow_back, color: AppColors.navy, size: 22),
          ),
        ),
      ),
    );
  }
}

class _SpamNotice extends StatelessWidget {
  const _SpamNotice({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.noticeBg,
        border: Border.all(color: AppColors.noticeBorder),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 20, color: AppColors.soonText),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.soonText,
                height: 1.7,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Six boxes drawn over one invisible text field, so typing, deleting and
/// pasting a whole code all work. Accepts Arabic-Indic digits too.
class _CodeInput extends StatelessWidget {
  const _CodeInput({
    required this.controller,
    required this.focusNode,
    required this.digitLabel,
    required this.onCompleted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String Function(int index) digitLabel;
  final VoidCallback onCompleted;

  @override
  Widget build(BuildContext context) {
    final text = controller.text;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(OtpScreen.codeLength, (i) {
              final filled = i < text.length;
              final active =
                  focusNode.hasFocus &&
                  (i == text.length ||
                      (i == OtpScreen.codeLength - 1 &&
                          text.length == OtpScreen.codeLength));
              return Container(
                width: 48,
                height: 58,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? AppColors.inputActiveBg : AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: active ? AppColors.primary : AppColors.skyMuted,
                    width: active ? 2 : 1,
                  ),
                ),
                child: Semantics(
                  label: digitLabel(i + 1),
                  child: Text(
                    filled ? text[i] : '',
                    style: const TextStyle(
                      fontFamily: 'IBMPlexSans',
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
                  ),
                ),
              );
            }),
          ),
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                autofocus: true,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                showCursor: false,
                enableInteractiveSelection: true,
                inputFormatters: [
                  _LatinDigitsFormatter(),
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(OtpScreen.codeLength),
                ],
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  filled: false,
                  counterText: '',
                ),
                onChanged: (v) {
                  if (v.length == OtpScreen.codeLength) onCompleted();
                },
              ),
            ),
          ),
        ],
      ),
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
