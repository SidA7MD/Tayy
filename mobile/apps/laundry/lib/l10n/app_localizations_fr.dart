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
  String get maintenanceTitle => 'Thiyabi est en maintenance';

  @override
  String get maintenanceBody =>
      'Nous améliorons le service. Revenez dans un moment.';

  @override
  String get updateTitle => 'Mettez l’application à jour';

  @override
  String get updateButton => 'Mettre à jour';

  @override
  String get offlineTitle => 'Pas de connexion';

  @override
  String get errorTitle => 'Une erreur est survenue';

  @override
  String get errorBody => 'Réessayez dans un moment.';

  @override
  String get language => 'Langue';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get error_credentials_invalid => 'Numéro ou code PIN incorrect.';

  @override
  String get error_current_pin_wrong => 'Le code actuel est incorrect.';

  @override
  String get error_pin_too_simple =>
      'Ce code est trop facile à deviner. Choisissez-en un autre.';

  @override
  String get error_rate_limited => 'Trop de tentatives. Attendez une minute.';

  @override
  String get error_validation_failed => 'Vérifiez ce que vous avez écrit.';

  @override
  String get error_offline => 'Pas de connexion internet.';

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
  String laundryNamed(String name) {
    return 'laverie $name';
  }

  @override
  String get appTitle => 'Thiyabi pour les laveries';

  @override
  String get tagline =>
      'Lavez ce que Thiyabi vous envoie, et dites-nous quand c’est prêt.';

  @override
  String get accountsFromThiyabi =>
      'Thiyabi crée les comptes après la signature du contrat.';

  @override
  String get updateBody =>
      'Cette version est trop ancienne. Mettez-la à jour pour continuer.';

  @override
  String get tabJobs => 'Travaux';

  @override
  String get tabLaundry => 'Laverie';

  @override
  String get today => 'aujourd’hui';

  @override
  String get tomorrow => 'demain';

  @override
  String get yesterday => 'hier';

  @override
  String readyBefore(String day, String hour) {
    return 'Prêt $day avant $hour';
  }

  @override
  String get state_incoming => 'En route';

  @override
  String get state_to_count => 'Nouveau';

  @override
  String get state_washing => 'En lavage';

  @override
  String get state_ready => 'Prêt';

  @override
  String get state_gone => 'Parti';

  @override
  String get state_hold => 'Suspendu';

  @override
  String get sectionTodo => 'À faire';

  @override
  String get sectionReady => 'En attente du livreur';

  @override
  String get sectionComing => 'En route vers vous';

  @override
  String get noJobs => 'Aucun travail pour le moment. Il apparaîtra ici.';

  @override
  String get offlineJobs =>
      'Pas de connexion. Voici les derniers travaux connus.';

  @override
  String get paused =>
      'Vous ne recevez plus de nouvelles commandes. Changez-le dans « Laverie ».';

  @override
  String get driverComes => 'le livreur vient le prendre';

  @override
  String get notCollectedYet => 'le livreur n’a pas encore pris les sacs';

  @override
  String get holdBody =>
      'Thiyabi règle un problème sur cette commande. Ne la lavez pas avant notre appel.';

  @override
  String get receive => 'J’ai reçu les sacs';

  @override
  String get receiveTitle => 'Recevoir les sacs';

  @override
  String get receiveBody => 'Cochez chaque sac reçu, avec son numéro de sceau.';

  @override
  String get tickAll => 'Cochez tous les sacs.';

  @override
  String get countTitle => 'Compter les pièces';

  @override
  String get countHint =>
      'Touchez le nombre pour l’écrire. Vous pourrez corriger pendant 15 minutes.';

  @override
  String get correctHint => 'Corrigez le nombre, puis enregistrez.';

  @override
  String howMany(String name) {
    return 'Combien : $name';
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
  String get separateWhites => 'Blanc séparé';

  @override
  String get lightStarch => 'Amidon léger';

  @override
  String get startWashing => 'Commencer le lavage';

  @override
  String get saveCount => 'Enregistrer la correction';

  @override
  String fixCountUntil(String hour) {
    return 'Corriger le nombre (jusqu’à $hour)';
  }

  @override
  String get washingDone => 'C’est prêt';

  @override
  String get readyTitle => 'Tout est prêt ?';

  @override
  String readyBody(String pieces) {
    return '$pieces lavées et remises dans leurs sacs. Le livreur viendra les prendre.';
  }

  @override
  String get readyYes => 'Oui, tout est prêt';

  @override
  String get notYet => 'Pas encore';

  @override
  String get sayCode => 'Lisez ce code au livreur';

  @override
  String get problem => 'Un problème ?';

  @override
  String get problemCall => 'Un problème ? Prévenez Thiyabi';

  @override
  String get callThiyabi => 'Appeler Thiyabi';

  @override
  String get issueTitle => 'Quel est le problème ?';

  @override
  String get issue_stain => 'Une tache avant le lavage';

  @override
  String get issue_damaged => 'Un vêtement déchiré ou abîmé';

  @override
  String get issue_wrong_bag => 'Un sac manque ou n’est pas de cette commande';

  @override
  String get issue_missing_piece => 'Une pièce manque';

  @override
  String get issue_other => 'Autre problème';

  @override
  String get wrongBagHint =>
      'Cette commande s’arrête jusqu’à la réponse de Thiyabi.';

  @override
  String get note => 'Note (facultatif)';

  @override
  String get photo => 'Prendre une photo';

  @override
  String get photoTaken => 'Photo prête, en prendre une autre';

  @override
  String get sendIssue => 'Envoyer à Thiyabi';

  @override
  String get issueSent => 'Thiyabi a reçu le problème.';

  @override
  String get jobClosedTitle => 'Cette commande a changé';

  @override
  String get jobClosedBody =>
      'Quelqu’un d’autre l’a fait, ou Thiyabi l’a changée.';

  @override
  String get backToJobs => 'Retour aux travaux';

  @override
  String get load => 'Charge de la laverie';

  @override
  String loadOf(String load) {
    return '$load pièces par jour';
  }

  @override
  String get newOrders => 'Nouvelles commandes';

  @override
  String get accept => 'J’en reçois';

  @override
  String get pause => 'En pause';

  @override
  String get pauseHint => 'En pause, vous gardez les commandes déjà envoyées.';

  @override
  String get pausedByThiyabi =>
      'Thiyabi a mis votre laverie en pause. Appelez-nous.';

  @override
  String get error_account_locked =>
      'Compte bloqué. Réessayez dans 15 minutes ou appelez Thiyabi.';

  @override
  String get error_bags_mismatch =>
      'Ce ne sont pas les sacs de cette commande.';

  @override
  String get error_count_empty => 'Comptez au moins une pièce.';

  @override
  String get error_count_locked =>
      'Les 15 minutes sont passées. Appelez Thiyabi pour corriger.';

  @override
  String get error_changed =>
      'Cette commande a changé, ou le téléphone du livreur n’a pas encore envoyé. Réessayez bientôt ou appelez Thiyabi.';

  @override
  String get tabMoney => 'Mes gains';

  @override
  String get moneySubtitle => 'Ce que vous avez gagné, ce qui est payé';

  @override
  String get moneyWaiting => 'Argent en attente';

  @override
  String nextPayout(String day) {
    return 'Prochain versement : $day';
  }

  @override
  String get historyTitle => 'Travaux terminés';

  @override
  String get historyHint => 'Chercher une commande, voir un mois';

  @override
  String get sinceLastPayout => 'Pas encore versé';

  @override
  String get nothingWaiting =>
      'Rien en attente. Chaque commande prête s’ajoute ici.';

  @override
  String get payouts => 'Versements';

  @override
  String get noPayouts =>
      'Aucun versement pour l’instant. Vous êtes payé chaque jeudi.';

  @override
  String get showMore => 'Afficher plus';

  @override
  String orderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commandes',
      one: '$count commande',
    );
    return '$_temp0';
  }

  @override
  String untilDay(String day) {
    return 'jusqu’au $day';
  }

  @override
  String referenceOf(String reference) {
    return 'Bankily $reference';
  }

  @override
  String get payoutPaid => 'Payé';

  @override
  String get payoutPrepared => 'En préparation';

  @override
  String get paymentWaiting => 'En attente';

  @override
  String get payoutTitle => 'Commandes de ce versement';

  @override
  String get findOrder => 'Numéro de commande';

  @override
  String get monthBefore => 'Mois précédent';

  @override
  String get monthAfter => 'Mois suivant';

  @override
  String get nothingFound => 'Aucune commande avec ce numéro.';

  @override
  String get nothingThatMonth => 'Aucun travail terminé ce mois-ci.';

  @override
  String get monthEarned => 'Gagné ce mois-ci';

  @override
  String get ordersWord => 'commandes';

  @override
  String get piecesWord => 'pièces';

  @override
  String get jobAmount => 'Ce travail vous rapporte';

  @override
  String get washingNow => 'En lavage maintenant';

  @override
  String get lastJobs => 'Derniers travaux terminés';

  @override
  String get pricePerPiece => 'Ce que vous gagnez par pièce';

  @override
  String get step_coming =>
      'C’est au livreur : il doit d’abord prendre les sacs chez le client, dans son application. Ils arrivent bientôt.';

  @override
  String get step_receive =>
      'Les sacs arrivent. Confirmez quand vous les avez.';

  @override
  String get step_count =>
      'Les sacs sont chez vous. Comptez les pièces : vous pourrez ensuite dire que c’est prêt.';

  @override
  String get step_wash =>
      'Lavez les pièces, puis touchez « C’est prêt ». Le code pour le livreur s’affichera.';

  @override
  String get step_ready =>
      'Le travail est fini. Lisez ce code au livreur quand il vient.';

  @override
  String get pageOfJob => 'Détails de la commande';

  @override
  String get path_taken => 'Le livreur prend les sacs chez le client';

  @override
  String get path_received => 'Vous recevez les sacs';

  @override
  String get path_counted => 'Vous comptez les pièces et voyez votre gain';

  @override
  String get path_washed => 'Vous lavez, puis touchez « C’est prêt »';

  @override
  String get path_code => 'Le code s’affiche : vous le lisez au livreur';

  @override
  String get pathTitle => 'Les étapes de cette commande';

  @override
  String newJobs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouvelles commandes',
      one: '$count nouvelle commande',
    );
    return '$_temp0';
  }

  @override
  String bagsOnTheWay(String code) {
    return '$code : le livreur a les sacs, il arrive';
  }

  @override
  String get sectionTonight => 'À finir aujourd’hui';

  @override
  String tonightBefore(String hour) {
    return 'À finir avant $hour';
  }

  @override
  String get tonightDone => 'Tout est prêt pour ce soir';

  @override
  String get tonightNothing => 'Rien à finir aujourd’hui';

  @override
  String tonightReady(String ready, String total) {
    return '$ready sur $total prêts';
  }

  @override
  String get tonightLate => 'L’heure est passée';

  @override
  String timeLeft(String time) {
    return 'Encore $time';
  }

  @override
  String hoursLeft(String hours, String minutes) {
    return '$hours h $minutes';
  }

  @override
  String minutesLeft(String minutes) {
    return '$minutes min';
  }

  @override
  String visitAt(String hour) {
    return 'Le livreur passe vers $hour.';
  }

  @override
  String visitTakes(String orders) {
    return 'Il prend : $orders';
  }

  @override
  String visitLeaves(String orders) {
    return 'Il laisse : $orders';
  }

  @override
  String get oneCode =>
      'Un seul code à lire au livreur, pour toutes ces commandes';

  @override
  String recounted(String pieces) {
    return 'J’ai recompté : $pieces';
  }

  @override
  String get tickOrders =>
      'Cochez tous les sacs d’une commande pour la confirmer.';

  @override
  String receiveAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tout recevoir : $count commandes',
      one: 'Tout recevoir : $count commande',
    );
    return '$_temp0';
  }
}
