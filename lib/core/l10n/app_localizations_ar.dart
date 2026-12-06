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

  @override
  String get addCarTitle => 'إضافة سيارة';

  @override
  String get addCarIntro =>
      'بتصوير الاستمارة، يقرأ المساعد بيانات السيارة ويعبّئ الحقول تلقائياً.';

  @override
  String get istimaraFrame => 'الاستمارة داخل الإطار';

  @override
  String get istimaraTip => 'صورة واضحة ومستقيمة تعطي قراءة أدق';

  @override
  String get scanIstimara => 'تصوير الاستمارة';

  @override
  String get orDivider => 'أو';

  @override
  String get manualEntry => 'إدخال البيانات يدوياً';

  @override
  String get privacyNote =>
      'ما نحفظ صورة الاستمارة ولا أرقام الهوية. نحذف الصورة بعد ما نقرأ البيانات.';

  @override
  String get scanComingSoon =>
      'قراءة الاستمارة بالتصوير متاحة في التحديث القادم. يمكن الآن إدخال البيانات يدوياً.';

  @override
  String get reviewTitle => 'بيانات السيارة';

  @override
  String get reviewIntro => 'يمكن تعديل أي حقل قبل الحفظ.';

  @override
  String get makeLabel => 'الماركة';

  @override
  String get makeHint => 'مثال: تويوتا';

  @override
  String get modelLabel => 'الموديل';

  @override
  String get modelHint => 'مثال: كامري';

  @override
  String get yearLabel => 'سنة الصنع';

  @override
  String get plateLabel => 'رقم اللوحة';

  @override
  String get plateHint => 'مثال: أ ب ج 1234';

  @override
  String get odometerLabel => 'الممشى (كم)';

  @override
  String get odometerHint => 'مثال: 85000';

  @override
  String get ownerLabel => 'اسم المالك كما في الاستمارة';

  @override
  String get expiryLabel => 'تاريخ انتهاء الاستمارة';

  @override
  String get expiryHint => 'اختيار التاريخ';

  @override
  String get optionalTag => 'اختياري';

  @override
  String get colorLabel => 'لون السيارة';

  @override
  String get shapeLabel => 'شكل السيارة';

  @override
  String get shapeWaiting =>
      'يظهر شكل السيارة بعد كتابة الماركة والموديل واختيار اللون.';

  @override
  String get shapePick => 'اختيار الشكل الأقرب للسيارة';

  @override
  String get relationshipQuestion => 'ما علاقتك بهذه السيارة؟';

  @override
  String get relOwner => 'السيارة باسمي';

  @override
  String get relActualUser => 'أستخدمها فعلياً';

  @override
  String get relFamily => 'سيارة العائلة';

  @override
  String get relCompany => 'سيارة شركة';

  @override
  String get saveCar => 'حفظ السيارة';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String get colorRequired => 'اختيار اللون مطلوب';

  @override
  String get shapeRequired => 'اختيار شكل السيارة مطلوب';

  @override
  String get relationshipRequired => 'اختيار العلاقة بالسيارة مطلوب';

  @override
  String get lowConfidence => 'يُرجى التأكد من هذه القيمة';

  @override
  String get carSaved => 'تم حفظ السيارة';

  @override
  String get colorWhite => 'أبيض';

  @override
  String get colorSilver => 'فضي';

  @override
  String get colorBlack => 'أسود';

  @override
  String get colorRed => 'أحمر';

  @override
  String get colorBlue => 'أزرق';

  @override
  String get colorGrey => 'رمادي';

  @override
  String get colorBeige => 'بيج';

  @override
  String get colorGreen => 'أخضر';

  @override
  String get bodySedanSmall => 'سيدان صغيرة';

  @override
  String get bodySedanMid => 'سيدان متوسطة';

  @override
  String get bodySuvMid => 'SUV متوسطة';

  @override
  String get bodySuvLarge => 'SUV كبيرة';

  @override
  String get bodyPickup => 'بيك أب';

  @override
  String get bodyHatchback => 'هاتشباك';

  @override
  String get bodyVan => 'فان';

  @override
  String get noCarTitle => 'لنبدأ بإضافة السيارة';

  @override
  String get addCar => 'إضافة سيارة';

  @override
  String get activeCar => 'السيارة النشطة';

  @override
  String get addAnotherCar => 'إضافة سيارة أخرى';
}
