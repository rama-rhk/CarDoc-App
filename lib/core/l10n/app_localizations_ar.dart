// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTagline => 'مساعدك الذكي لسيارتك';

  @override
  String get loading => 'جاري التحميل';

  @override
  String get nameLabel => 'الاسم';

  @override
  String get nameHint => 'الاسم الكامل';

  @override
  String get nameRequired => 'الاسم مطلوب';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get emailInvalid => 'صيغة البريد الإلكتروني غير صحيحة';

  @override
  String get sendCode => 'إرسال رمز التحقق';

  @override
  String get codeWillArrive => 'يصل رمز من 6 أرقام إلى البريد الإلكتروني';

  @override
  String get back => 'رجوع';

  @override
  String get otpTitle => 'رمز التحقق';

  @override
  String get otpSentTo => 'أرسلنا رمزًا من 6 أرقام إلى';

  @override
  String otpDigitLabel(int index) {
    return 'الرقم $index';
  }

  @override
  String get spamNotice =>
      'قد يصل الرمز إلى مجلد البريد المزعج (Spam). عند وجوده هناك، يُفضَّل تعليمه «ليس رسالة مزعجة».';

  @override
  String get confirm => 'تأكيد';

  @override
  String get resendInLabel => 'إعادة إرسال الرمز بعد';

  @override
  String get resendCode => 'إعادة إرسال الرمز';

  @override
  String get codeResent => 'تم إرسال رمز جديد';

  @override
  String get codeValidHour => 'الرمز صالح لمدة ساعة';

  @override
  String get errorWrongCode =>
      'الرمز غير صحيح أو انتهت صلاحيته. يمكن طلب رمز جديد.';

  @override
  String get errorTooManyRequests =>
      'طلبات كثيرة خلال وقت قصير. الرجاء الانتظار قليلًا ثم المحاولة مرة أخرى.';

  @override
  String get errorNoInternet =>
      'لا يوجد اتصال بالإنترنت. الرجاء التحقق من الاتصال ثم المحاولة مرة أخرى.';

  @override
  String get errorGeneric => 'حدث خطأ غير متوقع. الرجاء المحاولة مرة أخرى.';

  @override
  String homeGreeting(String name) {
    return 'مرحبًا $name';
  }

  @override
  String get homePlaceholder => 'الرئيسية قيد البناء';

  @override
  String get signOut => 'تسجيل الخروج';
}
