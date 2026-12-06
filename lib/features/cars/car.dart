import 'package:flutter/painting.dart';

/// The 8 colours that have car images in assets/cars/ (SPEC §9).
enum CarColor {
  white(Color(0xFFFFFFFF)),
  silver(Color(0xFFC3C8CF)),
  black(Color(0xFF1E2228)),
  red(Color(0xFFC62828)),
  blue(Color(0xFF1F4FC8)),
  grey(Color(0xFF7B818A)),
  beige(Color(0xFFD9C4A0)),
  green(Color(0xFF2F6E4A));

  const CarColor(this.swatch);
  final Color swatch;

  String get db => name;
  static CarColor? fromDb(String? v) =>
      values.where((c) => c.db == v).firstOrNull;
}

/// The 7 body types, based on the Saudi market (SPEC §9).
enum BodyType {
  sedanSmall('sedan_small'),
  sedanMid('sedan_mid'),
  suvMid('suv_mid'),
  suvLarge('suv_large'),
  pickup('pickup'),
  hatchback('hatchback'),
  van('van');

  const BodyType(this.db);
  final String db;

  static BodyType? fromDb(String? v) =>
      values.where((b) => b.db == v).firstOrNull;
}

/// FR-10: relationship to the car.
enum CarRelationship {
  owner('owner'),
  actualUser('actual_user'),
  family('family'),
  company('company');

  const CarRelationship(this.db);
  final String db;

  static CarRelationship fromDb(String? v) =>
      values.where((r) => r.db == v).firstOrNull ?? CarRelationship.owner;
}

/// `assets/cars/<body_type>_<color>.webp`
String carImageAsset(BodyType body, CarColor color) =>
    'assets/cars/${body.db}_${color.db}.webp';

/// A car as stored in the `cars` table.
class Car {
  const Car({
    required this.id,
    required this.make,
    required this.model,
    this.year,
    this.plateNumber,
    this.odometerKm,
    this.ownerName,
    required this.relationship,
    this.registrationExpiry,
    this.color,
    this.bodyType,
  });

  final String id;
  final String make;
  final String model;
  final int? year;
  final String? plateNumber;
  final int? odometerKm;
  final String? ownerName;
  final CarRelationship relationship;
  final DateTime? registrationExpiry;
  final CarColor? color;
  final BodyType? bodyType;

  factory Car.fromJson(Map<String, dynamic> j) => Car(
        id: j['id'] as String,
        make: j['make'] as String,
        model: j['model'] as String,
        year: j['year'] as int?,
        plateNumber: j['plate_number'] as String?,
        odometerKm: j['odometer_km'] as int?,
        ownerName: j['owner_name'] as String?,
        relationship: CarRelationship.fromDb(j['relationship'] as String?),
        registrationExpiry: j['registration_expiry'] == null
            ? null
            : DateTime.parse(j['registration_expiry'] as String),
        color: CarColor.fromDb(j['color'] as String?),
        bodyType: BodyType.fromDb(j['body_type'] as String?),
      );

  String? get imageAsset => (bodyType != null && color != null)
      ? carImageAsset(bodyType!, color!)
      : null;
}

/// The values collected on the review screen, before saving.
class NewCar {
  const NewCar({
    required this.make,
    required this.model,
    required this.year,
    this.plateNumber,
    this.odometerKm,
    this.ownerName,
    required this.relationship,
    this.registrationExpiry,
    required this.color,
    required this.bodyType,
  });

  final String make;
  final String model;
  final int year;
  final String? plateNumber;
  final int? odometerKm;
  final String? ownerName;
  final CarRelationship relationship;
  final DateTime? registrationExpiry;
  final CarColor color;
  final BodyType bodyType;

  Map<String, dynamic> toInsert(String userId) => {
        'user_id': userId,
        'make': make,
        'model': model,
        'year': year,
        'plate_number': plateNumber,
        'odometer_km': odometerKm,
        'owner_name': ownerName,
        'relationship': relationship.db,
        'registration_expiry': registrationExpiry == null
            ? null
            : '${registrationExpiry!.year.toString().padLeft(4, '0')}-'
                '${registrationExpiry!.month.toString().padLeft(2, '0')}-'
                '${registrationExpiry!.day.toString().padLeft(2, '0')}',
        'color': color.db,
        'body_type': bodyType.db,
      };
}
