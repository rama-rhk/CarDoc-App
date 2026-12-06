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
  String get scanComingSoon =>
      'Reading the Istimara from a photo comes in the next update. Details can be entered manually for now.';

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
  String get activeCar => 'Active car';

  @override
  String get addAnotherCar => 'Add another car';
}
