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
  String homeHello(String name) {
    return 'هلا $name';
  }

  @override
  String get homeQuestion => 'كيف سيارتك اليوم؟';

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
  String get scanSourceTitle => 'إضافة صورة الاستمارة';

  @override
  String get scanFromCamera => 'التقاط صورة';

  @override
  String get scanFromGallery => 'اختيار من المعرض';

  @override
  String get readingIstimara => 'جارٍ قراءة الاستمارة…';

  @override
  String get readUnclearTitle => 'الصورة غير واضحة';

  @override
  String get readUnclearBody =>
      'يُفضّل التصوير في مكان مضاء، مع ظهور الاستمارة كاملة داخل الإطار.';

  @override
  String get readWrongDocTitle => 'الصورة ليست استمارة';

  @override
  String get readWrongDocBody =>
      'المطلوب صورة رخصة السير (الاستمارة) من الأمام.';

  @override
  String get readLimitTitle => 'انتهت قراءات اليوم';

  @override
  String get readLimitBody =>
      'الحد 5 قراءات في اليوم، وتعود القراءة غداً. الإدخال اليدوي متاح الآن.';

  @override
  String get readNoInternetTitle => 'لا يوجد اتصال';

  @override
  String get readFailedTitle => 'تعذّرت القراءة';

  @override
  String get readFailedBody =>
      'حدث خطأ أثناء القراءة. المحاولة مرة أخرى ممكنة بعد قليل.';

  @override
  String get retryScan => 'إعادة التصوير';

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
  String get addAnotherCar => 'إضافة سيارة أخرى';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navAssistant => 'المساعد';

  @override
  String get navMaintenance => 'الصيانة';

  @override
  String get navWorkshops => 'الورش';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get assistantButton => 'المساعد الذكي';

  @override
  String get emergencyButton => 'طوارئ';

  @override
  String get comingSoonTitle => 'قريباً';

  @override
  String get comingSoonBody => 'هذه الصفحة قيد البناء.';

  @override
  String get remindersLabel => 'التذكيرات';

  @override
  String get remindersAllGood => 'كلها بوقتها ✓';

  @override
  String get reminderMaintenance => 'الصيانة';

  @override
  String get reminderRegistration => 'الاستمارة';

  @override
  String get reminderInspection => 'الفحص الدوري';

  @override
  String get reminderInsurance => 'التأمين';

  @override
  String get reminderLicense => 'رخصة القيادة';

  @override
  String reminderDueIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بعد $count يوم',
      many: 'بعد $count يوماً',
      few: 'بعد $count أيام',
      two: 'بعد يومين',
      one: 'بعد يوم',
      zero: 'اليوم',
    );
    return '$_temp0';
  }

  @override
  String reminderOverdue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'متأخر $count يوم',
      many: 'متأخر $count يوماً',
      few: 'متأخر $count أيام',
      two: 'متأخر يومين',
      one: 'متأخر يوماً',
    );
    return '$_temp0';
  }

  @override
  String odometerValue(String km) {
    return '$km كم';
  }

  @override
  String get odometerAdd => 'إضافة الممشى';

  @override
  String get odometerUpdateTitle => 'تحديث الممشى';

  @override
  String get odometerUpdated => 'تم تحديث الممشى';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get carImageLabel => 'صورة السيارة';

  @override
  String get emergencyTitle => 'الطوارئ';

  @override
  String get safetyFirst => 'السلامة أولاً';

  @override
  String get safetyStep1 => 'التوقف في مكان آمن بعيد عن الطريق';

  @override
  String get safetyStep2 => 'تشغيل إشارات الطوارئ';

  @override
  String get safetyStep3 => 'النزول من جهة الرصيف عند الحاجة';

  @override
  String get safetyStep4 => 'عند وجود إصابات: الاتصال بالإسعاف فوراً';

  @override
  String get emergencyNumbers => 'أرقام الطوارئ';

  @override
  String get emAmbulance => 'الإسعاف';

  @override
  String get emAmbulanceBy => 'هيئة الهلال الأحمر السعودي';

  @override
  String get emUnified => 'الطوارئ الموحّد';

  @override
  String get emUnifiedBy => 'الرياض ومكة المكرمة والشرقية · العمليات الأمنية';

  @override
  String get emTraffic => 'حوادث المرور داخل المدن';

  @override
  String get emTrafficBy => 'الإدارة العامة للمرور';

  @override
  String get emHighway => 'الطرق السريعة بين المدن';

  @override
  String get emHighwayBy => 'أمن الطرق';

  @override
  String get emNajm => 'حادث لمركبة مؤمّنة';

  @override
  String get emNajmBy => 'نجم لخدمات التأمين';

  @override
  String get najmAppButton => 'صار حادث؟ تطبيق نجم ↗';

  @override
  String get nearestWorkshopsButton => 'تعطلت السيارة؟ أقرب الورش';

  @override
  String get cannotOpenOnDevice => 'تعذّر الفتح على هذا الجهاز';

  @override
  String get carDatesTitle => 'مواعيد السيارة';

  @override
  String get carDatesIntro =>
      'إضافة التواريخ اختيارية، وتساعد على التذكير قبل كل موعد. يمكن إضافة الناقص لاحقاً من شاشة التذكيرات.';

  @override
  String get dateRegistration => 'انتهاء الاستمارة';

  @override
  String get dateInspection => 'موعد الفحص الدوري';

  @override
  String get dateInsurance => 'انتهاء التأمين';

  @override
  String get dateMaintenance => 'موعد الصيانة القادمة';

  @override
  String get dateLicense => 'انتهاء رخصة القيادة';

  @override
  String get maintenanceDateHelp => 'مثلاً موعد تغيير الزيت القادم';

  @override
  String get saveDates => 'حفظ المواعيد';

  @override
  String get later => 'لاحقاً';

  @override
  String get datesSaved => 'تم حفظ المواعيد';

  @override
  String get pickDate => 'اختيار التاريخ';

  @override
  String get clearDate => 'مسح التاريخ';

  @override
  String addReminderTitle(String type) {
    return 'إضافة موعد $type';
  }

  @override
  String editReminderTitle(String type) {
    return 'تعديل موعد $type';
  }

  @override
  String get notifyBeforeLabel => 'التنبيه قبل الموعد';

  @override
  String get notifyBeforeHelp => 'ويصل تنبيه آخر في يوم الموعد نفسه.';

  @override
  String get notifyBefore1 => 'قبل يوم';

  @override
  String get notifyBefore7 => 'قبل أسبوع';

  @override
  String get notifyBefore14 => 'قبل أسبوعين';

  @override
  String get notifyBefore30 => 'قبل شهر';

  @override
  String notifyBeforeDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'قبل $days يوم',
      many: 'قبل $days يوماً',
      few: 'قبل $days أيام',
      two: 'قبل يومين',
      one: 'قبل يوم',
    );
    return '$_temp0';
  }

  @override
  String notifyBeforeValue(String when) {
    return 'التنبيه $when';
  }

  @override
  String get notificationDueToday => 'الموعد اليوم';

  @override
  String notificationDueIn(String when) {
    return 'الموعد $when';
  }

  @override
  String get remindersEmpty =>
      'لا توجد تذكيرات بعد. يمكن إضافة المواعيد من القائمة أدناه.';

  @override
  String get remindersMissing => 'لم تُسجَّل بعد';

  @override
  String get statusOverdue => 'متأخرة';

  @override
  String get statusSoon => 'قريبة (خلال 30 يوماً)';

  @override
  String get statusLater => 'لاحقاً';

  @override
  String get reminderSaved => 'تم حفظ التذكير';

  @override
  String get moreOptions => 'خيارات أخرى';

  @override
  String get edit => 'تعديل';

  @override
  String get markDone => 'تحديد كمُنجَز';

  @override
  String get delete => 'حذف';

  @override
  String get registrationNotOwner =>
      'تُجدَّد الاستمارة من حساب مالك السيارة في أبشر، فالأفضل تنبيه المالك قبل الموعد.';

  @override
  String get openAbsher => 'فتح أبشر';

  @override
  String get bookInspection => 'حجز موعد الفحص';

  @override
  String get findWorkshops => 'أقرب الورش';

  @override
  String get deleteReminderTitle => 'حذف التذكير؟';

  @override
  String get deleteReminderBody => 'لن تصل تنبيهات لهذا الموعد بعد الحذف.';

  @override
  String get reminderMarkedDone =>
      'تم. يمكن إضافة الموعد القادم من «لم تُسجَّل بعد».';

  @override
  String get reminderDeleted => 'تم حذف التذكير';

  @override
  String get addDate => 'إضافة تاريخ';

  @override
  String get notificationsOff =>
      'الإشعارات متوقفة، فلن تصل التنبيهات قبل المواعيد.';

  @override
  String get allowNotifications => 'السماح بالإشعارات';

  @override
  String get notificationsFromSettings =>
      'يمكن تفعيلها من إعدادات الجهاز: التطبيقات، ثم CarDoc، ثم الإشعارات.';

  @override
  String get addMaintenance => 'إضافة سجل';

  @override
  String get addMaintenanceTitle => 'إضافة سجل صيانة';

  @override
  String get editMaintenanceTitle => 'تعديل سجل الصيانة';

  @override
  String get maintenanceTypeLabel => 'نوع الصيانة';

  @override
  String get maintenanceOtherHelp => 'يمكن كتابة التفاصيل في الملاحظات.';

  @override
  String get maintenanceDateLabel => 'تاريخ الصيانة';

  @override
  String get maintenanceFutureDate =>
      'التاريخ بعد اليوم. للمواعيد القادمة تُستخدم التذكيرات.';

  @override
  String get maintenanceOdometerLabel => 'الممشى وقت الصيانة (اختياري)';

  @override
  String get maintenanceNotesLabel => 'ملاحظات (اختياري)';

  @override
  String get maintenanceNotesHint => 'مثلاً: نوع الزيت، اسم الورشة، التكلفة';

  @override
  String get maintenanceSaved => 'تم حفظ السجل';

  @override
  String get maintenanceDeleted => 'تم حذف السجل';

  @override
  String get maintenanceEmptyTitle => 'لا توجد سجلات صيانة بعد';

  @override
  String get maintenanceEmptyBody =>
      'تسجيل كل صيانة هنا يحفظ تاريخ السيارة ويساعد المساعد على فهم حالتها.';

  @override
  String get deleteMaintenanceTitle => 'حذف السجل؟';

  @override
  String get deleteMaintenanceBody => 'لا يمكن استرجاع السجل بعد حذفه.';

  @override
  String get mtOilChange => 'تغيير الزيت';

  @override
  String get mtTires => 'الإطارات';

  @override
  String get mtBrakes => 'الفرامل';

  @override
  String get mtBattery => 'البطارية';

  @override
  String get mtAc => 'المكيّف';

  @override
  String get mtPeriodicService => 'صيانة دورية شاملة';

  @override
  String get mtOther => 'أخرى';

  @override
  String get completeMaintenanceTitle => 'تسجيل الصيانة المنجزة';

  @override
  String get maintenanceAddedToLog => 'أُضيفت الصيانة إلى السجل';

  @override
  String get nextMaintenanceTitle => 'موعد الصيانة القادمة؟';

  @override
  String get nextMaintenanceBody =>
      'إضافة موعد الصيانة القادمة تضمن وصول تذكير قبله.';

  @override
  String get settingsAccount => 'الحساب';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsCars => 'السيارات';

  @override
  String get editNameTitle => 'تعديل الاسم';

  @override
  String get nameUpdated => 'تم تحديث الاسم';

  @override
  String get activeCarBadge => 'السيارة الحالية';

  @override
  String activeCarChanged(String car) {
    return 'صارت $car السيارة الحالية';
  }

  @override
  String deleteCarTitle(String car) {
    return 'حذف $car؟';
  }

  @override
  String get deleteCarBody =>
      'ستُحذف معها سجلات الصيانة والتذكيرات الخاصة بها، ولا يمكن استرجاعها.';

  @override
  String get carDeleted => 'تم حذف السيارة';

  @override
  String get editCarTitle => 'تعديل السيارة';

  @override
  String get saveChanges => 'حفظ التعديلات';

  @override
  String get carUpdated => 'تم حفظ التعديلات';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountTitle => 'حذف الحساب نهائياً؟';

  @override
  String get deleteAccountBody =>
      'سيُحذف الحساب وكل السيارات وسجلات الصيانة والتذكيرات، ولا يمكن استرجاعها.';

  @override
  String get deleteAccountWord => 'حذف';

  @override
  String deleteAccountType(String word) {
    return 'للتأكيد، تُكتب كلمة «$word»:';
  }

  @override
  String get deleteAccountConfirm => 'حذف نهائي';

  @override
  String get previewDisabled => 'غير متاح في وضع المعاينة';

  @override
  String get workshopsTitle => 'أقرب الورش';

  @override
  String get workshopsIntro =>
      'اختيار نوع الخدمة يفتح خرائط Google على أقرب الأماكن حسب الموقع.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get assistantTitle => 'المساعد الذكي';

  @override
  String assistantKnowsCar(String car) {
    return 'يعرف سيارتك: $car';
  }

  @override
  String get assistantIntro =>
      'يكفي وصف ما يحدث في السيارة بكلمات بسيطة، والمساعد يشرح السبب المحتمل والخطوة التالية.';

  @override
  String get assistantSuggestionsTitle => 'أسئلة شائعة';

  @override
  String get assistantSuggestion1 => 'مؤشر الحرارة ارتفع، وش أسوي؟';

  @override
  String get assistantSuggestion2 => 'طلعت لمبة الزيت في الطبلون';

  @override
  String get assistantSuggestion3 => 'فيه صوت صرير عند الفرامل';

  @override
  String get assistantSuggestion4 => 'متى موعد تغيير الزيت؟';

  @override
  String get assistantHint => 'سؤال للمساعد';

  @override
  String get assistantSend => 'إرسال';

  @override
  String get assistantThinking => 'المساعد يكتب…';

  @override
  String get assistantCauses => 'السبب المحتمل:';

  @override
  String get assistantSeverity => 'الخطورة:';

  @override
  String get severityLow => 'منخفضة';

  @override
  String get severityMedium => 'متوسطة';

  @override
  String get severityHigh => 'عالية';

  @override
  String get severityEmergency => 'طارئة';

  @override
  String get assistantNextStep => 'الخطوة التالية:';

  @override
  String get safeToDriveYes => 'القيادة الآن: آمنة';

  @override
  String get safeToDriveCaution => 'القيادة الآن: بحذر';

  @override
  String get safeToDriveNo => 'القيادة الآن: غير آمنة';

  @override
  String get assistantDisclaimer => 'تشخيص مبدئي، والفحص الأكيد في الورشة.';

  @override
  String get assistantEmergency => 'فتح صفحة الطوارئ';

  @override
  String get nearbyWorkshopsTitle => 'ورش قريبة منك';

  @override
  String get assistantNoInternet =>
      'لا يوجد اتصال بالإنترنت، فالمساعد غير متاح الآن. صفحة الطوارئ تعمل بدونه.';

  @override
  String assistantDailyLimit(int limit) {
    return 'انتهت رسائل اليوم ($limit رسالة). يمكن المتابعة غداً.';
  }

  @override
  String get assistantCannotAnswer =>
      'تعذّر الرد على هذه الرسالة. إعادة صياغتها قد تساعد.';

  @override
  String get assistantError => 'تعذّر الوصول إلى المساعد الآن.';

  @override
  String get assistantNewChat => 'محادثة جديدة';

  @override
  String get assistantNotSaved =>
      'المحادثة لا تُحفظ، وتُحذف عند إغلاق التطبيق أو بدء محادثة جديدة.';

  @override
  String get assistantNoCar =>
      'إضافة السيارة أولاً تساعد المساعد على فهم حالتها.';

  @override
  String get workshopsNote =>
      'النتائج والتقييمات من خرائط Google، وCarDoc لا يرشّح ورشة بعينها.';

  @override
  String get workshopGeneral => 'ورشة عامة';

  @override
  String get workshopOil => 'تغيير الزيت';

  @override
  String get workshopTires => 'الإطارات';

  @override
  String get workshopBattery => 'البطارية';

  @override
  String get workshopAc => 'المكيّف';

  @override
  String get workshopBrakes => 'الفرامل';

  @override
  String workshopOpenIn(String service) {
    return 'فتح $service في خرائط Google';
  }

  @override
  String get openWorkshopsInMaps => 'عرض الورش في الخرائط';

  @override
  String get nearbyWorkshopsBody =>
      'تُفتح الورش القريبة في خرائط Google حسب الموقع.';
}
