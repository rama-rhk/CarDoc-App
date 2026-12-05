import '../../core/l10n/app_localizations.dart';
import 'auth_repository.dart';

extension AuthFailureMessage on AuthFailure {
  String message(AppLocalizations l10n) => switch (this) {
        AuthFailure.wrongCode => l10n.errorWrongCode,
        AuthFailure.tooManyRequests => l10n.errorTooManyRequests,
        AuthFailure.noInternet => l10n.errorNoInternet,
        AuthFailure.generic => l10n.errorGeneric,
      };
}

/// Turns Arabic-Indic digits (٠-٩, ۰-۹) into 0-9, so codes typed on an
/// Arabic keyboard still work.
String toLatinDigits(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    if (rune >= 0x0660 && rune <= 0x0669) {
      buffer.writeCharCode(0x30 + rune - 0x0660);
    } else if (rune >= 0x06F0 && rune <= 0x06F9) {
      buffer.writeCharCode(0x30 + rune - 0x06F0);
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}
