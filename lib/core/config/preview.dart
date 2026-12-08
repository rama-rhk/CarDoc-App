import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:supabase_flutter/supabase_flutter.dart' show AuthState, Session;

import '../../features/assistant/assistant_providers.dart';
import '../../features/assistant/assistant_reply.dart';
import '../../features/assistant/assistant_repository.dart';
import '../../features/auth/auth_providers.dart';
import '../../features/auth/auth_repository.dart';
import '../../features/cars/car.dart';
import '../../features/cars/cars_providers.dart';
import '../../features/cars/cars_repository.dart';
import '../../features/maintenance/maintenance_providers.dart';
import '../../features/maintenance/maintenance_record.dart';
import '../../features/maintenance/maintenance_repository.dart';
import '../../features/reminders/reminder_summary.dart';
import '../../features/reminders/reminders_providers.dart';
import '../../features/reminders/reminders_repository.dart';

/// DEVELOPMENT ONLY: preview the app without signing in.
///   flutter run --dart-define-from-file=.env --dart-define=PREVIEW=true
/// Skips sign-in and shows sample data kept in memory. Also used by the
/// public web demo (GitHub Pages). Always false in Android profile and
/// release builds, so it never reaches the APK or the store.
const bool kPreview = bool.fromEnvironment('PREVIEW') && (kDebugMode || kIsWeb);

final List<Override> previewOverrides = [
  authRepositoryProvider.overrideWithValue(_PreviewAuthRepository()),
  carsRepositoryProvider.overrideWithValue(_PreviewCarsRepository()),
  remindersRepositoryProvider.overrideWithValue(_PreviewRemindersRepository()),
  maintenanceRepositoryProvider.overrideWithValue(
    _PreviewMaintenanceRepository(),
  ),
  // Canned replies: no Claude call, nothing counted.
  assistantRepositoryProvider.overrideWithValue(_PreviewAssistantRepository()),
];

/// A pretend account: the name and language change in memory only.
class _PreviewAuthRepository implements AuthRepository {
  var _name = 'سارة';
  var _language = 'ar';

  @override
  Session? get currentSession => null;

  @override
  Stream<AuthState> get authChanges => const Stream.empty();

  @override
  String? get email => 'preview@cardoc.app';

  @override
  Future<String?> fetchFullName() async => _name;

  @override
  Future<void> updateFullName(String name) async => _name = name;

  @override
  Future<String?> fetchLanguage() async => _language;

  @override
  Future<void> updateLanguage(String code) async => _language = code;

  @override
  Future<void> sendCode({
    required String email,
    String? fullName,
    required String language,
  }) async {}

  @override
  Future<void> verifyCode({
    required String email,
    required String code,
  }) async {}

  @override
  Future<void> signOut() async {}

  @override
  Future<void> deleteAccount() async {}
}

/// In-memory cars: nothing is sent to Supabase.
class _PreviewCarsRepository implements CarsRepository {
  final _cars = <Car>[
    const Car(
      id: 'preview-car',
      make: 'كيا',
      model: 'K5',
      year: 2019,
      plateNumber: 'أ ب ج 1234',
      odometerKm: 142000,
      relationship: CarRelationship.owner,
      color: CarColor.white,
      bodyType: BodyType.sedanMid,
    ),
    const Car(
      id: 'preview-car-2',
      make: 'هيونداي',
      model: 'توسان',
      year: 2022,
      odometerKm: 38000,
      relationship: CarRelationship.family,
      color: CarColor.grey,
      bodyType: BodyType.suvMid,
    ),
  ];
  String? _activeId = 'preview-car';

  @override
  Future<Car?> fetchActiveCar() async =>
      _cars.where((c) => c.id == _activeId).firstOrNull;

  @override
  Future<List<Car>> fetchCars() async => List.of(_cars);

  @override
  Future<void> setActiveCar(String carId) async => _activeId = carId;

  @override
  Future<Car> addCar(NewCar c) async {
    final car = _fromNew('preview-${DateTime.now().millisecondsSinceEpoch}', c);
    _cars.add(car);
    _activeId ??= car.id;
    return car;
  }

  @override
  Future<void> updateCar(String carId, NewCar c) async {
    final i = _cars.indexWhere((x) => x.id == carId);
    if (i >= 0) _cars[i] = _fromNew(carId, c);
  }

  @override
  Future<void> deleteCar(String carId) async {
    _cars.removeWhere((c) => c.id == carId);
    if (_activeId == carId) _activeId = _cars.firstOrNull?.id;
  }

  @override
  Future<void> updateOdometer(String carId, int km) async {
    final i = _cars.indexWhere((x) => x.id == carId);
    if (i < 0) return;
    final c = _cars[i];
    _cars[i] = Car(
      id: c.id,
      make: c.make,
      model: c.model,
      year: c.year,
      plateNumber: c.plateNumber,
      odometerKm: km,
      ownerName: c.ownerName,
      relationship: c.relationship,
      registrationExpiry: c.registrationExpiry,
      color: c.color,
      bodyType: c.bodyType,
    );
  }

  static Car _fromNew(String id, NewCar c) => Car(
    id: id,
    make: c.make,
    model: c.model,
    year: c.year,
    plateNumber: c.plateNumber,
    odometerKm: c.odometerKm,
    ownerName: c.ownerName,
    relationship: c.relationship,
    registrationExpiry: c.registrationExpiry,
    color: c.color,
    bodyType: c.bodyType,
  );
}

/// In-memory reminders. Notifications are still scheduled on the device.
class _PreviewRemindersRepository implements RemindersRepository {
  _PreviewRemindersRepository() {
    final now = DateTime.now();
    DateTime inDays(int d) => DateTime(now.year, now.month, now.day + d);
    _items.addAll([
      Reminder(
        id: 'r1',
        carId: 'preview-car',
        type: ReminderType.maintenance,
        dueDate: inDays(5),
        carName: 'كيا K5',
      ),
      Reminder(
        id: 'r2',
        carId: 'preview-car',
        type: ReminderType.inspection,
        dueDate: inDays(20),
        carName: 'كيا K5',
      ),
      Reminder(
        id: 'r3',
        carId: 'preview-car',
        type: ReminderType.insurance,
        dueDate: inDays(120),
        carName: 'كيا K5',
      ),
    ]);
  }

  final _items = <Reminder>[];
  var _next = 100;

  @override
  Future<List<Reminder>> fetchForCar(String carId) async => _sorted(
    _items.where(
      (r) => r.carId == carId || r.type == ReminderType.drivingLicense,
    ),
  );

  @override
  Future<List<Reminder>> fetchAllOpen() async => _sorted(_items);

  @override
  Future<bool> hasLicense() async =>
      _items.any((r) => r.type == ReminderType.drivingLicense);

  @override
  Future<void> save(Reminder r) => saveAll([r]);

  @override
  Future<void> saveAll(List<Reminder> reminders) async {
    for (final r in reminders) {
      final license = r.type == ReminderType.drivingLicense;
      _items.removeWhere(
        (x) =>
            (r.id != null && x.id == r.id) ||
            (license && x.type == ReminderType.drivingLicense),
      );
      _items.add(
        Reminder(
          id: r.id ?? 'r${_next++}',
          carId: license ? null : r.carId,
          type: r.type,
          dueDate: r.dueDate,
          notifyDaysBefore: r.notifyDaysBefore,
          carName: license ? null : 'كيا K5',
        ),
      );
    }
  }

  @override
  Future<void> markDone(String id) async =>
      _items.removeWhere((r) => r.id == id);

  @override
  Future<void> delete(String id) async => _items.removeWhere((r) => r.id == id);

  static List<Reminder> _sorted(Iterable<Reminder> rs) =>
      rs.toList()..sort((a, b) => a.dueDate.compareTo(b.dueDate));
}

/// In-memory maintenance log.
class _PreviewMaintenanceRepository implements MaintenanceRepository {
  final _items = <MaintenanceRecord>[
    MaintenanceRecord(
      id: 'm1',
      carId: 'preview-car',
      type: MaintenanceType.oilChange,
      serviceDate: DateTime.now().subtract(const Duration(days: 40)),
      odometerKm: 137000,
      notes: 'زيت 5W-30 مع الفلتر',
    ),
    MaintenanceRecord(
      id: 'm2',
      carId: 'preview-car',
      type: MaintenanceType.tires,
      serviceDate: DateTime.now().subtract(const Duration(days: 200)),
      odometerKm: 125500,
    ),
  ];
  var _next = 100;

  @override
  Future<List<MaintenanceRecord>> fetchForCar(String carId) async =>
      MaintenanceRecord.newestFirst(_items.where((r) => r.carId == carId));

  @override
  Future<void> save(MaintenanceRecord r) async {
    _items.removeWhere((x) => r.id != null && x.id == r.id);
    _items.add(
      MaintenanceRecord(
        id: r.id ?? 'm${_next++}',
        carId: r.carId,
        type: r.type,
        serviceDate: r.serviceDate,
        odometerKm: r.odometerKm,
        notes: r.notes,
      ),
    );
  }

  @override
  Future<void> delete(String id) async => _items.removeWhere((r) => r.id == id);
}

/// Canned replies picked by keyword, so the chat can be tried without Claude.
class _PreviewAssistantRepository implements AssistantRepository {
  @override
  Future<AssistantReply> send({
    required String carId,
    required String message,
    required List<ChatTurn> history,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final m = message.toLowerCase();
    final arabic = RegExp(r'[؀-ۿ]').hasMatch(message);
    bool has(List<String> words) => words.any(m.contains);

    if (has(['حرار', 'تسخن', 'temperature', 'overheat'])) {
      return arabic
          ? const AssistantReply(
              reply:
                  'ارتفاع مؤشر الحرارة يعني أن المحرك أسخن من الطبيعي. '
                  'الاستمرار في القيادة قد يضر المحرك. '
                  'لا يوجد في سجل السيارة فحص لسائل التبريد.',
              possibleCauses: ['نقص سائل التبريد', 'عطل في مروحة الرديتر'],
              severity: Severity.emergency,
              nextStep:
                  'التوقف في مكان آمن وإطفاء المحرك، وعدم فتح غطاء الرديتر وهو حار.',
              needsWorkshop: true,
              safeToDrive: SafeToDrive.no,
            )
          : const AssistantReply(
              reply:
                  'A high temperature gauge means the engine is hotter than '
                  'normal. Driving on may damage it.',
              possibleCauses: ['Low coolant', 'Radiator fan fault'],
              severity: Severity.emergency,
              nextStep:
                  'Stop in a safe place, turn off the engine, and do not open '
                  'the radiator cap while it is hot.',
              needsWorkshop: true,
              safeToDrive: SafeToDrive.no,
            );
    }
    if (has(['زيت', 'oil'])) {
      return arabic
          ? const AssistantReply(
              reply:
                  'آخر تغيير زيت مسجّل كان قبل 40 يوماً عند 137,000 كم، '
                  'والممشى الآن 142,000 كم. أغلب السيارات تحتاج التغيير كل '
                  '5,000 إلى 10,000 كم حسب نوع الزيت.',
              severity: Severity.low,
              nextStep:
                  'مراجعة دليل السيارة لمعرفة المسافة المناسبة، وإضافة تذكير صيانة.',
              safeToDrive: SafeToDrive.yes,
            )
          : const AssistantReply(
              reply:
                  'The last recorded oil change was 40 days ago at 137,000 km, '
                  'and the car is now at 142,000 km. Most cars need one every '
                  '5,000 to 10,000 km depending on the oil.',
              severity: Severity.low,
              nextStep:
                  "Check the car's manual for the interval and add a "
                  'maintenance reminder.',
              safeToDrive: SafeToDrive.yes,
            );
    }
    if (has(['فرامل', 'صرير', 'brake', 'squeak'])) {
      return AssistantReply(
        reply: arabic
            ? 'الصرير عند الفرامل غالباً علامة على تآكل الفحمات. '
                  'لا يوجد في سجل السيارة تغيير للفرامل.'
            : 'A squeak when braking is often a sign of worn brake pads.',
        possibleCauses: arabic
            ? const ['تآكل فحمات الفرامل', 'غبار أو صدأ على الأقراص']
            : const ['Worn brake pads', 'Dust or rust on the discs'],
        severity: Severity.high,
        nextStep: arabic
            ? 'فحص الفرامل في ورشة خلال الأيام القادمة.'
            : 'Have the brakes checked at a workshop in the next few days.',
        needsWorkshop: true,
      );
    }
    return AssistantReply(
      reply: arabic
          ? 'هذه معاينة بردود جاهزة. المساعد الحقيقي يعمل بعد ربط مفتاح Claude.'
          : 'This is a preview with ready-made replies. The real assistant '
                'works once the Claude key is set.',
      severity: Severity.low,
      safeToDrive: SafeToDrive.yes,
    );
  }
}
