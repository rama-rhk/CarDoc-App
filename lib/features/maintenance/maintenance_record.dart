/// One entry of the maintenance log (screen 7, FR-14, FR-15).
library;

/// Maintenance types (approved 8 Dec). Stored as [db] in the free-text
/// `type` column and shown in the interface language.
enum MaintenanceType {
  oilChange('oil_change'),
  tires('tires'),
  brakes('brakes'),
  battery('battery'),
  ac('ac'),
  periodicService('periodic_service'),
  other('other');

  const MaintenanceType(this.db);
  final String db;

  /// Unknown values (none today) are shown as "Other".
  static MaintenanceType fromDb(String? v) =>
      values.where((t) => t.db == v).firstOrNull ?? MaintenanceType.other;
}

class MaintenanceRecord {
  const MaintenanceRecord({
    this.id,
    required this.carId,
    required this.type,
    required this.serviceDate,
    this.odometerKm,
    this.notes,
  });

  /// Null for a record not saved yet.
  final String? id;
  final String carId;
  final MaintenanceType type;
  final DateTime serviceDate;
  final int? odometerKm;
  final String? notes;

  static const notesMaxLength = 300;

  static MaintenanceRecord? fromJson(Map<String, dynamic> j) {
    final date = DateTime.tryParse(j['service_date'] as String? ?? '');
    final carId = j['car_id'] as String?;
    if (date == null || carId == null) return null;
    final notes = (j['notes'] as String?)?.trim();
    return MaintenanceRecord(
      id: j['id'] as String?,
      carId: carId,
      type: MaintenanceType.fromDb(j['type'] as String?),
      serviceDate: date,
      odometerKm: j['odometer_km'] as int?,
      notes: notes == null || notes.isEmpty ? null : notes,
    );
  }

  /// Newest first (FR-15).
  static List<MaintenanceRecord> newestFirst(
    Iterable<MaintenanceRecord> records,
  ) => records.toList()..sort((a, b) => b.serviceDate.compareTo(a.serviceDate));
}
