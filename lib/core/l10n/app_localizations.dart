import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// Tagline under the logo on splash and welcome
  ///
  /// In ar, this message translates to:
  /// **'مساعدك الذكي لسيارتك'**
  String get appTagline;

  /// No description provided for @loading.
  ///
  /// In ar, this message translates to:
  /// **'جاري التحميل'**
  String get loading;

  /// No description provided for @nameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get nameLabel;

  /// No description provided for @nameHint.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get nameHint;

  /// No description provided for @nameRequired.
  ///
  /// In ar, this message translates to:
  /// **'الاسم مطلوب'**
  String get nameRequired;

  /// No description provided for @emailLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In ar, this message translates to:
  /// **'name@example.com'**
  String get emailHint;

  /// No description provided for @emailInvalid.
  ///
  /// In ar, this message translates to:
  /// **'صيغة البريد الإلكتروني غير صحيحة'**
  String get emailInvalid;

  /// No description provided for @sendCode.
  ///
  /// In ar, this message translates to:
  /// **'إرسال رمز التحقق'**
  String get sendCode;

  /// No description provided for @codeWillArrive.
  ///
  /// In ar, this message translates to:
  /// **'يصل رمز من 6 أرقام إلى البريد الإلكتروني'**
  String get codeWillArrive;

  /// No description provided for @back.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get back;

  /// No description provided for @otpTitle.
  ///
  /// In ar, this message translates to:
  /// **'رمز التحقق'**
  String get otpTitle;

  /// No description provided for @otpSentTo.
  ///
  /// In ar, this message translates to:
  /// **'أرسلنا رمزًا من 6 أرقام إلى'**
  String get otpSentTo;

  /// No description provided for @otpDigitLabel.
  ///
  /// In ar, this message translates to:
  /// **'الرقم {index}'**
  String otpDigitLabel(int index);

  /// No description provided for @spamNotice.
  ///
  /// In ar, this message translates to:
  /// **'قد يصل الرمز إلى مجلد البريد المزعج (Spam). عند وجوده هناك، يُفضَّل تعليمه «ليس رسالة مزعجة».'**
  String get spamNotice;

  /// No description provided for @confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get confirm;

  /// No description provided for @resendInLabel.
  ///
  /// In ar, this message translates to:
  /// **'إعادة إرسال الرمز بعد'**
  String get resendInLabel;

  /// No description provided for @resendCode.
  ///
  /// In ar, this message translates to:
  /// **'إعادة إرسال الرمز'**
  String get resendCode;

  /// No description provided for @codeResent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال رمز جديد'**
  String get codeResent;

  /// No description provided for @codeValidHour.
  ///
  /// In ar, this message translates to:
  /// **'الرمز صالح لمدة ساعة'**
  String get codeValidHour;

  /// No description provided for @errorWrongCode.
  ///
  /// In ar, this message translates to:
  /// **'الرمز غير صحيح أو انتهت صلاحيته. يمكن طلب رمز جديد.'**
  String get errorWrongCode;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In ar, this message translates to:
  /// **'طلبات كثيرة خلال وقت قصير. الرجاء الانتظار قليلًا ثم المحاولة مرة أخرى.'**
  String get errorTooManyRequests;

  /// No description provided for @errorNoInternet.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت. الرجاء التحقق من الاتصال ثم المحاولة مرة أخرى.'**
  String get errorNoInternet;

  /// No description provided for @errorGeneric.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع. الرجاء المحاولة مرة أخرى.'**
  String get errorGeneric;

  /// No description provided for @homeGreeting.
  ///
  /// In ar, this message translates to:
  /// **'مرحبًا {name}'**
  String homeGreeting(String name);

  /// No description provided for @homePlaceholder.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية قيد البناء'**
  String get homePlaceholder;

  /// No description provided for @signOut.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get signOut;

  /// No description provided for @addCarTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة سيارة'**
  String get addCarTitle;

  /// No description provided for @addCarIntro.
  ///
  /// In ar, this message translates to:
  /// **'بتصوير الاستمارة، يقرأ المساعد بيانات السيارة ويعبّئ الحقول تلقائياً.'**
  String get addCarIntro;

  /// No description provided for @istimaraFrame.
  ///
  /// In ar, this message translates to:
  /// **'الاستمارة داخل الإطار'**
  String get istimaraFrame;

  /// No description provided for @istimaraTip.
  ///
  /// In ar, this message translates to:
  /// **'صورة واضحة ومستقيمة تعطي قراءة أدق'**
  String get istimaraTip;

  /// No description provided for @scanIstimara.
  ///
  /// In ar, this message translates to:
  /// **'تصوير الاستمارة'**
  String get scanIstimara;

  /// No description provided for @orDivider.
  ///
  /// In ar, this message translates to:
  /// **'أو'**
  String get orDivider;

  /// No description provided for @manualEntry.
  ///
  /// In ar, this message translates to:
  /// **'إدخال البيانات يدوياً'**
  String get manualEntry;

  /// No description provided for @privacyNote.
  ///
  /// In ar, this message translates to:
  /// **'ما نحفظ صورة الاستمارة ولا أرقام الهوية. نحذف الصورة بعد ما نقرأ البيانات.'**
  String get privacyNote;

  /// No description provided for @scanComingSoon.
  ///
  /// In ar, this message translates to:
  /// **'قراءة الاستمارة بالتصوير متاحة في التحديث القادم. يمكن الآن إدخال البيانات يدوياً.'**
  String get scanComingSoon;

  /// No description provided for @reviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'بيانات السيارة'**
  String get reviewTitle;

  /// No description provided for @reviewIntro.
  ///
  /// In ar, this message translates to:
  /// **'يمكن تعديل أي حقل قبل الحفظ.'**
  String get reviewIntro;

  /// No description provided for @makeLabel.
  ///
  /// In ar, this message translates to:
  /// **'الماركة'**
  String get makeLabel;

  /// No description provided for @makeHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: تويوتا'**
  String get makeHint;

  /// No description provided for @modelLabel.
  ///
  /// In ar, this message translates to:
  /// **'الموديل'**
  String get modelLabel;

  /// No description provided for @modelHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: كامري'**
  String get modelHint;

  /// No description provided for @yearLabel.
  ///
  /// In ar, this message translates to:
  /// **'سنة الصنع'**
  String get yearLabel;

  /// No description provided for @plateLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم اللوحة'**
  String get plateLabel;

  /// No description provided for @plateHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: أ ب ج 1234'**
  String get plateHint;

  /// No description provided for @odometerLabel.
  ///
  /// In ar, this message translates to:
  /// **'الممشى (كم)'**
  String get odometerLabel;

  /// No description provided for @odometerHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: 85000'**
  String get odometerHint;

  /// No description provided for @ownerLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم المالك كما في الاستمارة'**
  String get ownerLabel;

  /// No description provided for @expiryLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ انتهاء الاستمارة'**
  String get expiryLabel;

  /// No description provided for @expiryHint.
  ///
  /// In ar, this message translates to:
  /// **'اختيار التاريخ'**
  String get expiryHint;

  /// No description provided for @optionalTag.
  ///
  /// In ar, this message translates to:
  /// **'اختياري'**
  String get optionalTag;

  /// No description provided for @colorLabel.
  ///
  /// In ar, this message translates to:
  /// **'لون السيارة'**
  String get colorLabel;

  /// No description provided for @shapeLabel.
  ///
  /// In ar, this message translates to:
  /// **'شكل السيارة'**
  String get shapeLabel;

  /// No description provided for @shapeWaiting.
  ///
  /// In ar, this message translates to:
  /// **'يظهر شكل السيارة بعد كتابة الماركة والموديل واختيار اللون.'**
  String get shapeWaiting;

  /// No description provided for @shapePick.
  ///
  /// In ar, this message translates to:
  /// **'اختيار الشكل الأقرب للسيارة'**
  String get shapePick;

  /// No description provided for @relationshipQuestion.
  ///
  /// In ar, this message translates to:
  /// **'ما علاقتك بهذه السيارة؟'**
  String get relationshipQuestion;

  /// No description provided for @relOwner.
  ///
  /// In ar, this message translates to:
  /// **'السيارة باسمي'**
  String get relOwner;

  /// No description provided for @relActualUser.
  ///
  /// In ar, this message translates to:
  /// **'أستخدمها فعلياً'**
  String get relActualUser;

  /// No description provided for @relFamily.
  ///
  /// In ar, this message translates to:
  /// **'سيارة العائلة'**
  String get relFamily;

  /// No description provided for @relCompany.
  ///
  /// In ar, this message translates to:
  /// **'سيارة شركة'**
  String get relCompany;

  /// No description provided for @saveCar.
  ///
  /// In ar, this message translates to:
  /// **'حفظ السيارة'**
  String get saveCar;

  /// No description provided for @fieldRequired.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get fieldRequired;

  /// No description provided for @colorRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختيار اللون مطلوب'**
  String get colorRequired;

  /// No description provided for @shapeRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختيار شكل السيارة مطلوب'**
  String get shapeRequired;

  /// No description provided for @relationshipRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختيار العلاقة بالسيارة مطلوب'**
  String get relationshipRequired;

  /// No description provided for @lowConfidence.
  ///
  /// In ar, this message translates to:
  /// **'يُرجى التأكد من هذه القيمة'**
  String get lowConfidence;

  /// No description provided for @carSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ السيارة'**
  String get carSaved;

  /// No description provided for @colorWhite.
  ///
  /// In ar, this message translates to:
  /// **'أبيض'**
  String get colorWhite;

  /// No description provided for @colorSilver.
  ///
  /// In ar, this message translates to:
  /// **'فضي'**
  String get colorSilver;

  /// No description provided for @colorBlack.
  ///
  /// In ar, this message translates to:
  /// **'أسود'**
  String get colorBlack;

  /// No description provided for @colorRed.
  ///
  /// In ar, this message translates to:
  /// **'أحمر'**
  String get colorRed;

  /// No description provided for @colorBlue.
  ///
  /// In ar, this message translates to:
  /// **'أزرق'**
  String get colorBlue;

  /// No description provided for @colorGrey.
  ///
  /// In ar, this message translates to:
  /// **'رمادي'**
  String get colorGrey;

  /// No description provided for @colorBeige.
  ///
  /// In ar, this message translates to:
  /// **'بيج'**
  String get colorBeige;

  /// No description provided for @colorGreen.
  ///
  /// In ar, this message translates to:
  /// **'أخضر'**
  String get colorGreen;

  /// No description provided for @bodySedanSmall.
  ///
  /// In ar, this message translates to:
  /// **'سيدان صغيرة'**
  String get bodySedanSmall;

  /// No description provided for @bodySedanMid.
  ///
  /// In ar, this message translates to:
  /// **'سيدان متوسطة'**
  String get bodySedanMid;

  /// No description provided for @bodySuvMid.
  ///
  /// In ar, this message translates to:
  /// **'SUV متوسطة'**
  String get bodySuvMid;

  /// No description provided for @bodySuvLarge.
  ///
  /// In ar, this message translates to:
  /// **'SUV كبيرة'**
  String get bodySuvLarge;

  /// No description provided for @bodyPickup.
  ///
  /// In ar, this message translates to:
  /// **'بيك أب'**
  String get bodyPickup;

  /// No description provided for @bodyHatchback.
  ///
  /// In ar, this message translates to:
  /// **'هاتشباك'**
  String get bodyHatchback;

  /// No description provided for @bodyVan.
  ///
  /// In ar, this message translates to:
  /// **'فان'**
  String get bodyVan;

  /// No description provided for @noCarTitle.
  ///
  /// In ar, this message translates to:
  /// **'لنبدأ بإضافة السيارة'**
  String get noCarTitle;

  /// No description provided for @addCar.
  ///
  /// In ar, this message translates to:
  /// **'إضافة سيارة'**
  String get addCar;

  /// No description provided for @activeCar.
  ///
  /// In ar, this message translates to:
  /// **'السيارة النشطة'**
  String get activeCar;

  /// No description provided for @addAnotherCar.
  ///
  /// In ar, this message translates to:
  /// **'إضافة سيارة أخرى'**
  String get addAnotherCar;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
