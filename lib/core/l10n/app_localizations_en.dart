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
  String homeHello(String name) {
    return 'Hi $name';
  }

  @override
  String get homeQuestion => 'How\'s the car today?';

  @override
  String get signOut => 'Sign out';

  @override
  String get addCarTitle => 'Add a car';

  @override
  String get addCarIntro =>
      'With a photo of the Istimara, the assistant reads the car details and fills in the fields.';

  @override
  String get istimaraFrame => 'Istimara inside the frame';

  @override
  String get istimaraTip =>
      'A clear, straight photo gives a more accurate reading';

  @override
  String get scanIstimara => 'Photograph the Istimara';

  @override
  String get orDivider => 'or';

  @override
  String get manualEntry => 'Enter details manually';

  @override
  String get privacyNote =>
      'The Istimara photo and ID numbers are never stored. The photo is deleted right after reading.';

  @override
  String get scanSourceTitle => 'Add the Istimara photo';

  @override
  String get scanFromCamera => 'Take a photo';

  @override
  String get scanFromGallery => 'Choose from gallery';

  @override
  String get readingIstimara => 'Reading the Istimara…';

  @override
  String get readUnclearTitle => 'The photo isn\'t clear';

  @override
  String get readUnclearBody =>
      'Try good lighting, with the whole card inside the frame.';

  @override
  String get readWrongDocTitle => 'This isn\'t an Istimara';

  @override
  String get readWrongDocBody =>
      'A photo of the front of the vehicle registration card is needed.';

  @override
  String get readLimitTitle => 'Today\'s reads are used up';

  @override
  String get readLimitBody =>
      'The limit is 5 reads a day; reading is back tomorrow. Manual entry is available now.';

  @override
  String get readNoInternetTitle => 'No connection';

  @override
  String get readFailedTitle => 'Couldn\'t read the card';

  @override
  String get readFailedBody =>
      'Something went wrong while reading. Please try again shortly.';

  @override
  String get retryScan => 'Try again';

  @override
  String get reviewTitle => 'Car details';

  @override
  String get reviewIntro => 'Any field can be edited before saving.';

  @override
  String get makeLabel => 'Make';

  @override
  String get makeHint => 'e.g. Toyota';

  @override
  String get modelLabel => 'Model';

  @override
  String get modelHint => 'e.g. Camry';

  @override
  String get yearLabel => 'Year';

  @override
  String get plateLabel => 'Plate number';

  @override
  String get plateHint => 'e.g. ABC 1234';

  @override
  String get odometerLabel => 'Odometer (km)';

  @override
  String get odometerHint => 'e.g. 85000';

  @override
  String get ownerLabel => 'Owner name as on the Istimara';

  @override
  String get expiryLabel => 'Istimara expiry date';

  @override
  String get expiryHint => 'Pick a date';

  @override
  String get optionalTag => 'optional';

  @override
  String get colorLabel => 'Car colour';

  @override
  String get shapeLabel => 'Car shape';

  @override
  String get shapeWaiting =>
      'The car shapes appear after entering the make and model and picking a colour.';

  @override
  String get shapePick => 'Pick the shape closest to the car';

  @override
  String get relationshipQuestion => 'What is the relationship to this car?';

  @override
  String get relOwner => 'Registered to me';

  @override
  String get relActualUser => 'I\'m the actual user';

  @override
  String get relFamily => 'Family car';

  @override
  String get relCompany => 'Company car';

  @override
  String get saveCar => 'Save car';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get colorRequired => 'Please pick a colour';

  @override
  String get shapeRequired => 'Please pick the car shape';

  @override
  String get relationshipRequired => 'Please pick the relationship to the car';

  @override
  String get lowConfidence => 'Please double-check this value';

  @override
  String get carSaved => 'Car saved';

  @override
  String get colorWhite => 'White';

  @override
  String get colorSilver => 'Silver';

  @override
  String get colorBlack => 'Black';

  @override
  String get colorRed => 'Red';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorGrey => 'Grey';

  @override
  String get colorBeige => 'Beige';

  @override
  String get colorGreen => 'Green';

  @override
  String get bodySedanSmall => 'Small sedan';

  @override
  String get bodySedanMid => 'Mid-size sedan';

  @override
  String get bodySuvMid => 'Mid-size SUV';

  @override
  String get bodySuvLarge => 'Large SUV';

  @override
  String get bodyPickup => 'Pickup';

  @override
  String get bodyHatchback => 'Hatchback';

  @override
  String get bodyVan => 'Van';

  @override
  String get noCarTitle => 'Let\'s start by adding the car';

  @override
  String get addCar => 'Add a car';

  @override
  String get addAnotherCar => 'Add another car';

  @override
  String get navHome => 'Home';

  @override
  String get navAssistant => 'Assistant';

  @override
  String get navMaintenance => 'Maintenance';

  @override
  String get navWorkshops => 'Workshops';

  @override
  String get navSettings => 'Settings';

  @override
  String get assistantButton => 'Smart assistant';

  @override
  String get emergencyButton => 'Emergency';

  @override
  String get comingSoonTitle => 'Coming soon';

  @override
  String get comingSoonBody => 'This page is being built.';

  @override
  String get remindersLabel => 'Reminders';

  @override
  String get remindersAllGood => 'All on time ✓';

  @override
  String get reminderMaintenance => 'Maintenance';

  @override
  String get reminderRegistration => 'Registration';

  @override
  String get reminderInspection => 'Inspection';

  @override
  String get reminderInsurance => 'Insurance';

  @override
  String get reminderLicense => 'Driving license';

  @override
  String reminderDueIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count days',
      one: 'in 1 day',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String reminderOverdue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days overdue',
      one: '1 day overdue',
    );
    return '$_temp0';
  }

  @override
  String odometerValue(String km) {
    return '$km km';
  }

  @override
  String get odometerAdd => 'Add mileage';

  @override
  String get odometerUpdateTitle => 'Update mileage';

  @override
  String get odometerUpdated => 'Mileage updated';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get carImageLabel => 'Car image';

  @override
  String get emergencyTitle => 'Emergency';

  @override
  String get safetyFirst => 'Safety first';

  @override
  String get safetyStep1 => 'Stop in a safe place away from traffic';

  @override
  String get safetyStep2 => 'Turn on the hazard lights';

  @override
  String get safetyStep3 => 'Get out on the curb side if needed';

  @override
  String get safetyStep4 => 'If anyone is hurt: call an ambulance right away';

  @override
  String get emergencyNumbers => 'Emergency numbers';

  @override
  String get emAmbulance => 'Ambulance';

  @override
  String get emAmbulanceBy => 'Saudi Red Crescent Authority';

  @override
  String get emUnified => 'Unified emergency';

  @override
  String get emUnifiedBy =>
      'Riyadh, Makkah and Eastern Province · Security Operations';

  @override
  String get emTraffic => 'Traffic accidents in cities';

  @override
  String get emTrafficBy => 'General Directorate of Traffic';

  @override
  String get emHighway => 'Highways between cities';

  @override
  String get emHighwayBy => 'Roads Security';

  @override
  String get emNajm => 'Accident with an insured vehicle';

  @override
  String get emNajmBy => 'Najm for Insurance Services';

  @override
  String get najmAppButton => 'Had an accident? Najm app ↗';

  @override
  String get nearestWorkshopsButton => 'Car broke down? Nearest workshops';

  @override
  String get cannotOpenOnDevice => 'Couldn\'t open this on the device';

  @override
  String get carDatesTitle => 'Car dates';

  @override
  String get carDatesIntro =>
      'Adding dates is optional, and helps with a reminder before each one. Missing dates can be added later from the reminders screen.';

  @override
  String get dateRegistration => 'Registration expiry';

  @override
  String get dateInspection => 'Periodic inspection date';

  @override
  String get dateInsurance => 'Insurance expiry';

  @override
  String get dateMaintenance => 'Next maintenance date';

  @override
  String get dateLicense => 'Driving license expiry';

  @override
  String get maintenanceDateHelp => 'For example, the next oil change';

  @override
  String get saveDates => 'Save dates';

  @override
  String get later => 'Later';

  @override
  String get datesSaved => 'Dates saved';

  @override
  String get pickDate => 'Pick a date';

  @override
  String get clearDate => 'Clear date';

  @override
  String addReminderTitle(String type) {
    return 'Add $type date';
  }

  @override
  String editReminderTitle(String type) {
    return 'Edit $type date';
  }

  @override
  String get notifyBeforeLabel => 'Remind before';

  @override
  String get notifyBeforeHelp => 'Another reminder arrives on the day itself.';

  @override
  String get notifyBefore1 => '1 day before';

  @override
  String get notifyBefore7 => '1 week before';

  @override
  String get notifyBefore14 => '2 weeks before';

  @override
  String get notifyBefore30 => '1 month before';

  @override
  String notifyBeforeDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days before',
      one: '1 day before',
    );
    return '$_temp0';
  }

  @override
  String notifyBeforeValue(String when) {
    return 'Reminder $when';
  }

  @override
  String get notificationDueToday => 'Due today';

  @override
  String notificationDueIn(String when) {
    return 'Due $when';
  }

  @override
  String get remindersEmpty =>
      'No reminders yet. Dates can be added from the list below.';

  @override
  String get remindersMissing => 'Not recorded yet';

  @override
  String get statusOverdue => 'Overdue';

  @override
  String get statusSoon => 'Soon (within 30 days)';

  @override
  String get statusLater => 'Later';

  @override
  String get reminderSaved => 'Reminder saved';

  @override
  String get moreOptions => 'More options';

  @override
  String get edit => 'Edit';

  @override
  String get markDone => 'Mark as done';

  @override
  String get delete => 'Delete';

  @override
  String get registrationNotOwner =>
      'The registration is renewed from the owner\'s Absher account, so it\'s best to let the owner know before the date.';

  @override
  String get openAbsher => 'Open Absher';

  @override
  String get bookInspection => 'Book an inspection';

  @override
  String get findWorkshops => 'Nearest workshops';

  @override
  String get deleteReminderTitle => 'Delete this reminder?';

  @override
  String get deleteReminderBody =>
      'No more notifications will arrive for this date.';

  @override
  String get reminderMarkedDone =>
      'Done. The next date can be added under “Not recorded yet”.';

  @override
  String get reminderDeleted => 'Reminder deleted';

  @override
  String get addDate => 'Add date';

  @override
  String get notificationsOff =>
      'Notifications are off, so no reminders will arrive before the dates.';

  @override
  String get allowNotifications => 'Allow notifications';

  @override
  String get notificationsFromSettings =>
      'They can be turned on in device Settings: Apps, then CarDoc, then Notifications.';

  @override
  String get addMaintenance => 'Add record';

  @override
  String get addMaintenanceTitle => 'Add a maintenance record';

  @override
  String get editMaintenanceTitle => 'Edit maintenance record';

  @override
  String get maintenanceTypeLabel => 'Type of maintenance';

  @override
  String get maintenanceOtherHelp => 'Details can go in the notes.';

  @override
  String get maintenanceDateLabel => 'Date of maintenance';

  @override
  String get maintenanceFutureDate =>
      'This date is after today. Upcoming dates go in reminders.';

  @override
  String get maintenanceOdometerLabel => 'Mileage at the time (optional)';

  @override
  String get maintenanceNotesLabel => 'Notes (optional)';

  @override
  String get maintenanceNotesHint => 'E.g. oil type, workshop name, cost';

  @override
  String get maintenanceSaved => 'Record saved';

  @override
  String get maintenanceDeleted => 'Record deleted';

  @override
  String get maintenanceEmptyTitle => 'No maintenance records yet';

  @override
  String get maintenanceEmptyBody =>
      'Logging each service here keeps the car\'s history and helps the assistant understand its condition.';

  @override
  String get deleteMaintenanceTitle => 'Delete this record?';

  @override
  String get deleteMaintenanceBody =>
      'The record can\'t be restored after deleting.';

  @override
  String get mtOilChange => 'Oil change';

  @override
  String get mtTires => 'Tires';

  @override
  String get mtBrakes => 'Brakes';

  @override
  String get mtBattery => 'Battery';

  @override
  String get mtAc => 'A/C';

  @override
  String get mtPeriodicService => 'Full periodic service';

  @override
  String get mtOther => 'Other';

  @override
  String get completeMaintenanceTitle => 'Log the completed maintenance';

  @override
  String get maintenanceAddedToLog => 'Added to the maintenance log';

  @override
  String get nextMaintenanceTitle => 'Next maintenance date?';

  @override
  String get nextMaintenanceBody =>
      'Adding the next maintenance date means a reminder arrives before it.';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsCars => 'Cars';

  @override
  String get editNameTitle => 'Edit name';

  @override
  String get nameUpdated => 'Name updated';

  @override
  String get activeCarBadge => 'Current car';

  @override
  String activeCarChanged(String car) {
    return '$car is now the current car';
  }

  @override
  String deleteCarTitle(String car) {
    return 'Delete $car?';
  }

  @override
  String get deleteCarBody =>
      'Its maintenance records and reminders will be deleted too, and can\'t be restored.';

  @override
  String get carDeleted => 'Car deleted';

  @override
  String get editCarTitle => 'Edit car';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get carUpdated => 'Changes saved';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete the account for good?';

  @override
  String get deleteAccountBody =>
      'The account and all cars, maintenance records and reminders will be deleted, and can\'t be restored.';

  @override
  String get deleteAccountWord => 'DELETE';

  @override
  String deleteAccountType(String word) {
    return 'To confirm, type “$word”:';
  }

  @override
  String get deleteAccountConfirm => 'Delete for good';

  @override
  String get previewDisabled => 'Not available in preview mode';

  @override
  String get workshopsTitle => 'Nearest workshops';

  @override
  String get workshopsIntro =>
      'Choosing a service opens Google Maps on the nearest places to the current location.';

  @override
  String get retry => 'Try again';

  @override
  String get assistantTitle => 'Smart assistant';

  @override
  String assistantKnowsCar(String car) {
    return 'Knows the car: $car';
  }

  @override
  String get assistantIntro =>
      'Describe what is happening with the car in simple words, and the assistant explains the likely cause and the next step.';

  @override
  String get assistantSuggestionsTitle => 'Common questions';

  @override
  String get assistantSuggestion1 =>
      'The temperature gauge went up. What should I do?';

  @override
  String get assistantSuggestion2 => 'The oil warning light came on';

  @override
  String get assistantSuggestion3 => 'There is a squeak when braking';

  @override
  String get assistantSuggestion4 => 'When is the next oil change due?';

  @override
  String get assistantHint => 'Ask the assistant';

  @override
  String get assistantSend => 'Send';

  @override
  String get assistantThinking => 'The assistant is typing…';

  @override
  String get assistantCauses => 'Possible cause:';

  @override
  String get assistantSeverity => 'Severity:';

  @override
  String get severityLow => 'Low';

  @override
  String get severityMedium => 'Medium';

  @override
  String get severityHigh => 'High';

  @override
  String get severityEmergency => 'Emergency';

  @override
  String get assistantNextStep => 'Next step:';

  @override
  String get safeToDriveYes => 'Driving now: safe';

  @override
  String get safeToDriveCaution => 'Driving now: with caution';

  @override
  String get safeToDriveNo => 'Driving now: not safe';

  @override
  String get assistantDisclaimer =>
      'Preliminary diagnosis; a workshop check gives the sure answer.';

  @override
  String get assistantEmergency => 'Open the emergency page';

  @override
  String get nearbyWorkshopsTitle => 'Nearby workshops';

  @override
  String get assistantNoInternet =>
      'No internet connection, so the assistant is unavailable now. The emergency page works without it.';

  @override
  String assistantDailyLimit(int limit) {
    return 'Today\'s messages are used up ($limit messages). The chat can continue tomorrow.';
  }

  @override
  String get assistantCannotAnswer =>
      'This message couldn\'t be answered. Rewording it may help.';

  @override
  String get assistantError => 'The assistant can\'t be reached right now.';

  @override
  String get assistantNewChat => 'New chat';

  @override
  String get assistantNotSaved =>
      'The chat isn\'t saved. It is cleared when the app closes or a new chat starts.';

  @override
  String get assistantNoCar =>
      'Adding the car first helps the assistant understand its condition.';

  @override
  String get workshopsNote =>
      'Results and ratings come from Google Maps; CarDoc doesn\'t recommend any workshop.';

  @override
  String get workshopGeneral => 'General repair';

  @override
  String get workshopOil => 'Oil change';

  @override
  String get workshopTires => 'Tires';

  @override
  String get workshopBattery => 'Battery';

  @override
  String get workshopAc => 'Air conditioning';

  @override
  String get workshopBrakes => 'Brakes';

  @override
  String workshopOpenIn(String service) {
    return 'Open $service in Google Maps';
  }

  @override
  String get openWorkshopsInMaps => 'Show workshops in Maps';

  @override
  String get nearbyWorkshopsBody =>
      'Nearby workshops open in Google Maps, based on the current location.';
}
