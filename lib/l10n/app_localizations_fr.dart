// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get languageTitle => 'Langue';

  @override
  String get languageSystem => 'Langue du téléphone';

  @override
  String get languageNote => 'L\'application change de langue tout de suite.';

  @override
  String get today => 'Aujourd’hui';

  @override
  String get scan => 'Analyse';

  @override
  String get coach => 'Coach';

  @override
  String get progress => 'Progrès';

  @override
  String get me => 'Moi';

  @override
  String get scanPlaceholder =>
      'L’écran d’analyse sera disponible prochainement.';

  @override
  String get progressPlaceholder =>
      'L’écran de suivi sera disponible prochainement.';

  @override
  String get databaseError =>
      'AurenMax n’a pas pu ouvrir sa base de données sécurisée.';

  @override
  String get startupError => 'AurenMax n’a pas pu terminer le démarrage.';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get retry => 'Réessayer';

  @override
  String get pageMissing => 'Page introuvable';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get continueLabel => 'Continuer';

  @override
  String get planError => 'Impossible de charger votre programme.';

  @override
  String earnedXp(String xp) {
    return '+$xp XP';
  }

  @override
  String newLevel(String level) {
    return 'Niveau $level !';
  }

  @override
  String achievementAward(String title) {
    return 'Succès : $title';
  }

  @override
  String get summarySeparator => '  ·  ';

  @override
  String get markDone => 'Marquer comme fait';

  @override
  String get markPending => 'Marquer comme non fait';

  @override
  String get goodMorning => 'Bonjour';

  @override
  String get goodAfternoon => 'Bonjour';

  @override
  String get goodEvening => 'Bonsoir';

  @override
  String namedGreeting(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String planCounts(String done, String total) {
    return '$done sur $total terminées';
  }

  @override
  String get planComplete => 'Tout est fait pour aujourd’hui. Bravo !';

  @override
  String get taskDetailsHint =>
      'Touchez une tâche pour savoir à quoi elle sert.';

  @override
  String get taskUnavailable => 'Détails de la tâche indisponibles';

  @override
  String streakDays(int days, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$number jours de suite',
      one: '$number jour de suite',
    );
    return '$_temp0';
  }

  @override
  String xpProgress(String current, String target, String level) {
    return 'XP $current / $target · Niveau $level';
  }

  @override
  String get achievements => 'Succès';

  @override
  String achievementsUnlockedCount(String unlocked, String total) {
    return '$unlocked sur $total débloqués';
  }

  @override
  String get achievementsEmpty =>
      'Terminez une habitude pour commencer à débloquer des badges.';

  @override
  String get water => 'Eau';

  @override
  String waterCount(String amount, String goal) {
    return '$amount / $goal ml';
  }

  @override
  String addWater(String amount) {
    return '+ $amount ml';
  }

  @override
  String get undo => 'Annuler';

  @override
  String get week => 'Cette semaine';

  @override
  String waterGoal(String goal) {
    return 'Objectif quotidien : $goal ml';
  }

  @override
  String get lowerGoal => 'Réduire l’objectif';

  @override
  String get raiseGoal => 'Augmenter l’objectif';

  @override
  String get sleep => 'Sommeil';

  @override
  String bedtime(String time) {
    return 'Coucher à $time';
  }

  @override
  String wake(String time) {
    return 'Réveil à $time';
  }

  @override
  String get sleepQuality => 'Comment avez-vous dormi ? (facultatif)';

  @override
  String get saveSleep => 'Enregistrer le sommeil';

  @override
  String get sleepSaved => 'Sommeil enregistré';

  @override
  String get sleepTimesError => 'Vérifiez les horaires';

  @override
  String get welcome => 'Bienvenue dans AurenMax';

  @override
  String get welcomeBody =>
      'Votre coach personnel et confidentiel. Les données enregistrées restent chiffrées sur votre téléphone. Réservé aux adultes (18 ans et plus).';

  @override
  String get getStarted => 'Commencer';

  @override
  String get birthYear => 'Année de naissance';

  @override
  String get consentTitle => 'Avant de commencer';

  @override
  String get consentInstructions =>
      'Veuillez lire et accepter les trois mentions.';

  @override
  String get consentPrivacy =>
      'Mes données enregistrées restent chiffrées sur ce téléphone. Dans une version de développement, les messages du coach peuvent être transmis au modèle d’IA local du développeur.';

  @override
  String get consentMedical =>
      'AurenMax n’est pas un service médical et ne fournit ni diagnostic ni traitement.';

  @override
  String get consentEstimates =>
      'Les indicateurs et les résultats de l’IA sont des estimations approximatives, pas des faits.';

  @override
  String get onboardingSaveError =>
      'Impossible d’enregistrer votre configuration. Vos réponses sont conservées sur cet écran. Réessayez.';

  @override
  String get consentMissing => 'Veuillez accepter les trois mentions.';

  @override
  String get aboutYou => 'À propos de vous';

  @override
  String get profileOptional =>
      'Facultatif. Vous pourrez modifier ces informations plus tard.';

  @override
  String get finish => 'Terminer';

  @override
  String get nickname => 'Pseudo';

  @override
  String get chooseGoals => 'Que souhaitez-vous améliorer ?';

  @override
  String get skin => 'Peau';

  @override
  String get hair => 'Cheveux';

  @override
  String get grooming => 'Soins personnels';

  @override
  String get fitness => 'Activité physique';

  @override
  String get confidence => 'Confiance en soi';

  @override
  String get adultsOnly => 'AurenMax est réservé aux adultes';

  @override
  String get underAgeBody =>
      'Vous devez avoir au moins 18 ans pour utiliser cette application. Rien n’a été enregistré.';

  @override
  String get coachSleepPrompt => 'Comment mieux dormir ?';

  @override
  String get coachWaterPrompt => 'Aidez-moi à boire plus d’eau';

  @override
  String get coachMorningPrompt => 'Une routine simple pour le matin';

  @override
  String get coachUnavailable =>
      'Impossible de joindre le modèle d’IA. Vérifiez qu’il est en cours d’exécution.';

  @override
  String get coachModelMissing => 'Le modèle d’IA n’est pas installé.';

  @override
  String get coachTimeout => 'Le coach a mis trop de temps à répondre.';

  @override
  String get coachBadResponse => 'Une erreur est survenue lors de la réponse.';

  @override
  String get deleteChatTitle => 'Supprimer cette conversation ?';

  @override
  String get deleteChatBody =>
      'Tous les messages et leurs signaux de sécurité seront supprimés de ce téléphone.';

  @override
  String get yourCoach => 'Votre coach';

  @override
  String get coachTopics =>
      'Posez des questions sur le sommeil, l’eau, les routines ou les habitudes.';

  @override
  String get coachNotEnabled =>
      'Le coach n’est pas encore disponible dans cette version.';

  @override
  String get thinking => 'Réflexion…';

  @override
  String get deleteChat => 'Supprimer la conversation';

  @override
  String get noReply => 'Pas encore de réponse.';

  @override
  String get coachDarijaUnclear =>
      'Je ne suis pas sûr d’avoir compris votre message en darija écrit en lettres latines. Pouvez-vous le reformuler en anglais, en français ou en écriture arabe ? Je comprends mieux ces options.';

  @override
  String get coachNextStepQuestion =>
      'Quel est le principal obstacle pour vous en ce moment ?';

  @override
  String get coachDisclaimer =>
      'L’IA peut se tromper. Ceci ne constitue pas un avis médical.';

  @override
  String get coachMessage => 'Écrire à votre coach';

  @override
  String get stop => 'Arrêter';

  @override
  String get send => 'Envoyer';

  @override
  String get crisisReply =>
      'Merci d’en avoir parlé. Ce que vous traversez semble très difficile. En cas d’urgence, je suis une application et je ne peux pas intervenir. Appelez dès maintenant les urgences locales ou contactez un médecin, et prévenez une personne de confiance. Si vous risquez de passer à l’acte, rendez-vous au service d’urgences le plus proche.';

  @override
  String get dailyPlan => 'Programme du jour';

  @override
  String get reminderWater => 'Pause hydratation';

  @override
  String get reminderSleep => 'Préparation au sommeil';

  @override
  String reminderLimit(String count) {
    return 'Vous pouvez recevoir au maximum $count rappels par jour.';
  }

  @override
  String reminderTooClose(String name) {
    return 'Le rappel « $name » est prévu pendant les heures calmes ou trop près de leur début. Laissez plus d’une heure de marge.';
  }

  @override
  String get notificationPermission => 'Autoriser les notifications ?';

  @override
  String notificationPrimer(String count) {
    return 'AurenMax envoie jusqu’à $count rappels par jour, en dehors des heures calmes. Vous pouvez les désactiver à tout moment.';
  }

  @override
  String get notNow => 'Plus tard';

  @override
  String get allow => 'Autoriser';

  @override
  String get notificationsOff =>
      'Les notifications d’AurenMax sont désactivées. Activez-les dans les paramètres Android, puis réessayez.';

  @override
  String get reminders => 'Rappels';

  @override
  String reminderSummary(String count) {
    return 'Au plus $count par jour. Android peut retarder les rappels. L’application ignore ceux qui arrivent pendant les heures calmes.';
  }

  @override
  String get quietHours => 'Heures calmes';

  @override
  String quietFrom(String time) {
    return 'À partir de $time';
  }

  @override
  String quietTo(String time) {
    return 'Jusqu’à $time';
  }

  @override
  String get planNotificationTitle => 'Votre programme du jour';

  @override
  String get planNotificationBody =>
      'Ouvrez AurenMax pour voir les petites étapes du jour.';

  @override
  String get waterNotificationBody =>
      'Un verre d’eau maintenant vous rapproche de votre objectif du jour.';

  @override
  String get sleepNotificationBody =>
      'C’est le bon moment pour commencer à vous détendre avant de dormir.';

  @override
  String get reminderChannelDescription => 'Rappels quotidiens d’AurenMax';

  @override
  String get taskWaterTitle => 'Boire de l’eau dans la journée';

  @override
  String get taskWaterWhy =>
      'Gardez une bouteille à portée de main et buvez régulièrement.';

  @override
  String get taskSkinMorningTitle => 'Routine du matin pour la peau';

  @override
  String get taskSkinMorningWhy =>
      'Nettoyez et hydratez votre peau. La régularité compte davantage que le nombre d’étapes.';

  @override
  String get taskSkinEveningTitle => 'Routine du soir pour la peau';

  @override
  String get taskSkinEveningWhy =>
      'Nettoyez votre peau avant le coucher. Gardez une routine simple et régulière.';

  @override
  String get taskSkinSunscreenTitle => 'Appliquer de la crème solaire';

  @override
  String get taskSkinSunscreenWhy =>
      'La protection solaire est un geste simple à intégrer à votre routine.';

  @override
  String get taskHairScalpTitle => 'Massage du cuir chevelu de 2 minutes';

  @override
  String get taskHairScalpWhy =>
      'Un petit geste pour garder une routine capillaire régulière.';

  @override
  String get taskHairStyleTitle => 'Coiffer vos cheveux';

  @override
  String get taskHairStyleWhy =>
      'Prenez deux minutes pour vous coiffer avant de sortir.';

  @override
  String get taskGroomingCheckTitle => '5 minutes de soins personnels';

  @override
  String get taskGroomingCheckWhy =>
      'Choisissez un petit soin pour vos ongles, votre barbe, votre visage ou vos sourcils.';

  @override
  String get taskGroomingTeethTitle =>
      'Se brosser les dents et utiliser du fil dentaire';

  @override
  String get taskGroomingTeethWhy =>
      'Les soins dentaires sont un geste simple à intégrer à votre routine.';

  @override
  String get taskFitnessWalkTitle => 'Marche de 20 minutes';

  @override
  String get taskFitnessWalkWhy =>
      'Un peu de mouvement chaque jour contribue à une routine active.';

  @override
  String get taskFitnessPostureTitle => '10 minutes d’exercices de posture';

  @override
  String get taskFitnessPostureWhy =>
      'Étirez doucement la poitrine et renforcez le haut du dos.';

  @override
  String get taskFitnessStrengthTitle =>
      '15 minutes d’exercices au poids du corps';

  @override
  String get taskFitnessStrengthWhy =>
      'Des séances courtes sont plus faciles à suivre régulièrement.';

  @override
  String get taskSleepScreensOffTitle =>
      'Éteindre les écrans 30 minutes avant le coucher';

  @override
  String get taskSleepScreensOffWhy =>
      'Une transition calme peut faciliter l’endormissement.';

  @override
  String get taskSleepFixedTimeTitle => 'Se coucher à l’heure prévue';

  @override
  String get taskSleepFixedTimeWhy =>
      'Des horaires réguliers favorisent une routine de sommeil.';

  @override
  String get taskConfidenceWinTitle =>
      'Noter une chose que vous avez bien faite';

  @override
  String get taskConfidenceWinWhy =>
      'Reconnaître vos réussites vous aide à prendre confiance progressivement.';

  @override
  String get taskConfidenceStretchTitle =>
      'Faire un petit pas hors de votre zone de confort';

  @override
  String get taskConfidenceStretchWhy =>
      'De petits gestes courageux renforcent la confiance.';

  @override
  String get achievementFirstStepTitle => 'Premier pas';

  @override
  String get achievementFirstStepWhy => 'Terminez votre première tâche.';

  @override
  String get achievementStreak3Title => '3 jours de suite';

  @override
  String get achievementStreak3Why => 'Soyez actif 3 jours de suite.';

  @override
  String get achievementStreak7Title => '7 jours de suite';

  @override
  String get achievementStreak7Why => 'Soyez actif 7 jours de suite.';

  @override
  String get achievementStreak30Title => '30 jours de suite';

  @override
  String get achievementStreak30Why => 'Soyez actif 30 jours de suite.';

  @override
  String get achievementTasks10Title => '10 tâches';

  @override
  String get achievementTasks10Why => 'Terminez 10 tâches.';

  @override
  String get achievementTasks50Title => '50 tâches';

  @override
  String get achievementTasks50Why => 'Terminez 50 tâches.';

  @override
  String get achievementPerfectDayTitle => 'Journée complète';

  @override
  String get achievementPerfectDayWhy =>
      'Terminez toutes les tâches d’une journée.';

  @override
  String get achievementLevel5Title => 'Niveau 5';

  @override
  String get achievementLevel5Why => 'Atteignez le niveau 5.';

  @override
  String get previewTheme => 'Aperçu du thème';

  @override
  String get previewTypography => 'Typographie';

  @override
  String get previewH1 => 'Titre 1 (28 px)';

  @override
  String get previewCoach => 'Coach AurenMax';

  @override
  String get previewH2 => 'Titre 2 (20 px)';

  @override
  String get previewFocus => 'Votre priorité du jour';

  @override
  String get previewLarge => 'Texte grand (16 px)';

  @override
  String get previewReading => 'Voici le texte principal de l’application.';

  @override
  String get previewMedium => 'Texte moyen (14 px)';

  @override
  String get previewSecondary =>
      'Texte secondaire pour les descriptions et les indications.';

  @override
  String get previewSmall => 'Petit libellé (12 px)';

  @override
  String get previewMetric => 'LIBELLÉ DE MESURE';

  @override
  String get previewColors => 'Couleurs';

  @override
  String get previewAccent => 'Accent (violet électrique)';

  @override
  String get previewBackground => 'Arrière-plan';

  @override
  String get previewSurface => 'Surface';

  @override
  String get previewVariant => 'Surface secondaire';

  @override
  String get previewSuccess => 'Réussite';

  @override
  String get previewWarning => 'Avertissement';

  @override
  String get previewError => 'Erreur';

  @override
  String get previewComponents => 'Composants';

  @override
  String get previewCard => 'Carte';

  @override
  String get previewCorners => 'Couleur de surface et coins de 24 px.';

  @override
  String get previewAction => 'Bouton d’action principal';

  @override
  String get birthDateTitle => 'Quelle est votre date de naissance ?';

  @override
  String get birthDateBody =>
      'AurenMax est réservé aux personnes de 18 ans et plus. Nous vérifions la date complète et conservons uniquement l’année et votre confirmation de majorité.';

  @override
  String get birthDateRecheck =>
      'Confirmez votre date de naissance pour continuer à utiliser votre profil actuel.';

  @override
  String get birthMonth => 'Mois';

  @override
  String get birthDay => 'Jour';

  @override
  String get invalidBirthDate => 'Saisissez une date de naissance valide.';

  @override
  String get retryBirthDate => 'Vous avez saisi une date incorrecte ?';

  @override
  String get resetData => 'Effacer les données locales';

  @override
  String get resetTitle => 'Effacer définitivement les données locales ?';

  @override
  String get resetBody =>
      'Votre profil, vos programmes, vos conversations, la mémoire du coach, vos suivis, vos scans, vos photos, vos données de bien-être et vos réglages seront effacés de ce téléphone. Vous repartirez de zéro. Cette action est irréversible.';

  @override
  String get resetFailed =>
      'La réinitialisation n’a pas pu se terminer. Réessayez.';

  @override
  String get coachAdultOnly =>
      'AurenMax est réservé aux adultes. Si vous avez besoin de soutien, parlez à un adulte de confiance.';

  @override
  String get coachRestrictive =>
      'Je peux vous accompagner sur les habitudes du quotidien. Si l’alimentation, le poids ou l’exercice vous préoccupent, un professionnel qualifié pourra vous accompagner.';

  @override
  String get coachAppearance =>
      'Je peux vous aider à trouver une routine à votre portée. Si votre rapport à votre apparence vous pèse, vous pouvez en parler à une personne de confiance.';

  @override
  String get coachMedical =>
      'Un professionnel de santé peut vous aider à évaluer des symptômes ou à choisir un traitement.';

  @override
  String get coachRanking =>
      'Je peux suggérer une habitude de soin ou de confiance en soi. Votre apparence n’a pas besoin de note.';

  @override
  String get coachSafetyFallback =>
      'Je peux vous aider à construire des habitudes et des routines. Sur quoi souhaitez-vous travailler ?';

  @override
  String get coachMemory => 'Mémoire du coach';

  @override
  String get memoryIntro =>
      'Ajoutez manuellement des objectifs, des routines ou des préférences. Évitez de mémoriser des données de santé.';

  @override
  String get memoryShareNote =>
      'Dans une version de développement, les souvenirs activés peuvent être transmis au modèle d’IA local.';

  @override
  String get memoryEmpty => 'Aucun élément mémorisé.';

  @override
  String get memoryAdd => 'Ajouter un souvenir';

  @override
  String get memoryEdit => 'Modifier le souvenir';

  @override
  String get memoryDelete => 'Supprimer le souvenir';

  @override
  String get memoryDeleteAll => 'Effacer toute la mémoire';

  @override
  String get memoryDeleteQuestion => 'Supprimer définitivement ce souvenir ?';

  @override
  String get memoryDeleteAllQuestion =>
      'Effacer définitivement toute la mémoire du coach ?';

  @override
  String get memoryText => 'Souvenir';

  @override
  String get memoryCategory => 'Catégorie';

  @override
  String get memoryGoal => 'Objectif';

  @override
  String get memoryRoutine => 'Routine';

  @override
  String get memoryPreference => 'Préférence';

  @override
  String get memoryUse => 'Utiliser avec l’IA';

  @override
  String get memoryEnabled => 'Utilisé avec l’IA';

  @override
  String get memoryDisabled => 'Sur l’appareil uniquement';

  @override
  String get save => 'Enregistrer';

  @override
  String get memoryBlank => 'Saisissez un souvenir.';

  @override
  String memoryTooLong(String limit) {
    return 'Utilisez jusqu’à $limit caractères.';
  }

  @override
  String memoryAtLimit(String limit) {
    return 'Vous pouvez conserver jusqu’à $limit souvenirs.';
  }

  @override
  String get memorySensitive =>
      'Choisissez un objectif, une routine ou une préférence du quotidien sans détail sensible.';

  @override
  String get memoryFailure =>
      'Impossible d’enregistrer la modification de la mémoire.';

  @override
  String get memoryLoadFailed => 'Impossible de charger la mémoire du coach.';

  @override
  String get scanStart => 'Commencer un scan du visage';

  @override
  String get scanIntro =>
      'Prenez une photo de face puis une avec le visage tourné. Chaque photo est vérifiée avant l’estimation des proportions.';

  @override
  String get scanLocalOnly =>
      'AurenMax analyse les photos sur cet appareil. Si vous les enregistrez, elles y restent chiffrées jusqu’à leur suppression.';

  @override
  String get scanCooldown =>
      'Vous pouvez enregistrer un scan toutes les 24 heures. En attendant, consultez le dernier.';

  @override
  String get scanOpenCamera => 'Ouvrir l’appareil photo';

  @override
  String get scanPermissionDenied =>
      'Autorisez l’accès à l’appareil photo dans les paramètres Android pour effectuer un scan.';

  @override
  String get scanUnsupported =>
      'L’appareil photo avant ou l’analyse du visage est indisponible sur cet appareil.';

  @override
  String get scanFrontTitle => 'Photo de face';

  @override
  String get scanFrontHint =>
      'Regardez l’appareil photo de face. Gardez la tête droite et le visage à l’intérieur du cadre.';

  @override
  String get scanSideTitle => 'Photo de trois quarts';

  @override
  String get scanSideHint =>
      'Tournez la tête de trois quarts du côté de votre choix. Gardez le menton droit et le visage dans le cadre.';

  @override
  String get scanTakePhoto => 'Prendre la photo';

  @override
  String get scanReview => 'Vérifier les deux photos';

  @override
  String get scanSave => 'Enregistrer les photos chiffrées';

  @override
  String get scanRetake => 'Reprendre les deux photos';

  @override
  String get scanLatest => 'Dernier scan du visage';

  @override
  String get scanDelete => 'Supprimer le scan';

  @override
  String get scanDeleteBody =>
      'Supprimer définitivement les deux photos et les mesures de ce scan ?';

  @override
  String get scanStorageError =>
      'Impossible d’accéder au scan chiffré. Réessayez.';

  @override
  String get scanNotReady =>
      'Attendez l’aperçu de l’appareil photo, puis réessayez.';

  @override
  String get scanCaptureError =>
      'Impossible de vérifier cette photo. Réessayez.';

  @override
  String get scanCameraBusy =>
      'L’appareil photo est déjà utilisé. Fermez les autres applications qui l’utilisent et réessayez.';

  @override
  String get scanCameraDisabled =>
      'L’accès à l’appareil photo est désactivé. Activez-le dans les paramètres Android et réessayez.';

  @override
  String get scanCameraTimeout =>
      'L’aperçu a mis trop de temps à s’afficher. Réessayez pour relancer l’appareil photo.';

  @override
  String get scanCameraFailed =>
      'Impossible de démarrer l’appareil photo avant. Vérifiez les autorisations et réessayez.';

  @override
  String get scanAnalysisError =>
      'Impossible de démarrer l’analyse du visage. Reprenez la photo.';

  @override
  String get scanNoFace =>
      'Placez votre visage dans le cadre pour que l’appareil photo puisse le détecter.';

  @override
  String get scanManyFaces =>
      'Veillez à ce que votre visage soit le seul dans le cadre.';

  @override
  String get scanTooFar => 'Rapprochez un peu l’appareil photo.';

  @override
  String get scanTooNear => 'Éloignez un peu l’appareil photo.';

  @override
  String get scanCenter => 'Centrez tout votre visage à l’intérieur du cadre.';

  @override
  String get scanPose =>
      'Ajustez la position de votre tête comme indiqué ci-dessus.';

  @override
  String get scanDark =>
      'Placez-vous face à une lumière plus vive et uniforme.';

  @override
  String get scanBright =>
      'Éloignez-vous des reflets ou utilisez une lumière plus douce.';

  @override
  String get scanBlur =>
      'Restez immobile, laissez l’appareil faire la mise au point et réessayez.';

  @override
  String get scanLandmarks =>
      'Le contour n’a pas pu être mesuré de façon fiable. Dégagez votre visage et reprenez la photo.';

  @override
  String get appearanceReport => 'Bilan d’apparence';

  @override
  String get appearanceShapeEstimate => 'Forme du visage estimée';

  @override
  String get scanCaptureTimeout =>
      'La prise de vue a pris trop de temps. Appuyez sur Réessayer pour relancer l’appareil photo.';

  @override
  String get appearanceFour => '4 mesures sur 4';

  @override
  String get appearanceThree => '3 mesures sur 4';

  @override
  String get appearanceRatio => 'Proportions';

  @override
  String appearanceMultiplier(String ratio) {
    return '$ratio ×';
  }

  @override
  String get appearanceRatioHint => 'Hauteur par rapport à la largeur';

  @override
  String get appearanceSpacing => 'Écart des yeux';

  @override
  String get appearanceSpacingHint =>
      'Entre les centres des yeux, en % de la largeur du visage';

  @override
  String get appearanceSides => 'Écart latéral';

  @override
  String get appearanceSidesHint =>
      'Différence de largeur entre les deux côtés';

  @override
  String get appearanceLower => 'Bas du visage';

  @override
  String get appearanceLowerHint =>
      'Largeur près de la mâchoire par rapport aux joues';

  @override
  String get appearanceMissing => 'Indisponible';

  @override
  String get appearanceStyles => 'Styles à essayer';

  @override
  String get appearanceHome => 'À la maison';

  @override
  String get appearanceSalon => 'Au salon';

  @override
  String get appearancePart => 'Raie sur le côté';

  @override
  String get appearanceVolume => 'Volume sur les côtés';

  @override
  String get appearanceTaper => 'Dégradé texturé';

  @override
  String get appearanceRounded => 'Barbe arrondie';

  @override
  String get appearanceStubble => 'Barbe de trois jours';

  @override
  String get appearanceBoxed => 'Barbe courte carrée';

  @override
  String get appearanceClean => 'Sans barbe';

  @override
  String get appearanceRoundFrames => 'Monture ronde';

  @override
  String get appearanceWideFrames => 'Monture large';

  @override
  String get appearanceSlimFrames => 'Rectangles fins';

  @override
  String get appearanceNoFrames => 'Sans lunettes';

  @override
  String get appearanceSalonPart =>
      'Demandez un dégradé doux autour d’une raie de côté.';

  @override
  String get appearanceSalonVolume =>
      'Demandez du volume sur les côtés et moins de hauteur sur le dessus.';

  @override
  String get appearanceSalonTaper =>
      'Montrez le dégradé et demandez de garder la texture sur le dessus.';

  @override
  String get faceShapeOval => 'Ovale';

  @override
  String get faceShapeRound => 'Rond';

  @override
  String get faceShapeSquare => 'Carré';

  @override
  String get faceShapeOblong => 'Allongé';

  @override
  String get faceShapeHeart => 'En cœur';

  @override
  String get faceShapeDiamond => 'En losange';

  @override
  String get faceShapeUncertain => 'Aucune forme nette';

  @override
  String get appearanceUncertainty =>
      'La pose, l’expression et la distance influencent les mesures. De légères différences entre les deux côtés sont courantes.';

  @override
  String get appearanceReportBasis =>
      'Ce rapport décrit une photo enregistrée. Ce n’est ni une note, ni un diagnostic, ni un score d’attractivité.';

  @override
  String get appearanceMeasureHint =>
      'On compare les deux côtés à cinq hauteurs depuis le milieu des yeux. Chaque écart est rapporté à la largeur à cette hauteur.';

  @override
  String get appearanceSuggestionNote =>
      'Des pistes à explorer. Touchez un style pour le changer le temps de cette visite.';

  @override
  String get appearanceGeometry => 'Voir les détails';

  @override
  String get appearanceHeightRatio => 'Hauteur ÷ largeur du visage';

  @override
  String get appearanceEyeSpacing =>
      'Distance entre les yeux rapportée à la largeur du visage';

  @override
  String get appearanceSideDifference =>
      'Écart de largeur autour de l’axe central';

  @override
  String get appearanceEyeCenters =>
      'Distance entre les centres des yeux, rapportée à la largeur du milieu du visage';

  @override
  String get appearanceLowerContour =>
      'Largeur du contour inférieur, rapportée à la largeur du milieu du visage';

  @override
  String get appearanceBrowNoseSpan =>
      'De la ligne des sourcils à la base du nez';

  @override
  String get appearanceNoseChinSpan => 'De la base du nez au menton';

  @override
  String get appearanceVerticalBasis =>
      'Ces segments divisent la hauteur des sourcils au menton. La ligne des cheveux est hors de la mesure.';

  @override
  String get appearanceCoverageFull =>
      'Repères disponibles : contour, yeux, ligne des sourcils et base du nez.';

  @override
  String get appearanceCoveragePartial =>
      'Le contour et les yeux étaient visibles. Les segments verticaux n’ont pas pu être mesurés.';

  @override
  String get appearanceLegacyGeometry =>
      'Cet ancien rapport utilise une même largeur pour les cinq comparaisons. Les nouveaux scans utilisent la largeur à chaque hauteur.';

  @override
  String get appearanceSkinPlan =>
      'Reprenez un soin que votre peau tolère déjà.';

  @override
  String get appearanceOpenRoutine => 'Ouvrir la routine de soins';

  @override
  String get appearanceHair => 'Coiffure';

  @override
  String get appearanceBeard => 'Barbe';

  @override
  String get appearanceGlasses => 'Lunettes';

  @override
  String get appearanceGrooming => 'Entretien personnel';

  @override
  String get appearanceHairSoft =>
      'Coiffez vos cheveux humides sur le côté et laissez sécher.';

  @override
  String get appearanceHairWidth =>
      'Soulevez les côtés avec les doigts pendant le séchage.';

  @override
  String get appearanceHairAngles =>
      'Travaillez le dessus aux doigts et lissez les côtés.';

  @override
  String get appearanceBeardSoft =>
      'Peignez la barbe vers le bas et arrondissez les angles.';

  @override
  String get appearanceBeardWidth =>
      'Utilisez le même sabot court sur les joues et le menton.';

  @override
  String get appearanceBeardAngles =>
      'Gardez le menton court et dessinez des contours carrés.';

  @override
  String get appearanceGlassesSoft =>
      'Souriez pour vérifier que la monture ronde ne touche pas vos joues.';

  @override
  String get appearanceGlassesWidth =>
      'Essayez une monture large et vérifiez la pression sur les tempes.';

  @override
  String get appearanceGlassesAngles =>
      'Essayez une monture fine qui tient bien sur le nez.';

  @override
  String get appearancePlan => 'Vos 3 prochaines étapes';

  @override
  String get appearancePlanAdvice =>
      'Observez le résultat à la lumière du jour avant de choisir.';

  @override
  String get progressWeek => '7 derniers jours';

  @override
  String get progressMonth => '30 derniers jours';

  @override
  String get progressCompleted => 'Habitudes terminées';

  @override
  String get progressPlanned => 'Habitudes prévues';

  @override
  String get progressActiveDays => 'Jours avec une habitude terminée';

  @override
  String get progressNoHabits =>
      'Terminez une habitude dans Aujourd’hui pour commencer votre bilan.';

  @override
  String get progressNextFocus =>
      'Choisissez une habitude à répéter à une heure régulière cette semaine.';

  @override
  String get photoTimeline => 'Chronologie des photos privées';

  @override
  String get photoLoadOlder => 'Charger les scans plus anciens';

  @override
  String get photoTimelineIntro =>
      'Ouvrez un scan enregistré ou choisissez deux dates pour comparer les photos de face.';

  @override
  String get photoTimelineEmpty => 'Les scans enregistrés apparaîtront ici.';

  @override
  String get photoOpenScan => 'Ouvrir le bilan';

  @override
  String get photoCompare => 'Comparer les photos';

  @override
  String get photoSelectPair =>
      'Choisissez un scan ancien et un scan plus récent.';

  @override
  String get photoEarlier => 'Scan précédent';

  @override
  String get photoLater => 'Scan plus récent';

  @override
  String get photoCompareHint =>
      'Déplacez le curseur pour afficher chaque photo. La lumière, l’expression et l’angle peuvent modifier ce que vous voyez.';

  @override
  String get routineTitle => 'Routines pour la peau';

  @override
  String get routineIntro =>
      'Choisissez quelques étapes faciles à répéter. Suivez les consignes des produits et arrêtez ceux qui irritent votre peau.';

  @override
  String get routineMorning => 'Matin';

  @override
  String get routineEvening => 'Soir';

  @override
  String get routineCleanse => 'Nettoyage doux';

  @override
  String get routineMoisturize => 'Hydratation';

  @override
  String get routineSun => 'Appliquer la protection solaire selon la notice';

  @override
  String get routineFinish => 'Marquer la routine comme faite';

  @override
  String get routineDoneToday => 'Terminée aujourd’hui';

  @override
  String get routineError =>
      'Impossible de mettre à jour votre routine. Réessayez.';

  @override
  String get skinObservationTitle => 'Notes sur l’aspect de la peau';

  @override
  String get skinObservationHint =>
      'Notez ce que vous observez dans un éclairage similaire. Cette observation personnelle est subjective et varie avec la lumière et les produits.';

  @override
  String get skinAppearanceSame => 'Aspect habituel';

  @override
  String get skinAppearanceDry => 'Aspect plus sec';

  @override
  String get skinAppearanceShiny => 'Aspect plus brillant';

  @override
  String get skinAppearanceUneven => 'Teint moins uniforme';

  @override
  String get skinAppearanceUnsure => 'Difficile à dire';

  @override
  String get skinObservationDelete => 'Supprimer la note du jour';

  @override
  String get skinRecentObservations => 'Notes d’aspect récentes';

  @override
  String get aurenScore => 'Score Auren';

  @override
  String get aurenScoreHint =>
      'Fondé sur les habitudes terminées au cours des 28 derniers jours.';

  @override
  String get aurenScoreHabitOnly =>
      'Uniquement les habitudes : les scans, photos et notes d’apparence ne changent jamais ce score.';

  @override
  String get habitRankBronze => 'Bronze';

  @override
  String get habitRankSilver => 'Argent';

  @override
  String get habitRankGold => 'Or';

  @override
  String get habitRankPlatinum => 'Platine';

  @override
  String get habitRankDiamond => 'Diamant';

  @override
  String get habitRankMaster => 'Maître';

  @override
  String get dailyHabitChallenge => 'Défi du jour';

  @override
  String get dailyHabitChallengeHint =>
      'Terminez une habitude du programme du jour.';

  @override
  String get weeklyHabitChallenge => 'Défi de la semaine';

  @override
  String get weeklyHabitChallengeHint =>
      'Terminez une habitude lors de trois jours différents cette semaine.';

  @override
  String get seasonHabitChallenge => 'Saison du mois';

  @override
  String get seasonHabitChallengeHint =>
      'Terminez une habitude lors de douze jours différents ce mois-ci.';

  @override
  String get challengeComplete => 'Terminé';

  @override
  String get shareHabitCard => 'Partager la carte de progression';

  @override
  String get shareHabitError =>
      'Impossible de partager la carte sur cet appareil.';

  @override
  String get shareHabitPreviewHint =>
      'Cette carte contient votre score d’habitudes et votre rang. Votre nom, vos photos et vos mesures en sont exclus.';

  @override
  String get profileCustomize => 'Personnaliser le profil';

  @override
  String get profileAvatar => 'Choisir un avatar';

  @override
  String get profileAvatarStar => 'Étoile';

  @override
  String get profileAvatarMoon => 'Lune';

  @override
  String get profileAvatarLeaf => 'Feuille';

  @override
  String get profileAvatarPeak => 'Montagne';

  @override
  String get profileSaveError =>
      'Impossible d’enregistrer votre profil. Réessayez.';

  @override
  String get premiumTitle => 'AurenMax Premium';

  @override
  String get premiumPreview => 'Aperçu des offres';

  @override
  String get premiumPreviewNote =>
      'Ceci est un aperçu. Les achats et abonnements ne sont pas disponibles ici.';

  @override
  String get premiumCurrent => 'Votre offre actuelle';

  @override
  String get premiumFree => 'Gratuit';

  @override
  String get premiumTier => 'Premium';

  @override
  String get premiumFreeHabits => 'Habitudes, routines et défis au quotidien';

  @override
  String get premiumFreePhotos =>
      'Scans privés, conseils de style et comparaison des photos';

  @override
  String get premiumFreeControl => 'Stockage local et suppression des photos';

  @override
  String get premiumPlanned => 'Fonctions Premium prévues';

  @override
  String get premiumPlannedUnavailable => 'Non disponible dans cette version';

  @override
  String get premiumMoreStyle =>
      'Plus d’idées de style et des bilans exportables';

  @override
  String get premiumDeepCoach =>
      'Coaching approfondi en option, avec votre accord';

  @override
  String get premiumNoAccount =>
      'L’application actuelle fonctionne sans compte.';

  @override
  String get premiumBack => 'Retour à AurenMax';

  @override
  String get wellbeingResources => 'Soutien et bien-être';

  @override
  String get wellbeingResourcesHint =>
      'Des ressources locales pour les moments difficiles.';

  @override
  String get wellbeingIntro =>
      'Tout le monde traverse des périodes difficiles. Vous méritez du soutien, sans jugement.';

  @override
  String get wellbeingEmergencyTitle => 'En cas d’urgence';

  @override
  String get wellbeingEmergencyBody =>
      'Si vous risquez de vous faire du mal ou de blesser quelqu’un, appelez maintenant les services d’urgence locaux ou rendez-vous au service d’urgences le plus proche. Restez avec une personne de confiance.';

  @override
  String get wellbeingTrustedTitle => 'Une personne de confiance';

  @override
  String get wellbeingTrustedBody =>
      'Dire les choses à voix haute peut alléger la charge. Vous pouvez en parler à un ami, un proche ou une personne de confiance.';

  @override
  String get wellbeingProfessionalTitle => 'Un soutien professionnel';

  @override
  String get wellbeingProfessionalBody =>
      'Un médecin, un psychologue ou un conseiller qualifié peut vous aider. AurenMax ne remplace pas les soins médicaux ou psychologiques.';

  @override
  String get wellbeingFoodTitle => 'Alimentation et image du corps';

  @override
  String get wellbeingFoodBody =>
      'Si les pensées sur la nourriture, le poids ou l’apparence occupent une grande partie de votre journée, un professionnel qualifié peut vous accompagner. Évitez les régimes extrêmes et ne vous blâmez pas.';

  @override
  String get wellbeingEverydayTitle => 'De petits pas aujourd’hui';

  @override
  String get wellbeingEverydayBody =>
      'Essayez de dormir, de manger régulièrement et de bouger un peu. Une pause vaut mieux qu’un autre scan ou une autre mesure.';

  @override
  String get wellbeingResourcesNote =>
      'Cet écran propose un soutien général, pas un diagnostic ni un traitement. L’application n’envoie aucune de ces informations.';

  @override
  String get wellbeingCheckInTitle => 'Faisons une pause';

  @override
  String get wellbeingCheckInBody =>
      'Vous avez essayé de scanner plusieurs fois aujourd’hui. Un autre résultat ne vous aidera pas maintenant. Reposez-vous et revenez demain si vous le souhaitez.';

  @override
  String get wellbeingLearnMore => 'Obtenir du soutien';

  @override
  String get wellbeingImOkay => 'Je vais bien';

  @override
  String get wellbeingHistoryTitle => 'Historique de bien-être';

  @override
  String get wellbeingHistoryBody =>
      'Les signaux liés à des scans répétés ou à des messages difficiles restent sur cet appareil. Vous pouvez les supprimer à tout moment.';

  @override
  String get wellbeingRetentionNote =>
      'Les tentatives de scan et les invitations à faire une pause expirent après 24 heures. Les signaux de sécurité du coach expirent après 7 jours. L’application supprime les données expirées au démarrage et à la reprise.';

  @override
  String get wellbeingDeleteHistory => 'Supprimer l’historique de bien-être';

  @override
  String get wellbeingDeleteHistoryConfirm =>
      'Supprimer les signaux de bien-être et les heures des tentatives de scan ? Pour effacer les messages, utilisez l’option de suppression dans le coach. Le délai entre les scans est calculé à partir du dernier scan enregistré.';

  @override
  String get wellbeingDeleteHistoryDone => 'Historique de bien-être supprimé.';

  @override
  String get wellbeingDeleteHistoryError =>
      'Impossible de supprimer l’historique de bien-être. Réessayez.';

  @override
  String get coachDistress =>
      'Merci de le dire. Ce que vous ressentez compte, et vous n’avez pas à porter cela seul. Si cela devient trop lourd, parlez à une personne de confiance ou à un professionnel. Si vous pensez à vous faire du mal, contactez les services d’urgence locaux.';

  @override
  String get remindersPaused =>
      'Certains rappels enregistrés sont suspendus. Modifiez leurs horaires ou désactivez-les pour masquer ce message.';

  @override
  String get reminderScheduleError =>
      'Impossible de mettre à jour les notifications. Rouvrez l’application ou modifiez de nouveau le rappel.';

  @override
  String get tabHome => 'Accueil';

  @override
  String get tabProfile => 'Profil';

  @override
  String get backLabel => 'Retour';

  @override
  String stepOf(String step, String total) {
    return 'Étape $step sur $total';
  }

  @override
  String get onboardingPrivateTitle => 'Privé par défaut';

  @override
  String get onboardingPrivateBody =>
      'Les plans, scans et photos restent chiffrés sur votre téléphone.';

  @override
  String get onboardingHabitsTitle => 'Des habitudes simples';

  @override
  String get onboardingHabitsBody =>
      'Un petit plan, de l’eau, du sommeil et une série que vous pouvez tenir.';

  @override
  String get onboardingProgressTitle => 'Suivez vos progrès';

  @override
  String get onboardingProgressBody =>
      'XP, rangs d’habitudes et rapports de scan privés, sans pression.';

  @override
  String get profileEdit => 'Modifier le profil';

  @override
  String get profileBanner => 'Choisir une bannière';

  @override
  String get profileAvatarFlame => 'Flamme';

  @override
  String get profileAvatarCrown => 'Couronne';

  @override
  String get profileBannerAurora => 'Aurore';

  @override
  String get profileBannerEmber => 'Braise';

  @override
  String get profileBannerTide => 'Marée';

  @override
  String get profileBannerMidnight => 'Minuit';

  @override
  String profileLevel(String level) {
    return 'Niveau $level';
  }

  @override
  String get profileLevelLabel => 'Niveau';

  @override
  String get profileTotalXp => 'XP total';

  @override
  String get profileRank => 'Rang actuel';

  @override
  String get profileStreak => 'Série';

  @override
  String get rankProgression => 'Progression des rangs';

  @override
  String get lifetimeRank => 'Rang d’habitudes à vie';

  @override
  String get rankLoadError => 'Impossible de charger votre rang.';

  @override
  String get rankProgressionHint =>
      'Chaque jour où vous gagnez de l’XP de tâches compte une fois pour votre rang à vie. Les scans et l’apparence ne l’influencent jamais.';

  @override
  String get rankLegend => 'Légende';

  @override
  String rankNext(String rank) {
    return 'Suivant : $rank';
  }

  @override
  String rankCredits(String xp, String days) {
    return 'XP des tâches $xp · Jours crédités $days';
  }

  @override
  String rankNextRequirement(String xp, String days) {
    return 'Il faut $xp XP et $days jours crédités';
  }

  @override
  String rankRemaining(String xp, String days) {
    return 'XP à gagner $xp · Jours restants $days';
  }

  @override
  String get rankTop => 'Rang le plus élevé atteint.';

  @override
  String get achievementsLocked => 'Verrouillé';

  @override
  String get achievementsUnlocked => 'Débloqué';

  @override
  String get achievementsShowAll => 'Tout voir';

  @override
  String get profileMembership => 'Abonnement';

  @override
  String get profileFreePlanHint =>
      'Toutes les fonctions essentielles sont incluses hors ligne, sans compte.';

  @override
  String get profileSettings => 'Paramètres';

  @override
  String get profilePrivacy => 'Confidentialité et données';

  @override
  String get profilePrivacyLocal =>
      'Votre profil, vos plans, scans, discussions et signaux de bien-être restent chiffrés sur ce téléphone. Aucun compte ni synchronisation cloud.';

  @override
  String get profileDailyCare => 'Soins quotidiens';

  @override
  String get communityEntry => 'Communauté et défis';

  @override
  String get communityEntryHint =>
      'Défis locaux, classements et aperçus du profil';

  @override
  String get communityTitle => 'Communauté';

  @override
  String get communityIntro =>
      'Défis locaux et aperçus honnêtes. Les fonctions en ligne ne sont pas connectées dans cette version.';

  @override
  String get communityPreview => 'Aperçu';

  @override
  String get communityUnavailable => 'Indisponible';

  @override
  String get communityNotConnected => 'Non connecté';

  @override
  String get leaderboardGlobalTitle => 'Classement XP mondial';

  @override
  String get leaderboardGlobalHint =>
      'Prévu pour les membres volontaires classés par XP d’habitudes vérifié.';

  @override
  String get leaderboardWeeklyTitle => 'Classement hebdomadaire';

  @override
  String get leaderboardWeeklyHint =>
      'Cet appareil compte l’XP des tâches du lundi au dimanche en heure locale. Un futur classement en ligne utiliserait l’XP vérifiée par le serveur et des semaines en UTC.';

  @override
  String get leaderboardUnavailable =>
      'Aucun compte ni service en ligne n’est connecté, donc aucun autre membre n’est affiché ici.';

  @override
  String get leaderboardYourTotalXp => 'Votre XP sur cet appareil';

  @override
  String get leaderboardYourWeekXp => 'Votre XP de la semaine locale';

  @override
  String get weeklyChallengesTitle => 'Défis de la semaine';

  @override
  String get weeklyChallengesHint =>
      'Progrès réels de vos habitudes sur ce téléphone.';

  @override
  String get publicProfilePreviewTitle => 'Aperçu du profil public';

  @override
  String get publicProfilePreviewNote =>
      'Aperçu sur cet appareil uniquement. Les profils publics et le partage en ligne ne sont pas encore disponibles, et rien ne quitte votre téléphone.';

  @override
  String get publicProfileNameFallback => 'Membre AurenMax';

  @override
  String get appearanceRankTitle => 'Rang d’apparence';

  @override
  String get appearanceRankNote =>
      'Aperçu conceptuel uniquement. AurenMax n’évalue pas l’attractivité et ne classe pas les personnes selon leur apparence. Cette fonction est indisponible et les rangs d’habitudes n’utilisent jamais les scans ni les photos.';

  @override
  String get appearanceRankConcept => 'Concept';
}
