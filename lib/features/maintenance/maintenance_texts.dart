import '../../core/l10n/app_localizations.dart';
import 'maintenance_record.dart';

extension MaintenanceTypeLabel on MaintenanceType {
  String label(AppLocalizations l10n) => switch (this) {
    MaintenanceType.oilChange => l10n.mtOilChange,
    MaintenanceType.tires => l10n.mtTires,
    MaintenanceType.brakes => l10n.mtBrakes,
    MaintenanceType.battery => l10n.mtBattery,
    MaintenanceType.ac => l10n.mtAc,
    MaintenanceType.periodicService => l10n.mtPeriodicService,
    MaintenanceType.other => l10n.mtOther,
  };
}
