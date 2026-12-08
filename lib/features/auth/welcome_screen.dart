import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/locale_provider.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import 'auth_messages.dart';
import 'auth_providers.dart';
import 'auth_repository.dart';
import 'otp_screen.dart';

/// Screen 1 (design/screens/01-Welcome.html): name + email, then send code (FR-01).
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  bool _sending = false;

  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_sending || !_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final name = _name.text.trim();
    final email = _email.text.trim().toLowerCase();
    setState(() => _sending = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .sendCode(
            email: email,
            fullName: name,
            language: ref.read(localeProvider).languageCode,
          );
      if (!mounted) return;
      context.push(
        Routes.otp,
        extra: OtpArgs(email: email, fullName: name),
      );
    } on AuthError catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.failure.message(l10n))));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const labelStyle = TextStyle(fontSize: 14, fontWeight: FontWeight.w500);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 72, 28, 40),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),
                Center(
                  child: SvgPicture.asset(
                    'assets/brand/CarDoc-logo.svg',
                    width: 84,
                    height: 84,
                    excludeFromSemantics: true,
                  ),
                ),
                const SizedBox(height: 14),
                Center(
                  child: Image.asset(
                    'assets/brand/CarDoc-wordmark.png',
                    width: 190,
                    semanticLabel: 'CarDoc',
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.appTagline,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15, color: AppColors.slate),
                ),
                const SizedBox(height: 52),
                Text(l10n.nameLabel, style: labelStyle),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _name,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                  decoration: InputDecoration(hintText: l10n.nameHint),
                  validator: (v) => (v == null || v.trim().length < 2)
                      ? l10n.nameRequired
                      : null,
                ),
                const SizedBox(height: 16),
                Text(l10n.emailLabel, style: labelStyle),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  autocorrect: false,
                  autofillHints: const [AutofillHints.email],
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(hintText: l10n.emailHint),
                  validator: (v) => _emailPattern.hasMatch((v ?? '').trim())
                      ? null
                      : l10n.emailInvalid,
                  onFieldSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _sending ? null : _submit,
                  child: _sending
                      ? const SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.white,
                          ),
                        )
                      : Text(l10n.sendCode),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.codeWillArrive,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: AppColors.slate),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
