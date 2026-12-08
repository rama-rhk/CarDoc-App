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

  /// No description provided for @homeHello.
  ///
  /// In ar, this message translates to:
  /// **'هلا {name}'**
  String homeHello(String name);

  /// No description provided for @homeQuestion.
  ///
  /// In ar, this message translates to:
  /// **'كيف سيارتك اليوم؟'**
  String get homeQuestion;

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

  /// No description provided for @scanSourceTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة صورة الاستمارة'**
  String get scanSourceTitle;

  /// No description provided for @scanFromCamera.
  ///
  /// In ar, this message translates to:
  /// **'التقاط صورة'**
  String get scanFromCamera;

  /// No description provided for @scanFromGallery.
  ///
  /// In ar, this message translates to:
  /// **'اختيار من المعرض'**
  String get scanFromGallery;

  /// No description provided for @readingIstimara.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ قراءة الاستمارة…'**
  String get readingIstimara;

  /// No description provided for @readUnclearTitle.
  ///
  /// In ar, this message translates to:
  /// **'الصورة غير واضحة'**
  String get readUnclearTitle;

  /// No description provided for @readUnclearBody.
  ///
  /// In ar, this message translates to:
  /// **'يُفضّل التصوير في مكان مضاء، مع ظهور الاستمارة كاملة داخل الإطار.'**
  String get readUnclearBody;

  /// No description provided for @readWrongDocTitle.
  ///
  /// In ar, this message translates to:
  /// **'الصورة ليست استمارة'**
  String get readWrongDocTitle;

  /// No description provided for @readWrongDocBody.
  ///
  /// In ar, this message translates to:
  /// **'المطلوب صورة رخصة السير (الاستمارة) من الأمام.'**
  String get readWrongDocBody;

  /// No description provided for @readLimitTitle.
  ///
  /// In ar, this message translates to:
  /// **'انتهت قراءات اليوم'**
  String get readLimitTitle;

  /// No description provided for @readLimitBody.
  ///
  /// In ar, this message translates to:
  /// **'الحد 5 قراءات في اليوم، وتعود القراءة غداً. الإدخال اليدوي متاح الآن.'**
  String get readLimitBody;

  /// No description provided for @readNoInternetTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال'**
  String get readNoInternetTitle;

  /// No description provided for @readFailedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت القراءة'**
  String get readFailedTitle;

  /// No description provided for @readFailedBody.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ أثناء القراءة. المحاولة مرة أخرى ممكنة بعد قليل.'**
  String get readFailedBody;

  /// No description provided for @retryScan.
  ///
  /// In ar, this message translates to:
  /// **'إعادة التصوير'**
  String get retryScan;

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

  /// No description provided for @addAnotherCar.
  ///
  /// In ar, this message translates to:
  /// **'إضافة سيارة أخرى'**
  String get addAnotherCar;

  /// No description provided for @navHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get navHome;

  /// No description provided for @navAssistant.
  ///
  /// In ar, this message translates to:
  /// **'المساعد'**
  String get navAssistant;

  /// No description provided for @navMaintenance.
  ///
  /// In ar, this message translates to:
  /// **'الصيانة'**
  String get navMaintenance;

  /// No description provided for @navWorkshops.
  ///
  /// In ar, this message translates to:
  /// **'الورش'**
  String get navWorkshops;

  /// No description provided for @navSettings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get navSettings;

  /// No description provided for @assistantButton.
  ///
  /// In ar, this message translates to:
  /// **'المساعد الذكي'**
  String get assistantButton;

  /// No description provided for @emergencyButton.
  ///
  /// In ar, this message translates to:
  /// **'طوارئ'**
  String get emergencyButton;

  /// No description provided for @comingSoonTitle.
  ///
  /// In ar, this message translates to:
  /// **'قريباً'**
  String get comingSoonTitle;

  /// No description provided for @comingSoonBody.
  ///
  /// In ar, this message translates to:
  /// **'هذه الصفحة قيد البناء.'**
  String get comingSoonBody;

  /// No description provided for @remindersLabel.
  ///
  /// In ar, this message translates to:
  /// **'التذكيرات'**
  String get remindersLabel;

  /// No description provided for @remindersAllGood.
  ///
  /// In ar, this message translates to:
  /// **'كلها بوقتها ✓'**
  String get remindersAllGood;

  /// No description provided for @reminderMaintenance.
  ///
  /// In ar, this message translates to:
  /// **'الصيانة'**
  String get reminderMaintenance;

  /// No description provided for @reminderRegistration.
  ///
  /// In ar, this message translates to:
  /// **'الاستمارة'**
  String get reminderRegistration;

  /// No description provided for @reminderInspection.
  ///
  /// In ar, this message translates to:
  /// **'الفحص الدوري'**
  String get reminderInspection;

  /// No description provided for @reminderInsurance.
  ///
  /// In ar, this message translates to:
  /// **'التأمين'**
  String get reminderInsurance;

  /// No description provided for @reminderLicense.
  ///
  /// In ar, this message translates to:
  /// **'رخصة القيادة'**
  String get reminderLicense;

  /// No description provided for @reminderDueIn.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{اليوم} =1{بعد يوم} =2{بعد يومين} few{بعد {count} أيام} many{بعد {count} يوماً} other{بعد {count} يوم}}'**
  String reminderDueIn(int count);

  /// No description provided for @reminderOverdue.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{متأخر يوماً} =2{متأخر يومين} few{متأخر {count} أيام} many{متأخر {count} يوماً} other{متأخر {count} يوم}}'**
  String reminderOverdue(int count);

  /// No description provided for @odometerValue.
  ///
  /// In ar, this message translates to:
  /// **'{km} كم'**
  String odometerValue(String km);

  /// No description provided for @odometerAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة الممشى'**
  String get odometerAdd;

  /// No description provided for @odometerUpdateTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحديث الممشى'**
  String get odometerUpdateTitle;

  /// No description provided for @odometerUpdated.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث الممشى'**
  String get odometerUpdated;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @carImageLabel.
  ///
  /// In ar, this message translates to:
  /// **'صورة السيارة'**
  String get carImageLabel;

  /// No description provided for @emergencyTitle.
  ///
  /// In ar, this message translates to:
  /// **'الطوارئ'**
  String get emergencyTitle;

  /// No description provided for @safetyFirst.
  ///
  /// In ar, this message translates to:
  /// **'السلامة أولاً'**
  String get safetyFirst;

  /// No description provided for @safetyStep1.
  ///
  /// In ar, this message translates to:
  /// **'التوقف في مكان آمن بعيد عن الطريق'**
  String get safetyStep1;

  /// No description provided for @safetyStep2.
  ///
  /// In ar, this message translates to:
  /// **'تشغيل إشارات الطوارئ'**
  String get safetyStep2;

  /// No description provided for @safetyStep3.
  ///
  /// In ar, this message translates to:
  /// **'النزول من جهة الرصيف عند الحاجة'**
  String get safetyStep3;

  /// No description provided for @safetyStep4.
  ///
  /// In ar, this message translates to:
  /// **'عند وجود إصابات: الاتصال بالإسعاف فوراً'**
  String get safetyStep4;

  /// No description provided for @emergencyNumbers.
  ///
  /// In ar, this message translates to:
  /// **'أرقام الطوارئ'**
  String get emergencyNumbers;

  /// No description provided for @emAmbulance.
  ///
  /// In ar, this message translates to:
  /// **'الإسعاف'**
  String get emAmbulance;

  /// No description provided for @emAmbulanceBy.
  ///
  /// In ar, this message translates to:
  /// **'هيئة الهلال الأحمر السعودي'**
  String get emAmbulanceBy;

  /// No description provided for @emUnified.
  ///
  /// In ar, this message translates to:
  /// **'الطوارئ الموحّد'**
  String get emUnified;

  /// No description provided for @emUnifiedBy.
  ///
  /// In ar, this message translates to:
  /// **'الرياض ومكة المكرمة والشرقية · العمليات الأمنية'**
  String get emUnifiedBy;

  /// No description provided for @emTraffic.
  ///
  /// In ar, this message translates to:
  /// **'حوادث المرور داخل المدن'**
  String get emTraffic;

  /// No description provided for @emTrafficBy.
  ///
  /// In ar, this message translates to:
  /// **'الإدارة العامة للمرور'**
  String get emTrafficBy;

  /// No description provided for @emHighway.
  ///
  /// In ar, this message translates to:
  /// **'الطرق السريعة بين المدن'**
  String get emHighway;

  /// No description provided for @emHighwayBy.
  ///
  /// In ar, this message translates to:
  /// **'أمن الطرق'**
  String get emHighwayBy;

  /// No description provided for @emNajm.
  ///
  /// In ar, this message translates to:
  /// **'حادث لمركبة مؤمّنة'**
  String get emNajm;

  /// No description provided for @emNajmBy.
  ///
  /// In ar, this message translates to:
  /// **'نجم لخدمات التأمين'**
  String get emNajmBy;

  /// No description provided for @najmAppButton.
  ///
  /// In ar, this message translates to:
  /// **'صار حادث؟ تطبيق نجم ↗'**
  String get najmAppButton;

  /// No description provided for @nearestWorkshopsButton.
  ///
  /// In ar, this message translates to:
  /// **'تعطلت السيارة؟ أقرب الورش'**
  String get nearestWorkshopsButton;

  /// No description provided for @cannotOpenOnDevice.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الفتح على هذا الجهاز'**
  String get cannotOpenOnDevice;

  /// No description provided for @carDatesTitle.
  ///
  /// In ar, this message translates to:
  /// **'مواعيد السيارة'**
  String get carDatesTitle;

  /// No description provided for @carDatesIntro.
  ///
  /// In ar, this message translates to:
  /// **'إضافة التواريخ اختيارية، وتساعد على التذكير قبل كل موعد. يمكن إضافة الناقص لاحقاً من شاشة التذكيرات.'**
  String get carDatesIntro;

  /// No description provided for @dateRegistration.
  ///
  /// In ar, this message translates to:
  /// **'انتهاء الاستمارة'**
  String get dateRegistration;

  /// No description provided for @dateInspection.
  ///
  /// In ar, this message translates to:
  /// **'موعد الفحص الدوري'**
  String get dateInspection;

  /// No description provided for @dateInsurance.
  ///
  /// In ar, this message translates to:
  /// **'انتهاء التأمين'**
  String get dateInsurance;

  /// No description provided for @dateMaintenance.
  ///
  /// In ar, this message translates to:
  /// **'موعد الصيانة القادمة'**
  String get dateMaintenance;

  /// No description provided for @dateLicense.
  ///
  /// In ar, this message translates to:
  /// **'انتهاء رخصة القيادة'**
  String get dateLicense;

  /// No description provided for @maintenanceDateHelp.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً موعد تغيير الزيت القادم'**
  String get maintenanceDateHelp;

  /// No description provided for @saveDates.
  ///
  /// In ar, this message translates to:
  /// **'حفظ المواعيد'**
  String get saveDates;

  /// No description provided for @later.
  ///
  /// In ar, this message translates to:
  /// **'لاحقاً'**
  String get later;

  /// No description provided for @datesSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ المواعيد'**
  String get datesSaved;

  /// No description provided for @pickDate.
  ///
  /// In ar, this message translates to:
  /// **'اختيار التاريخ'**
  String get pickDate;

  /// No description provided for @clearDate.
  ///
  /// In ar, this message translates to:
  /// **'مسح التاريخ'**
  String get clearDate;

  /// No description provided for @addReminderTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة موعد {type}'**
  String addReminderTitle(String type);

  /// No description provided for @editReminderTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل موعد {type}'**
  String editReminderTitle(String type);

  /// No description provided for @notifyBeforeLabel.
  ///
  /// In ar, this message translates to:
  /// **'التنبيه قبل الموعد'**
  String get notifyBeforeLabel;

  /// No description provided for @notifyBeforeHelp.
  ///
  /// In ar, this message translates to:
  /// **'ويصل تنبيه آخر في يوم الموعد نفسه.'**
  String get notifyBeforeHelp;

  /// No description provided for @notifyBefore1.
  ///
  /// In ar, this message translates to:
  /// **'قبل يوم'**
  String get notifyBefore1;

  /// No description provided for @notifyBefore7.
  ///
  /// In ar, this message translates to:
  /// **'قبل أسبوع'**
  String get notifyBefore7;

  /// No description provided for @notifyBefore14.
  ///
  /// In ar, this message translates to:
  /// **'قبل أسبوعين'**
  String get notifyBefore14;

  /// No description provided for @notifyBefore30.
  ///
  /// In ar, this message translates to:
  /// **'قبل شهر'**
  String get notifyBefore30;

  /// No description provided for @notifyBeforeDays.
  ///
  /// In ar, this message translates to:
  /// **'{days, plural, =1{قبل يوم} =2{قبل يومين} few{قبل {days} أيام} many{قبل {days} يوماً} other{قبل {days} يوم}}'**
  String notifyBeforeDays(int days);

  /// No description provided for @notifyBeforeValue.
  ///
  /// In ar, this message translates to:
  /// **'التنبيه {when}'**
  String notifyBeforeValue(String when);

  /// No description provided for @notificationDueToday.
  ///
  /// In ar, this message translates to:
  /// **'الموعد اليوم'**
  String get notificationDueToday;

  /// No description provided for @notificationDueIn.
  ///
  /// In ar, this message translates to:
  /// **'الموعد {when}'**
  String notificationDueIn(String when);

  /// No description provided for @remindersEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تذكيرات بعد. يمكن إضافة المواعيد من القائمة أدناه.'**
  String get remindersEmpty;

  /// No description provided for @remindersMissing.
  ///
  /// In ar, this message translates to:
  /// **'لم تُسجَّل بعد'**
  String get remindersMissing;

  /// No description provided for @statusOverdue.
  ///
  /// In ar, this message translates to:
  /// **'متأخرة'**
  String get statusOverdue;

  /// No description provided for @statusSoon.
  ///
  /// In ar, this message translates to:
  /// **'قريبة (خلال 30 يوماً)'**
  String get statusSoon;

  /// No description provided for @statusLater.
  ///
  /// In ar, this message translates to:
  /// **'لاحقاً'**
  String get statusLater;

  /// No description provided for @reminderSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ التذكير'**
  String get reminderSaved;

  /// No description provided for @moreOptions.
  ///
  /// In ar, this message translates to:
  /// **'خيارات أخرى'**
  String get moreOptions;

  /// No description provided for @edit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get edit;

  /// No description provided for @markDone.
  ///
  /// In ar, this message translates to:
  /// **'تحديد كمُنجَز'**
  String get markDone;

  /// No description provided for @delete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get delete;

  /// No description provided for @registrationNotOwner.
  ///
  /// In ar, this message translates to:
  /// **'تُجدَّد الاستمارة من حساب مالك السيارة في أبشر، فالأفضل تنبيه المالك قبل الموعد.'**
  String get registrationNotOwner;

  /// No description provided for @openAbsher.
  ///
  /// In ar, this message translates to:
  /// **'فتح أبشر'**
  String get openAbsher;

  /// No description provided for @bookInspection.
  ///
  /// In ar, this message translates to:
  /// **'حجز موعد الفحص'**
  String get bookInspection;

  /// No description provided for @findWorkshops.
  ///
  /// In ar, this message translates to:
  /// **'أقرب الورش'**
  String get findWorkshops;

  /// No description provided for @deleteReminderTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف التذكير؟'**
  String get deleteReminderTitle;

  /// No description provided for @deleteReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'لن تصل تنبيهات لهذا الموعد بعد الحذف.'**
  String get deleteReminderBody;

  /// No description provided for @reminderMarkedDone.
  ///
  /// In ar, this message translates to:
  /// **'تم. يمكن إضافة الموعد القادم من «لم تُسجَّل بعد».'**
  String get reminderMarkedDone;

  /// No description provided for @reminderDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف التذكير'**
  String get reminderDeleted;

  /// No description provided for @addDate.
  ///
  /// In ar, this message translates to:
  /// **'إضافة تاريخ'**
  String get addDate;

  /// No description provided for @notificationsOff.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات متوقفة، فلن تصل التنبيهات قبل المواعيد.'**
  String get notificationsOff;

  /// No description provided for @allowNotifications.
  ///
  /// In ar, this message translates to:
  /// **'السماح بالإشعارات'**
  String get allowNotifications;

  /// No description provided for @notificationsFromSettings.
  ///
  /// In ar, this message translates to:
  /// **'يمكن تفعيلها من إعدادات الجهاز: التطبيقات، ثم CarDoc، ثم الإشعارات.'**
  String get notificationsFromSettings;

  /// No description provided for @addMaintenance.
  ///
  /// In ar, this message translates to:
  /// **'إضافة سجل'**
  String get addMaintenance;

  /// No description provided for @addMaintenanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة سجل صيانة'**
  String get addMaintenanceTitle;

  /// No description provided for @editMaintenanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل سجل الصيانة'**
  String get editMaintenanceTitle;

  /// No description provided for @maintenanceTypeLabel.
  ///
  /// In ar, this message translates to:
  /// **'نوع الصيانة'**
  String get maintenanceTypeLabel;

  /// No description provided for @maintenanceOtherHelp.
  ///
  /// In ar, this message translates to:
  /// **'يمكن كتابة التفاصيل في الملاحظات.'**
  String get maintenanceOtherHelp;

  /// No description provided for @maintenanceDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الصيانة'**
  String get maintenanceDateLabel;

  /// No description provided for @maintenanceFutureDate.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ بعد اليوم. للمواعيد القادمة تُستخدم التذكيرات.'**
  String get maintenanceFutureDate;

  /// No description provided for @maintenanceOdometerLabel.
  ///
  /// In ar, this message translates to:
  /// **'الممشى وقت الصيانة (اختياري)'**
  String get maintenanceOdometerLabel;

  /// No description provided for @maintenanceNotesLabel.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات (اختياري)'**
  String get maintenanceNotesLabel;

  /// No description provided for @maintenanceNotesHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً: نوع الزيت، اسم الورشة، التكلفة'**
  String get maintenanceNotesHint;

  /// No description provided for @maintenanceSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ السجل'**
  String get maintenanceSaved;

  /// No description provided for @maintenanceDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف السجل'**
  String get maintenanceDeleted;

  /// No description provided for @maintenanceEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد سجلات صيانة بعد'**
  String get maintenanceEmptyTitle;

  /// No description provided for @maintenanceEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل كل صيانة هنا يحفظ تاريخ السيارة ويساعد المساعد على فهم حالتها.'**
  String get maintenanceEmptyBody;

  /// No description provided for @deleteMaintenanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف السجل؟'**
  String get deleteMaintenanceTitle;

  /// No description provided for @deleteMaintenanceBody.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن استرجاع السجل بعد حذفه.'**
  String get deleteMaintenanceBody;

  /// No description provided for @mtOilChange.
  ///
  /// In ar, this message translates to:
  /// **'تغيير الزيت'**
  String get mtOilChange;

  /// No description provided for @mtTires.
  ///
  /// In ar, this message translates to:
  /// **'الإطارات'**
  String get mtTires;

  /// No description provided for @mtBrakes.
  ///
  /// In ar, this message translates to:
  /// **'الفرامل'**
  String get mtBrakes;

  /// No description provided for @mtBattery.
  ///
  /// In ar, this message translates to:
  /// **'البطارية'**
  String get mtBattery;

  /// No description provided for @mtAc.
  ///
  /// In ar, this message translates to:
  /// **'المكيّف'**
  String get mtAc;

  /// No description provided for @mtPeriodicService.
  ///
  /// In ar, this message translates to:
  /// **'صيانة دورية شاملة'**
  String get mtPeriodicService;

  /// No description provided for @mtOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get mtOther;

  /// No description provided for @completeMaintenanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الصيانة المنجزة'**
  String get completeMaintenanceTitle;

  /// No description provided for @maintenanceAddedToLog.
  ///
  /// In ar, this message translates to:
  /// **'أُضيفت الصيانة إلى السجل'**
  String get maintenanceAddedToLog;

  /// No description provided for @nextMaintenanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'موعد الصيانة القادمة؟'**
  String get nextMaintenanceTitle;

  /// No description provided for @nextMaintenanceBody.
  ///
  /// In ar, this message translates to:
  /// **'إضافة موعد الصيانة القادمة تضمن وصول تذكير قبله.'**
  String get nextMaintenanceBody;

  /// No description provided for @settingsAccount.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get settingsAccount;

  /// No description provided for @settingsLanguage.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get settingsLanguage;

  /// No description provided for @settingsCars.
  ///
  /// In ar, this message translates to:
  /// **'السيارات'**
  String get settingsCars;

  /// No description provided for @editNameTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الاسم'**
  String get editNameTitle;

  /// No description provided for @nameUpdated.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث الاسم'**
  String get nameUpdated;

  /// No description provided for @activeCarBadge.
  ///
  /// In ar, this message translates to:
  /// **'السيارة الحالية'**
  String get activeCarBadge;

  /// No description provided for @activeCarChanged.
  ///
  /// In ar, this message translates to:
  /// **'صارت {car} السيارة الحالية'**
  String activeCarChanged(String car);

  /// No description provided for @deleteCarTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف {car}؟'**
  String deleteCarTitle(String car);

  /// No description provided for @deleteCarBody.
  ///
  /// In ar, this message translates to:
  /// **'ستُحذف معها سجلات الصيانة والتذكيرات الخاصة بها، ولا يمكن استرجاعها.'**
  String get deleteCarBody;

  /// No description provided for @carDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف السيارة'**
  String get carDeleted;

  /// No description provided for @editCarTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل السيارة'**
  String get editCarTitle;

  /// No description provided for @saveChanges.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التعديلات'**
  String get saveChanges;

  /// No description provided for @carUpdated.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ التعديلات'**
  String get carUpdated;

  /// No description provided for @deleteAccount.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب نهائياً؟'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In ar, this message translates to:
  /// **'سيُحذف الحساب وكل السيارات وسجلات الصيانة والتذكيرات، ولا يمكن استرجاعها.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountWord.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get deleteAccountWord;

  /// No description provided for @deleteAccountType.
  ///
  /// In ar, this message translates to:
  /// **'للتأكيد، تُكتب كلمة «{word}»:'**
  String deleteAccountType(String word);

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In ar, this message translates to:
  /// **'حذف نهائي'**
  String get deleteAccountConfirm;

  /// No description provided for @previewDisabled.
  ///
  /// In ar, this message translates to:
  /// **'غير متاح في وضع المعاينة'**
  String get previewDisabled;

  /// No description provided for @workshopsTitle.
  ///
  /// In ar, this message translates to:
  /// **'أقرب الورش'**
  String get workshopsTitle;

  /// No description provided for @workshopsIntro.
  ///
  /// In ar, this message translates to:
  /// **'اختيار نوع الخدمة يفتح خرائط Google على أقرب الأماكن حسب الموقع.'**
  String get workshopsIntro;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @assistantTitle.
  ///
  /// In ar, this message translates to:
  /// **'المساعد الذكي'**
  String get assistantTitle;

  /// No description provided for @assistantKnowsCar.
  ///
  /// In ar, this message translates to:
  /// **'يعرف سيارتك: {car}'**
  String assistantKnowsCar(String car);

  /// No description provided for @assistantIntro.
  ///
  /// In ar, this message translates to:
  /// **'يكفي وصف ما يحدث في السيارة بكلمات بسيطة، والمساعد يشرح السبب المحتمل والخطوة التالية.'**
  String get assistantIntro;

  /// No description provided for @assistantSuggestionsTitle.
  ///
  /// In ar, this message translates to:
  /// **'أسئلة شائعة'**
  String get assistantSuggestionsTitle;

  /// No description provided for @assistantSuggestion1.
  ///
  /// In ar, this message translates to:
  /// **'مؤشر الحرارة ارتفع، وش أسوي؟'**
  String get assistantSuggestion1;

  /// No description provided for @assistantSuggestion2.
  ///
  /// In ar, this message translates to:
  /// **'طلعت لمبة الزيت في الطبلون'**
  String get assistantSuggestion2;

  /// No description provided for @assistantSuggestion3.
  ///
  /// In ar, this message translates to:
  /// **'فيه صوت صرير عند الفرامل'**
  String get assistantSuggestion3;

  /// No description provided for @assistantSuggestion4.
  ///
  /// In ar, this message translates to:
  /// **'متى موعد تغيير الزيت؟'**
  String get assistantSuggestion4;

  /// No description provided for @assistantHint.
  ///
  /// In ar, this message translates to:
  /// **'سؤال للمساعد'**
  String get assistantHint;

  /// No description provided for @assistantSend.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get assistantSend;

  /// No description provided for @assistantThinking.
  ///
  /// In ar, this message translates to:
  /// **'المساعد يكتب…'**
  String get assistantThinking;

  /// No description provided for @assistantCauses.
  ///
  /// In ar, this message translates to:
  /// **'السبب المحتمل:'**
  String get assistantCauses;

  /// No description provided for @assistantSeverity.
  ///
  /// In ar, this message translates to:
  /// **'الخطورة:'**
  String get assistantSeverity;

  /// No description provided for @severityLow.
  ///
  /// In ar, this message translates to:
  /// **'منخفضة'**
  String get severityLow;

  /// No description provided for @severityMedium.
  ///
  /// In ar, this message translates to:
  /// **'متوسطة'**
  String get severityMedium;

  /// No description provided for @severityHigh.
  ///
  /// In ar, this message translates to:
  /// **'عالية'**
  String get severityHigh;

  /// No description provided for @severityEmergency.
  ///
  /// In ar, this message translates to:
  /// **'طارئة'**
  String get severityEmergency;

  /// No description provided for @assistantNextStep.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة التالية:'**
  String get assistantNextStep;

  /// No description provided for @safeToDriveYes.
  ///
  /// In ar, this message translates to:
  /// **'القيادة الآن: آمنة'**
  String get safeToDriveYes;

  /// No description provided for @safeToDriveCaution.
  ///
  /// In ar, this message translates to:
  /// **'القيادة الآن: بحذر'**
  String get safeToDriveCaution;

  /// No description provided for @safeToDriveNo.
  ///
  /// In ar, this message translates to:
  /// **'القيادة الآن: غير آمنة'**
  String get safeToDriveNo;

  /// No description provided for @assistantDisclaimer.
  ///
  /// In ar, this message translates to:
  /// **'تشخيص مبدئي، والفحص الأكيد في الورشة.'**
  String get assistantDisclaimer;

  /// No description provided for @assistantEmergency.
  ///
  /// In ar, this message translates to:
  /// **'فتح صفحة الطوارئ'**
  String get assistantEmergency;

  /// No description provided for @nearbyWorkshopsTitle.
  ///
  /// In ar, this message translates to:
  /// **'ورش قريبة منك'**
  String get nearbyWorkshopsTitle;

  /// No description provided for @assistantNoInternet.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت، فالمساعد غير متاح الآن. صفحة الطوارئ تعمل بدونه.'**
  String get assistantNoInternet;

  /// No description provided for @assistantDailyLimit.
  ///
  /// In ar, this message translates to:
  /// **'انتهت رسائل اليوم ({limit} رسالة). يمكن المتابعة غداً.'**
  String assistantDailyLimit(int limit);

  /// No description provided for @assistantCannotAnswer.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الرد على هذه الرسالة. إعادة صياغتها قد تساعد.'**
  String get assistantCannotAnswer;

  /// No description provided for @assistantError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الوصول إلى المساعد الآن.'**
  String get assistantError;

  /// No description provided for @assistantNewChat.
  ///
  /// In ar, this message translates to:
  /// **'محادثة جديدة'**
  String get assistantNewChat;

  /// No description provided for @assistantNotSaved.
  ///
  /// In ar, this message translates to:
  /// **'المحادثة لا تُحفظ، وتُحذف عند إغلاق التطبيق أو بدء محادثة جديدة.'**
  String get assistantNotSaved;

  /// No description provided for @assistantNoCar.
  ///
  /// In ar, this message translates to:
  /// **'إضافة السيارة أولاً تساعد المساعد على فهم حالتها.'**
  String get assistantNoCar;

  /// No description provided for @workshopsNote.
  ///
  /// In ar, this message translates to:
  /// **'النتائج والتقييمات من خرائط Google، وCarDoc لا يرشّح ورشة بعينها.'**
  String get workshopsNote;

  /// No description provided for @workshopGeneral.
  ///
  /// In ar, this message translates to:
  /// **'ورشة عامة'**
  String get workshopGeneral;

  /// No description provided for @workshopOil.
  ///
  /// In ar, this message translates to:
  /// **'تغيير الزيت'**
  String get workshopOil;

  /// No description provided for @workshopTires.
  ///
  /// In ar, this message translates to:
  /// **'الإطارات'**
  String get workshopTires;

  /// No description provided for @workshopBattery.
  ///
  /// In ar, this message translates to:
  /// **'البطارية'**
  String get workshopBattery;

  /// No description provided for @workshopAc.
  ///
  /// In ar, this message translates to:
  /// **'المكيّف'**
  String get workshopAc;

  /// No description provided for @workshopBrakes.
  ///
  /// In ar, this message translates to:
  /// **'الفرامل'**
  String get workshopBrakes;

  /// No description provided for @workshopOpenIn.
  ///
  /// In ar, this message translates to:
  /// **'فتح {service} في خرائط Google'**
  String workshopOpenIn(String service);

  /// No description provided for @openWorkshopsInMaps.
  ///
  /// In ar, this message translates to:
  /// **'عرض الورش في الخرائط'**
  String get openWorkshopsInMaps;

  /// No description provided for @nearbyWorkshopsBody.
  ///
  /// In ar, this message translates to:
  /// **'تُفتح الورش القريبة في خرائط Google حسب الموقع.'**
  String get nearbyWorkshopsBody;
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
