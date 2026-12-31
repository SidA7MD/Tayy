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
  String get tagline => 'Votre linge collecté à votre porte, rendu demain';

  @override
  String get signIn => 'Se connecter';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get phone => 'Numéro de téléphone';

  @override
  String get phoneWrong =>
      'Un numéro mauritanien de 8 chiffres, commençant par 2, 3 ou 4';

  @override
  String get continueButton => 'Continuer';

  @override
  String get codeTitle => 'Saisissez le code';

  @override
  String codeSentWhatsApp(String phone) {
    return 'Nous avons envoyé un code par WhatsApp au $phone';
  }

  @override
  String codeSentSms(String phone) {
    return 'Nous avons envoyé un code par SMS au $phone';
  }

  @override
  String resendIn(int seconds) {
    return 'Renvoyer dans $seconds s';
  }

  @override
  String get resend => 'Renvoyer le code';

  @override
  String get fullName => 'Nom complet';

  @override
  String get nameRequired => 'Indiquez votre nom';

  @override
  String get district => 'Quartier';

  @override
  String get districtRequired => 'Choisissez votre quartier';

  @override
  String get districtSoon => 'Bientôt';

  @override
  String get acceptTerms =>
      'J’accepte les conditions et la politique de confidentialité';

  @override
  String get readTerms => 'Lire les conditions';

  @override
  String get termsRequired => 'Vous devez accepter les conditions';

  @override
  String get newPhoneSignUp =>
      'Ce numéro n’a pas encore de compte. Terminez votre inscription.';

  @override
  String hello(String name) {
    return 'Bonjour $name';
  }

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get error_otp_invalid => 'Code incorrect';

  @override
  String get error_otp_expired => 'Code expiré. Demandez-en un nouveau.';

  @override
  String get error_otp_attempts_exhausted =>
      'Trop d’essais. Demandez un nouveau code.';

  @override
  String get error_rate_limited =>
      'Trop de demandes. Réessayez dans un moment.';

  @override
  String get error_phone_blocked =>
      'Ce numéro est bloqué. Contactez le support.';

  @override
  String get error_signup_token_invalid => 'Le délai est passé. Recommencez.';

  @override
  String get error_terms_outdated =>
      'Les conditions ont changé. Rouvrez l’application.';

  @override
  String get error_validation_failed => 'Vérifiez les informations.';

  @override
  String get error_offline =>
      'Pas de connexion. Vérifiez votre accès à Internet.';
}
