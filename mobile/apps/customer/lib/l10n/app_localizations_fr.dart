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

  @override
  String get account => 'Compte';

  @override
  String goodMorning(String name) {
    return 'Bonjour, $name';
  }

  @override
  String goodEvening(String name) {
    return 'Bonsoir, $name';
  }

  @override
  String get yourOrders => 'Vos commandes en cours';

  @override
  String get nextWindow => 'Prochaine collecte possible';

  @override
  String get noWindow => 'Aucun créneau disponible pour le moment';

  @override
  String windowOn(String day, String from, String to) {
    return '$day, de $from à $to';
  }

  @override
  String get prices => 'Prix par pièce';

  @override
  String bagCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sacs',
      one: '$count sac',
    );
    return '$_temp0';
  }

  @override
  String pieceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pièces',
      one: '$count pièce',
    );
    return '$_temp0';
  }

  @override
  String get status_booked => 'Réservée';

  @override
  String get status_pickup_en_route => 'Le livreur arrive';

  @override
  String get status_collected => 'Collectée';

  @override
  String get status_washing => 'En lavage';

  @override
  String get status_ready => 'Prête';

  @override
  String get status_out_for_delivery => 'En route vers vous';

  @override
  String get status_delivered => 'Livrée';

  @override
  String get status_cancelled => 'Annulée';

  @override
  String get status_on_hold => 'Le support suit votre commande';

  @override
  String get status_unknown => 'En cours';

  @override
  String get pickup => 'Collecte';

  @override
  String returnBefore(String time, String day) {
    return 'Retour avant $time, $day';
  }

  @override
  String get pickupCode => 'Code de collecte';

  @override
  String get pickupCodeHint => 'Donnez-le au livreur une fois les sacs scellés';

  @override
  String get stages => 'Étapes';

  @override
  String get step_picked_up => 'Collecte';

  @override
  String get step_counted => 'Comptage';

  @override
  String get step_washing => 'Lavage';

  @override
  String get step_ready => 'Prête';

  @override
  String get step_delivered => 'Livraison';

  @override
  String get price => 'Prix';

  @override
  String get priceEstimate => 'Estimation';

  @override
  String get priceFinal => 'Prix final';

  @override
  String get priceAfterCount => 'Le prix est fixé après le comptage';

  @override
  String get deliveryFee => 'Frais de livraison';

  @override
  String get total => 'Total';

  @override
  String get address => 'Adresse';

  @override
  String get cancelOrder => 'Annuler la commande';

  @override
  String cancelTitle(String code) {
    return 'Pourquoi annuler $code ?';
  }

  @override
  String get cancel_changed_mind => 'J’ai changé d’avis';

  @override
  String get cancel_wrong_time => 'Le créneau ne me convient pas';

  @override
  String get cancel_wrong_address => 'L’adresse est fausse';

  @override
  String get cancel_other => 'Autre raison';

  @override
  String get keepOrder => 'Garder ma commande';

  @override
  String get error_order_locked =>
      'Il est trop tard pour annuler ici. Contactez le support.';

  @override
  String get error_not_found => 'Cette commande est introuvable.';
}
