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
  String get appTitle => 'Tayy pour les livreurs';

  @override
  String get tagline => 'Votre tournée, adresse après adresse.';

  @override
  String get accountsFromTayy =>
      'Les comptes des livreurs sont créés par Tayy.';

  @override
  String get phone => 'Numéro de téléphone';

  @override
  String get phoneWrong =>
      'Un numéro mauritanien de 8 chiffres qui commence par 2, 3 ou 4';

  @override
  String get pin => 'Code PIN';

  @override
  String get pinWrong => 'Six chiffres';

  @override
  String get signIn => 'Se connecter';

  @override
  String get newPinTitle => 'Choisissez votre code PIN';

  @override
  String get newPinBody =>
      'Six chiffres que vous seul connaissez, à la place du code reçu.';

  @override
  String get currentPin => 'Code actuel';

  @override
  String get newPin => 'Nouveau code';

  @override
  String get repeatPin => 'Répétez le nouveau code';

  @override
  String get pinDifferent => 'Les deux codes sont différents';

  @override
  String get save => 'Enregistrer';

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
      'Cette version est trop ancienne pour continuer votre tournée.';

  @override
  String get updateButton => 'Mettre à jour';

  @override
  String get offlineTitle => 'Pas de connexion';

  @override
  String get errorTitle => 'Une erreur est survenue';

  @override
  String get errorBody => 'Réessayez dans un moment.';

  @override
  String get round => 'Tournée';

  @override
  String get remaining => 'Restants';

  @override
  String get done => 'Terminés';

  @override
  String get cashHeld => 'Espèces';

  @override
  String get onDuty => 'En service';

  @override
  String get offDuty => 'Hors service';

  @override
  String get startNext => 'Commencer l’arrêt suivant';

  @override
  String get continueStop => 'Continuer l’arrêt en cours';

  @override
  String get noStops => 'Aucun arrêt aujourd’hui. Ils apparaîtront ici.';

  @override
  String get offlineRound =>
      'Pas de connexion. Votre tournée est gardée sur le téléphone.';

  @override
  String get stuckTitle => 'Une commande demande une aide';

  @override
  String get callDispatch => 'Appeler Tayy';

  @override
  String get settled => 'C’est réglé, retirer ce message';

  @override
  String get kind_pickup => 'Collecte';

  @override
  String get kind_dropoff => 'Dépôt';

  @override
  String get kind_collect => 'Retrait';

  @override
  String get kind_delivery => 'Livraison';

  @override
  String get kind_other => 'Arrêt';

  @override
  String get stop_done => 'Fait';

  @override
  String get stop_failed => 'Échoué';

  @override
  String get stopClosedTitle => 'Cet arrêt est fermé';

  @override
  String get stopClosedBody => 'Il est terminé, ou Tayy l’a changé.';

  @override
  String get backToRound => 'Retour à la tournée';

  @override
  String get setOff => 'Partir';

  @override
  String get arrived => 'Je suis arrivé';

  @override
  String get openInMaps => 'Ouvrir dans Google Maps';

  @override
  String get callCustomer => 'Appeler le client';

  @override
  String get callLaundry => 'Appeler la laverie';

  @override
  String get pickupFirst => 'Collectez d’abord les sacs de cette commande.';

  @override
  String get collectFirst =>
      'Prenez d’abord les sacs de cette commande à la laverie.';

  @override
  String get sealTitle => 'Étiquetez et scellez les sacs';

  @override
  String get sealBody => 'Posez un sceau sur chaque sac, puis cochez-le';

  @override
  String get addBag => '+ Un autre sac';

  @override
  String get removeBag => 'Retirer ce sac';

  @override
  String get customerCode => 'Code du client';

  @override
  String get customerCodeWhy =>
      'Il prouve que les sacs viennent de leur propriétaire.';

  @override
  String get noCode => 'Pas de code ?';

  @override
  String get noCodeWhy => 'Pourquoi n’y a-t-il pas de code ?';

  @override
  String get haveCode => 'J’ai le code';

  @override
  String get noCode_no_phone => 'Le client n’a pas son téléphone';

  @override
  String get noCode_refused => 'Il refuse de le donner';

  @override
  String get noCode_other => 'Autre raison';

  @override
  String get confirmPickup => 'Confirmer la collecte';

  @override
  String get customerProblem => 'Un problème avec le client';

  @override
  String get laundryProblem => 'Un problème à la laverie';

  @override
  String get laundryConfirms => 'La laverie confirme dans son application.';

  @override
  String get confirmDropoff => 'J’ai déposé les sacs';

  @override
  String get collectTitle => 'Prenez les sacs prêts';

  @override
  String get laundryCode => 'Code de la laverie';

  @override
  String get wrongBag => 'Un sac ne correspond pas';

  @override
  String get confirmCollect => 'J’ai pris les sacs';

  @override
  String get amountDue => 'À encaisser';

  @override
  String get paid => 'Déjà payé';

  @override
  String get cash => 'Espèces';

  @override
  String get bankily => 'Bankily';

  @override
  String get bankilyReference => 'Référence du transfert';

  @override
  String get bagsGiven => 'J’ai remis les sacs au client';

  @override
  String get confirmDelivery => 'Livré';

  @override
  String get troubleTitle => 'Que se passe-t-il ?';

  @override
  String get reason_no_answer => 'Le client ne répond pas';

  @override
  String get reason_absent => 'Le client est absent';

  @override
  String get reason_refused => 'Le client refuse';

  @override
  String get reason_wrong_address => 'L’adresse est fausse';

  @override
  String get reason_bag_mismatch => 'Sac manquant, pas à nous, ou sceau cassé';

  @override
  String get reason_laundry_closed => 'La laverie est fermée';

  @override
  String get reason_other => 'Autre raison';

  @override
  String get whichOrder => 'Quelle commande ?';

  @override
  String get note => 'Note (facultatif)';

  @override
  String get photo => 'Prendre une photo (facultatif)';

  @override
  String get photoAsked => 'Prendre le sac en photo';

  @override
  String get photoTaken => '✓ Photo prête, en prendre une autre';

  @override
  String get closeStop => 'Fermer cet arrêt';

  @override
  String get next_dispatch =>
      'L’arrêt se ferme et Tayy décide de la suite. Continuez votre tournée.';

  @override
  String get next_delivery =>
      'Ramenez les sacs au bureau. Tayy fixera un autre moment.';

  @override
  String get next_laundry_closed =>
      'Gardez les sacs avec vous. Tayy choisira une autre laverie.';

  @override
  String get next_bag_mismatch =>
      'La commande est suspendue jusqu’à la réponse de Tayy. Ne prenez pas le sac douteux.';

  @override
  String get language => 'Langue';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get error_credentials_invalid => 'Numéro ou code PIN incorrect.';

  @override
  String get error_current_pin_wrong => 'Le code actuel est incorrect.';

  @override
  String get error_account_locked =>
      'Compte bloqué. Réessayez dans 15 minutes ou appelez Tayy.';

  @override
  String get error_pin_too_simple =>
      'Ce code est trop facile à deviner. Choisissez-en un autre.';

  @override
  String get error_rate_limited => 'Trop de tentatives. Attendez une minute.';

  @override
  String get error_validation_failed => 'Vérifiez ce que vous avez écrit.';

  @override
  String get error_off_duty =>
      'Passez d’abord en service, en haut de la tournée.';

  @override
  String get error_code_wrong => 'Code incorrect. Redemandez-le.';

  @override
  String get error_bags_mismatch =>
      'Ce ne sont pas les sacs de cette commande.';

  @override
  String get error_amount_mismatch =>
      'Le montant a changé. Vérifiez-le, puis confirmez.';

  @override
  String get error_reference_used =>
      'Cette référence a déjà payé une autre commande.';

  @override
  String get error_changed =>
      'Cette commande a changé. Appelez Tayy avant de continuer.';

  @override
  String get error_offline => 'Pas de connexion internet.';

  @override
  String beforeHour(String hour) {
    return 'avant $hour';
  }

  @override
  String hoursBetween(String from, String to) {
    return '$from – $to';
  }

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
  String dueAt(String day, String hour) {
    return 'À rendre $day avant $hour';
  }

  @override
  String stuckOrder(String code) {
    return 'La commande $code est bloquée';
  }

  @override
  String version(String number) {
    return 'Version $number';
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
  String leaveBags(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sacs à déposer',
      one: '$count sac à déposer',
    );
    return '$_temp0';
  }

  @override
  String unsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions pas encore envoyées',
      one: '$count action pas encore envoyée',
    );
    return '$_temp0';
  }

  @override
  String signOutLater(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Attendez l’envoi de $count actions avant de sortir.',
      one: 'Attendez l’envoi de $count action avant de sortir.',
    );
    return '$_temp0';
  }

  @override
  String noAnswerRule(int calls) {
    return '« Ne répond pas » s’ouvre 10 minutes après l’arrivée et après 2 appels. Vos appels : $calls';
  }

  @override
  String get tabRound => 'Tournée';

  @override
  String get tabHelp => 'Mode d’emploi';

  @override
  String get tabProfile => 'Mon profil';

  @override
  String get now => 'À faire maintenant';

  @override
  String get later => 'Ensuite';

  @override
  String get finished => 'Terminés';

  @override
  String get thenTitle => 'Destination suivante';

  @override
  String get stepLeave => 'Départ';

  @override
  String get stepArrive => 'Arrivée';

  @override
  String get stepBags => 'Sacs';

  @override
  String get tapLeave => 'Touchez « Partir » quand vous prenez la route.';

  @override
  String get tapArrived => 'Touchez « Je suis arrivé » devant la porte.';

  @override
  String get askCode => 'Demandez le code au client';

  @override
  String get missingPickup => 'Cochez tous les sacs et écrivez le code.';

  @override
  String get takeMoney => 'Encaissez le montant';

  @override
  String get nothingToTake => 'Ne demandez rien, c’est déjà payé';

  @override
  String get giveBags => 'Remettez les sacs';

  @override
  String get missingDelivery => 'Cochez « J’ai remis les sacs au client ».';

  @override
  String get missingReference => 'Écrivez d’abord la référence du transfert.';

  @override
  String get tickLeft => 'Cochez chaque sac que vous laissez';

  @override
  String get missingDropoff => 'Cochez tous les sacs de la commande.';

  @override
  String get tickTaken => 'Cochez chaque sac que vous prenez';

  @override
  String get askLaundryCode => 'Demandez le code à la laverie';

  @override
  String get missingCollect =>
      'Cochez les sacs et écrivez le code de la laverie.';

  @override
  String get helpTitle => 'Votre journée en 5 étapes';

  @override
  String get help1 => 'Passez en service';

  @override
  String get help1Body =>
      'Touchez le bouton en haut de la tournée : il devient vert.';

  @override
  String get help2 => 'Prenez les sacs chez le client';

  @override
  String get help2Body =>
      'Scellez chaque sac, puis demandez au client son code à 4 chiffres.';

  @override
  String get help3 => 'Déposez les sacs à la laverie';

  @override
  String get help3Body => 'Son nom et son adresse sont dans l’arrêt suivant.';

  @override
  String get help4 => 'Prenez les sacs propres';

  @override
  String get help4Body => 'La laverie vous donne un autre code à 4 chiffres.';

  @override
  String get help5 => 'Livrez et encaissez';

  @override
  String get help5Body =>
      'Le montant s’affiche en grand. Si c’est déjà payé, ne demandez rien.';

  @override
  String get helpOffline =>
      'Pas d’internet ? Continuez. Le téléphone envoie tout au retour du réseau.';

  @override
  String get vehicle => 'Véhicule';

  @override
  String get duty => 'Service';

  @override
  String laundryNamed(String name) {
    return 'laverie $name';
  }

  @override
  String task_pickup(String name) {
    return 'Prendre les sacs chez $name';
  }

  @override
  String task_dropoff(String name) {
    return 'Déposer les sacs à la $name';
  }

  @override
  String task_collect(String name) {
    return 'Prendre les sacs propres à la $name';
  }

  @override
  String task_delivery(String name) {
    return 'Livrer les sacs à $name';
  }

  @override
  String thenTo(String name) {
    return 'Ensuite : $name';
  }

  @override
  String cashOf(String held, String limit) {
    return '$held sur $limit au maximum';
  }
}
