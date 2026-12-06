import '../../core/l10n/app_localizations.dart';
import 'car.dart';

extension CarColorLabel on CarColor {
  String label(AppLocalizations l10n) => switch (this) {
        CarColor.white => l10n.colorWhite,
        CarColor.silver => l10n.colorSilver,
        CarColor.black => l10n.colorBlack,
        CarColor.red => l10n.colorRed,
        CarColor.blue => l10n.colorBlue,
        CarColor.grey => l10n.colorGrey,
        CarColor.beige => l10n.colorBeige,
        CarColor.green => l10n.colorGreen,
      };
}

/// Body type names are not shown on the shape cards; they are read by
/// screen readers only (NFR-15).
extension BodyTypeLabel on BodyType {
  String label(AppLocalizations l10n) => switch (this) {
        BodyType.sedanSmall => l10n.bodySedanSmall,
        BodyType.sedanMid => l10n.bodySedanMid,
        BodyType.suvMid => l10n.bodySuvMid,
        BodyType.suvLarge => l10n.bodySuvLarge,
        BodyType.pickup => l10n.bodyPickup,
        BodyType.hatchback => l10n.bodyHatchback,
        BodyType.van => l10n.bodyVan,
      };
}

extension CarRelationshipLabel on CarRelationship {
  String label(AppLocalizations l10n) => switch (this) {
        CarRelationship.owner => l10n.relOwner,
        CarRelationship.actualUser => l10n.relActualUser,
        CarRelationship.family => l10n.relFamily,
        CarRelationship.company => l10n.relCompany,
      };
}
