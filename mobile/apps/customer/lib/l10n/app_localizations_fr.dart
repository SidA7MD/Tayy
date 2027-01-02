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
  String get maintenanceTitle => 'Thiyabi est en maintenance';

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
  String goodMorning(String name) {
    return 'Bonjour, $name';
  }

  @override
  String goodEvening(String name) {
    return 'Bonsoir, $name';
  }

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
  String get pickupCode => 'Code de collecte';

  @override
  String get step_washing => 'Lavage';

  @override
  String get priceEstimate => 'Estimation';

  @override
  String get priceFinal => 'Prix final';

  @override
  String get priceAfterCount => 'Le prix est fixé après le comptage';

  @override
  String get deliveryFee => 'Frais de livraison';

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
      'Il est trop tard pour le faire ici. Contactez le support.';

  @override
  String get error_not_found => 'Cette commande est introuvable.';

  @override
  String get tabHome => 'Accueil';

  @override
  String get tabOrders => 'Commandes';

  @override
  String get tabAccount => 'Compte';

  @override
  String get today => 'aujourd’hui';

  @override
  String get tomorrow => 'demain';

  @override
  String hourMorning(String hour) {
    return '$hour';
  }

  @override
  String hourNoon(String hour) {
    return '$hour';
  }

  @override
  String hourEvening(String hour) {
    return '$hour';
  }

  @override
  String hoursFromTo(String start, String end) {
    return 'de $start à $end';
  }

  @override
  String dayAndHours(String day, String hours) {
    return '$day, $hours';
  }

  @override
  String beforeHour(String day, String hour) {
    return '$day avant $hour';
  }

  @override
  String comingBack(String when) {
    return 'Retour $when';
  }

  @override
  String atHour(String day, String hour) {
    return '$day à $hour';
  }

  @override
  String get pickupFrom => 'Collecte à';

  @override
  String get homeTagline =>
      'Nous collectons aujourd’hui et rendons propre demain.';

  @override
  String get nextWindow => 'Prochaine collecte';

  @override
  String get prices => 'Prix';

  @override
  String get perPiece => 'par pièce';

  @override
  String get ongoing => 'En cours';

  @override
  String get ordersSubtitle => 'Tout ce que vous nous avez confié';

  @override
  String get ordersEmpty => 'Vous ne nous avez encore rien confié.';

  @override
  String get showMore => 'Afficher plus';

  @override
  String get head_booked => 'Collecte réservée';

  @override
  String get head_pickup_en_route => 'Le livreur arrive';

  @override
  String get head_collected => 'Nous avons vos vêtements';

  @override
  String get head_washing => 'Vos vêtements sont au lavage';

  @override
  String get head_ready => 'Vos vêtements sont prêts';

  @override
  String get head_out_for_delivery => 'Vos vêtements arrivent';

  @override
  String get head_delivered => 'Commande livrée';

  @override
  String get head_cancelled => 'Commande annulée';

  @override
  String get pickupCodeHint =>
      'Ne donnez ce code qu’en remettant les sacs au livreur.';

  @override
  String get step_picked_up => 'Collectée';

  @override
  String get step_counted => 'Pièces comptées';

  @override
  String get step_ready => 'Prête';

  @override
  String get step_delivered => 'Livraison';

  @override
  String get language => 'Langue';

  @override
  String get book => 'Demander une collecte';

  @override
  String stepOf(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String get goBack => 'Retour';

  @override
  String get bagsTitle => 'Combien de sacs ?';

  @override
  String get bagsSubtitle =>
      'Mettez vos vêtements dans n’importe quel sac. Nous comptons les pièces après la collecte.';

  @override
  String bagsCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sacs',
      one: 'sac',
    );
    return '$_temp0';
  }

  @override
  String oneLess(String what) {
    return 'Retirer : $what';
  }

  @override
  String oneMore(String what) {
    return 'Ajouter : $what';
  }

  @override
  String get bagsWord => 'sacs';

  @override
  String get washing => 'Le lavage';

  @override
  String get separateWhites => 'Blanc à part';

  @override
  String get lightStarch => 'Amidon léger';

  @override
  String get estimateTitle => 'Estimer le prix (facultatif)';

  @override
  String get estimateHint => 'Indiquez à peu près le nombre de pièces';

  @override
  String get estimatedAmount => 'Montant estimé';

  @override
  String get addressTitle => 'Adresse de collecte';

  @override
  String get noAddress => 'Vous n’avez pas encore d’adresse enregistrée.';

  @override
  String get driverNote => 'Note pour le livreur';

  @override
  String get useAddress => 'Choisir cette adresse';

  @override
  String get reviewTitle => 'Vérifiez votre commande';

  @override
  String get change => 'Changer';

  @override
  String get payOnReturn => 'Paiement au retour';

  @override
  String get payCash => 'En espèces';

  @override
  String get payBankily => 'Par Bankily';

  @override
  String get payTitle => 'Comment payer au retour de vos vêtements ?';

  @override
  String get finalAfterCount => 'Le montant final est fixé après le comptage.';

  @override
  String get confirmOrder => 'Confirmer la commande';

  @override
  String get bookedTitle => 'Collecte réservée';

  @override
  String orderNumber(String code) {
    return 'Commande $code';
  }

  @override
  String get pickupWord => 'Collecte';

  @override
  String get returnWord => 'Retour';

  @override
  String get bookedHint =>
      'Gardez les sacs près de la porte. Le code de collecte est sur la page de votre commande : donnez-le au livreur en lui remettant les sacs.';

  @override
  String get followOrder => 'Suivre ma commande';

  @override
  String get backHome => 'Retour à l’accueil';

  @override
  String get error_slot_full =>
      'Ce soir vient d’être complet. Vos choix sont gardés.';

  @override
  String get error_slot_closed =>
      'Les commandes de ce soir viennent de fermer. Vos choix sont gardés.';

  @override
  String get error_zone_closed =>
      'Nous ne desservons pas encore ce quartier. Choisissez une autre adresse.';

  @override
  String get error_below_minimum =>
      'Le montant est inférieur au minimum de commande.';

  @override
  String get error_too_many_open_orders =>
      'Vous avez déjà trois commandes en cours. Attendez que l’une d’elles se termine.';

  @override
  String get error_booking_closed =>
      'Les réservations sont fermées pour le moment. Réessayez plus tard.';

  @override
  String get myAddresses => 'Mes adresses';

  @override
  String get addAddress => 'Ajouter une adresse';

  @override
  String get defaultAddress => 'Par défaut';

  @override
  String get newAddress => 'Nouvelle adresse';

  @override
  String get editAddress => 'Modifier l’adresse';

  @override
  String get addressSubtitle => 'À remplir devant la porte';

  @override
  String get saveAddress => 'Enregistrer l’adresse';

  @override
  String get removeAddress => 'Supprimer l’adresse';

  @override
  String get keepAddress => 'La garder';

  @override
  String removeAddressTitle(String label) {
    return 'Supprimer « $label » ?';
  }

  @override
  String get addressHome => 'Maison';

  @override
  String get addressWork => 'Bureau';

  @override
  String get addressOther => 'Autre';

  @override
  String get addressLabel => 'Nom de l’adresse';

  @override
  String get addressLabelRequired => 'Donnez un nom à l’adresse';

  @override
  String get addressLine => 'Rue et maison';

  @override
  String get addressLineRequired => 'Décrivez où se trouve la maison';

  @override
  String get pinTitle => 'Position sur la carte';

  @override
  String get pinHint => 'Le livreur vient à ce point précis.';

  @override
  String get pinRequired => 'Indiquez d’abord votre position';

  @override
  String get pinSaved => 'Position enregistrée';

  @override
  String pinPrecise(int meters) {
    return 'À $meters m près';
  }

  @override
  String pinRough(int meters) {
    return 'Peu précise ($meters m). Sortez devant la porte et recommencez.';
  }

  @override
  String get checkOnMap => 'Vérifier sur la carte';

  @override
  String get useMyPosition => 'Utiliser ma position';

  @override
  String get usePositionAgain => 'Reprendre ma position';

  @override
  String get locating => 'Recherche de la position…';

  @override
  String get locationOff =>
      'La localisation est désactivée sur votre téléphone.';

  @override
  String get locationDenied =>
      'Il faut autoriser la position pour placer l’adresse.';

  @override
  String get locationBlocked =>
      'La position est refusée. Autorisez-la dans les réglages du téléphone.';

  @override
  String get locationNotFound =>
      'Position introuvable. Sortez devant la porte et recommencez.';

  @override
  String get openSettings => 'Ouvrir les réglages';

  @override
  String get makeDefault => 'En faire l’adresse par défaut';

  @override
  String get error_location_outside_zone =>
      'Cette position est en dehors du quartier choisi, ou dans un quartier que nous ne desservons pas encore.';

  @override
  String get error_address_in_use =>
      'Une commande en cours utilise cette adresse. Supprimez-la une fois la commande terminée.';

  @override
  String get welcomeTitle => 'Votre linge,';

  @override
  String get welcomePromise => 'sans effort.';

  @override
  String get welcomeBody =>
      'Nous prenons votre sac de linge à votre porte et le rendons propre le lendemain.';

  @override
  String get start => 'Commencer';

  @override
  String get haveAccount => 'J’ai un compte';

  @override
  String get welcomeBack => 'Bon retour';

  @override
  String get signInBody => 'Connectez-vous avec votre numéro de téléphone.';

  @override
  String get sendCode => 'Recevoir le code';

  @override
  String get newToThiyabi => 'Nouveau chez Thiyabi ?';

  @override
  String get signUpBody =>
      'Trois informations, et votre première commande est prête.';

  @override
  String get createMyAccount => 'Créer mon compte';

  @override
  String get chooseDistrict => 'Choisir un quartier';

  @override
  String get payWithBankily => 'Payer avec Bankily';

  @override
  String get payNow => 'Payer';

  @override
  String payAmount(String amount) {
    return 'Payer $amount';
  }

  @override
  String get toPay => 'À payer';

  @override
  String get payHow =>
      'Créez un code de paiement dans l’application Bankily, puis écrivez-le ici avec votre numéro Bankily.';

  @override
  String get bankilyPhone => 'Votre numéro Bankily';

  @override
  String get bankilyCode => 'Code de paiement';

  @override
  String get bankilyCodeWrong => 'De 4 à 8 chiffres';

  @override
  String get bankilyCodeSafe =>
      'Ce code sert une seule fois. Nous ne le gardons pas.';

  @override
  String get waitingTitle => 'Bankily répond';

  @override
  String get waitingBody =>
      'Cela peut prendre 20 secondes. Gardez cette page ouverte.';

  @override
  String get unclearTitle => 'Vérification en cours';

  @override
  String get unclearBody =>
      'Bankily n’a pas encore confirmé. Ne payez pas une deuxième fois : nous continuons à vérifier, même si vous fermez cette page.';

  @override
  String get paidTitle => 'C’est payé';

  @override
  String get paidBody => 'Merci. Vous n’avez rien à payer au livreur.';

  @override
  String get seeOrder => 'Voir la commande';

  @override
  String get payment_paid => 'Payé';

  @override
  String get payment_pending =>
      'Paiement en cours de vérification. Ne payez pas une deuxième fois.';

  @override
  String get payment_refunded => 'Remboursé';

  @override
  String get payment_part_refunded => 'Remboursé en partie';

  @override
  String get error_payment_refused =>
      'Bankily a refusé. Vérifiez le numéro, le code et votre solde. Rien n’a été pris.';

  @override
  String get error_bankily_unavailable =>
      'Bankily ne répond pas. Rien n’a été pris. Vous pouvez aussi payer à la livraison.';

  @override
  String get error_already_paid => 'Cette commande est déjà payée.';

  @override
  String get error_payment_pending =>
      'Un paiement est déjà en cours de vérification. Ne payez pas une deuxième fois.';

  @override
  String get error_not_final_price =>
      'Le prix n’est pas encore définitif. Réessayez un peu plus tard.';

  @override
  String get help => 'Besoin d’aide ?';

  @override
  String helpHint(String hours) {
    return 'Écrivez-nous sur WhatsApp, $hours';
  }

  @override
  String helpAbout(String code) {
    return 'Bonjour, au sujet de la commande $code :';
  }

  @override
  String get midnight => 'minuit';

  @override
  String arrivalBetween(String start, String end) {
    return 'Le livreur passe entre $start et $end';
  }

  @override
  String get fullTitle => 'Complet pour ce soir';

  @override
  String get closedTitle => 'Nous sommes fermés';

  @override
  String opensAgain(String day, String hour) {
    return 'Nous rouvrons $day à $hour.';
  }

  @override
  String get closedForNow => 'Les commandes sont fermées pour le moment.';

  @override
  String orderBefore(String day, String hour) {
    return 'Commandez $day avant $hour.';
  }
}
