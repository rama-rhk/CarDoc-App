// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTagline => 'Your smart car assistant';

  @override
  String get loading => 'Loading';

  @override
  String get nameLabel => 'Name';

  @override
  String get nameHint => 'Full name';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get emailInvalid => 'Email format is not valid';

  @override
  String get sendCode => 'Send verification code';

  @override
  String get codeWillArrive => 'A 6-digit code will arrive by email';

  @override
  String get back => 'Back';

  @override
  String get otpTitle => 'Verification code';

  @override
  String get otpSentTo => 'A 6-digit code was sent to';

  @override
  String otpDigitLabel(int index) {
    return 'Digit $index';
  }

  @override
  String get spamNotice =>
      'The code may land in the spam folder. If it is there, marking it as \"Not spam\" helps.';

  @override
  String get confirm => 'Confirm';

  @override
  String get resendInLabel => 'Resend code in';

  @override
  String get resendCode => 'Resend code';

  @override
  String get codeResent => 'A new code was sent';

  @override
  String get codeValidHour => 'The code is valid for one hour';

  @override
  String get errorWrongCode =>
      'The code is incorrect or has expired. A new code can be requested.';

  @override
  String get errorTooManyRequests =>
      'Too many requests in a short time. Please wait a little, then try again.';

  @override
  String get errorNoInternet =>
      'No internet connection. Please check the connection, then try again.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String homeGreeting(String name) {
    return 'Hello $name';
  }

  @override
  String get homePlaceholder => 'Home is under construction';

  @override
  String get signOut => 'Sign out';
}
