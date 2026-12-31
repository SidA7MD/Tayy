// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class L10nFr extends L10n {
  L10nFr([String locale = 'fr']) : super(locale);

  @override
  String get otherLanguage => 'العربية';

  @override
  String get retry => 'Réessayer';

  @override
  String get maintenanceTitle => 'Tayy est en maintenance';

  @override
  String get maintenanceBody =>
      'Nous améliorons le service. Revenez dans un moment.';

  @override
  String get updateTitle => 'Mettez l’application à jour';

  @override
  String get updateBody =>
      'Cette version est trop ancienne. Mettez-la à jour pour suivre vos commandes.';

  @override
  String get updateButton => 'Mettre à jour';

  @override
  String get offlineTitle => 'Pas de connexion';

  @override
  String get offlineBody => 'Vérifiez votre accès à Internet, puis réessayez.';

  @override
  String get errorTitle => 'Une erreur est survenue';

  @override
  String get errorBody => 'Réessayez dans un moment.';

  @override
  String errorReference(String traceId) {
    return 'Référence : $traceId';
  }

  @override
  String get welcomeReady => 'Bienvenue chez Tayy';
}
