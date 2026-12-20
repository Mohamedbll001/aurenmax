import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
  ];

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Phone language'**
  String get languageSystem;

  /// No description provided for @languageNote.
  ///
  /// In en, this message translates to:
  /// **'The app changes language right away.'**
  String get languageNote;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @scan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scan;

  /// No description provided for @coach.
  ///
  /// In en, this message translates to:
  /// **'Coach'**
  String get coach;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// No description provided for @me.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get me;

  /// No description provided for @scanPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Scan Screen Placeholder'**
  String get scanPlaceholder;

  /// No description provided for @progressPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Progress Screen Placeholder'**
  String get progressPlaceholder;

  /// No description provided for @databaseError.
  ///
  /// In en, this message translates to:
  /// **'AurenMax could not open its secure database.'**
  String get databaseError;

  /// No description provided for @startupError.
  ///
  /// In en, this message translates to:
  /// **'AurenMax could not finish starting.'**
  String get startupError;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @pageMissing.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageMissing;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @planError.
  ///
  /// In en, this message translates to:
  /// **'Your plan could not be loaded.'**
  String get planError;

  /// No description provided for @earnedXp.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP'**
  String earnedXp(String xp);

  /// No description provided for @newLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}!'**
  String newLevel(String level);

  /// No description provided for @achievementAward.
  ///
  /// In en, this message translates to:
  /// **'Achievement: {title}'**
  String achievementAward(String title);

  /// No description provided for @summarySeparator.
  ///
  /// In en, this message translates to:
  /// **'  ·  '**
  String get summarySeparator;

  /// No description provided for @markDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get markDone;

  /// No description provided for @markPending.
  ///
  /// In en, this message translates to:
  /// **'Mark as not done'**
  String get markPending;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  /// No description provided for @namedGreeting.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String namedGreeting(String greeting, String name);

  /// No description provided for @planCounts.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String planCounts(String done, String total);

  /// No description provided for @planComplete.
  ///
  /// In en, this message translates to:
  /// **'All done for today. Nice work.'**
  String get planComplete;

  /// No description provided for @taskDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a task to see why it matters.'**
  String get taskDetailsHint;

  /// No description provided for @taskUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Task details unavailable'**
  String get taskUnavailable;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, other{{number} day streak}}'**
  String streakDays(int days, String number);

  /// No description provided for @xpProgress.
  ///
  /// In en, this message translates to:
  /// **'XP {current} / {target} · Level {level}'**
  String xpProgress(String current, String target, String level);

  /// No description provided for @achievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievements;

  /// No description provided for @achievementsUnlockedCount.
  ///
  /// In en, this message translates to:
  /// **'{unlocked} of {total} unlocked'**
  String achievementsUnlockedCount(String unlocked, String total);

  /// No description provided for @achievementsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Complete a habit to start unlocking badges.'**
  String get achievementsEmpty;

  /// No description provided for @water.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get water;

  /// No description provided for @waterCount.
  ///
  /// In en, this message translates to:
  /// **'{amount} / {goal} ml'**
  String waterCount(String amount, String goal);

  /// No description provided for @addWater.
  ///
  /// In en, this message translates to:
  /// **'+ {amount} ml'**
  String addWater(String amount);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get week;

  /// No description provided for @waterGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal: {goal} ml'**
  String waterGoal(String goal);

  /// No description provided for @lowerGoal.
  ///
  /// In en, this message translates to:
  /// **'Lower goal'**
  String get lowerGoal;

  /// No description provided for @raiseGoal.
  ///
  /// In en, this message translates to:
  /// **'Raise goal'**
  String get raiseGoal;

  /// No description provided for @sleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get sleep;

  /// No description provided for @bedtime.
  ///
  /// In en, this message translates to:
  /// **'Bedtime {time}'**
  String bedtime(String time);

  /// No description provided for @wake.
  ///
  /// In en, this message translates to:
  /// **'Wake {time}'**
  String wake(String time);

  /// No description provided for @sleepQuality.
  ///
  /// In en, this message translates to:
  /// **'How did you sleep? (optional)'**
  String get sleepQuality;

  /// No description provided for @saveSleep.
  ///
  /// In en, this message translates to:
  /// **'Save sleep'**
  String get saveSleep;

  /// No description provided for @sleepSaved.
  ///
  /// In en, this message translates to:
  /// **'Sleep saved'**
  String get sleepSaved;

  /// No description provided for @sleepTimesError.
  ///
  /// In en, this message translates to:
  /// **'Check your times'**
  String get sleepTimesError;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to AurenMax'**
  String get welcome;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Your private self-improvement coach. Your data stays on your phone, encrypted. For adults (18+) only.'**
  String get welcomeBody;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @birthYear.
  ///
  /// In en, this message translates to:
  /// **'Birth year'**
  String get birthYear;

  /// No description provided for @consentTitle.
  ///
  /// In en, this message translates to:
  /// **'Before we start'**
  String get consentTitle;

  /// No description provided for @consentInstructions.
  ///
  /// In en, this message translates to:
  /// **'Please read and accept all three.'**
  String get consentInstructions;

  /// No description provided for @consentPrivacy.
  ///
  /// In en, this message translates to:
  /// **'My stored data stays encrypted on this phone. In a development build, coach messages can be sent to a developer’s local AI model.'**
  String get consentPrivacy;

  /// No description provided for @consentMedical.
  ///
  /// In en, this message translates to:
  /// **'AurenMax is not a medical service. It does not diagnose or treat anything.'**
  String get consentMedical;

  /// No description provided for @consentEstimates.
  ///
  /// In en, this message translates to:
  /// **'Scores and AI results are rough estimates, not facts.'**
  String get consentEstimates;

  /// No description provided for @onboardingSaveError.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t save your setup. Your entries are still here. Try again.'**
  String get onboardingSaveError;

  /// No description provided for @consentMissing.
  ///
  /// In en, this message translates to:
  /// **'Please accept all three consents.'**
  String get consentMissing;

  /// No description provided for @aboutYou.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get aboutYou;

  /// No description provided for @profileOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional. You can change all of this later.'**
  String get profileOptional;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @nickname.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get nickname;

  /// No description provided for @chooseGoals.
  ///
  /// In en, this message translates to:
  /// **'What do you want to work on?'**
  String get chooseGoals;

  /// No description provided for @skin.
  ///
  /// In en, this message translates to:
  /// **'Skin'**
  String get skin;

  /// No description provided for @hair.
  ///
  /// In en, this message translates to:
  /// **'Hair'**
  String get hair;

  /// No description provided for @grooming.
  ///
  /// In en, this message translates to:
  /// **'Grooming'**
  String get grooming;

  /// No description provided for @fitness.
  ///
  /// In en, this message translates to:
  /// **'Fitness'**
  String get fitness;

  /// No description provided for @confidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence'**
  String get confidence;

  /// No description provided for @adultsOnly.
  ///
  /// In en, this message translates to:
  /// **'AurenMax is 18+ only'**
  String get adultsOnly;

  /// No description provided for @underAgeBody.
  ///
  /// In en, this message translates to:
  /// **'You must be 18 or older to use this app. Nothing was saved.'**
  String get underAgeBody;

  /// No description provided for @coachSleepPrompt.
  ///
  /// In en, this message translates to:
  /// **'How can I sleep better?'**
  String get coachSleepPrompt;

  /// No description provided for @coachWaterPrompt.
  ///
  /// In en, this message translates to:
  /// **'Help me drink more water'**
  String get coachWaterPrompt;

  /// No description provided for @coachMorningPrompt.
  ///
  /// In en, this message translates to:
  /// **'A simple morning routine'**
  String get coachMorningPrompt;

  /// No description provided for @coachUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the AI model. Check that it is running.'**
  String get coachUnavailable;

  /// No description provided for @coachModelMissing.
  ///
  /// In en, this message translates to:
  /// **'The AI model isn\'t installed.'**
  String get coachModelMissing;

  /// No description provided for @coachTimeout.
  ///
  /// In en, this message translates to:
  /// **'The coach took too long.'**
  String get coachTimeout;

  /// No description provided for @coachBadResponse.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong with the reply.'**
  String get coachBadResponse;

  /// No description provided for @deleteChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this chat?'**
  String get deleteChatTitle;

  /// No description provided for @deleteChatBody.
  ///
  /// In en, this message translates to:
  /// **'This deletes all messages and their derived Coach safety signals from this phone.'**
  String get deleteChatBody;

  /// No description provided for @yourCoach.
  ///
  /// In en, this message translates to:
  /// **'Your coach'**
  String get yourCoach;

  /// No description provided for @coachTopics.
  ///
  /// In en, this message translates to:
  /// **'Ask about sleep, water, routines or habits.'**
  String get coachTopics;

  /// No description provided for @coachNotEnabled.
  ///
  /// In en, this message translates to:
  /// **'The coach isn\'t available in this version yet.'**
  String get coachNotEnabled;

  /// No description provided for @thinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking...'**
  String get thinking;

  /// No description provided for @deleteChat.
  ///
  /// In en, this message translates to:
  /// **'Delete chat'**
  String get deleteChat;

  /// No description provided for @noReply.
  ///
  /// In en, this message translates to:
  /// **'No reply yet.'**
  String get noReply;

  /// No description provided for @coachDarijaUnclear.
  ///
  /// In en, this message translates to:
  /// **'I’m not sure I understood your Darija in Latin letters. Could you rephrase it in English, French, or Arabic script? Those are better supported.'**
  String get coachDarijaUnclear;

  /// No description provided for @coachNextStepQuestion.
  ///
  /// In en, this message translates to:
  /// **'What’s the main thing getting in the way right now?'**
  String get coachNextStepQuestion;

  /// No description provided for @coachDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'AI can be wrong. Not medical advice.'**
  String get coachDisclaimer;

  /// No description provided for @coachMessage.
  ///
  /// In en, this message translates to:
  /// **'Message your coach'**
  String get coachMessage;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @crisisReply.
  ///
  /// In en, this message translates to:
  /// **'I\'m glad you said something, and I\'m sorry it feels this heavy. I\'m an app, so I can\'t help in an emergency. Please contact your local emergency number or a doctor now, and tell someone you trust so you are not alone with this. If you might act on these thoughts, go to the nearest emergency department.'**
  String get crisisReply;

  /// No description provided for @dailyPlan.
  ///
  /// In en, this message translates to:
  /// **'Daily plan'**
  String get dailyPlan;

  /// No description provided for @reminderWater.
  ///
  /// In en, this message translates to:
  /// **'Water break'**
  String get reminderWater;

  /// No description provided for @reminderSleep.
  ///
  /// In en, this message translates to:
  /// **'Wind down'**
  String get reminderSleep;

  /// No description provided for @reminderLimit.
  ///
  /// In en, this message translates to:
  /// **'You can have at most {count} reminders a day.'**
  String reminderLimit(String count);

  /// No description provided for @reminderTooClose.
  ///
  /// In en, this message translates to:
  /// **'{name} is inside or too close to your quiet hours. Leave more than one hour before they start.'**
  String reminderTooClose(String name);

  /// No description provided for @notificationPermission.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications?'**
  String get notificationPermission;

  /// No description provided for @notificationPrimer.
  ///
  /// In en, this message translates to:
  /// **'AurenMax sends at most {count} gentle reminders a day, planned outside your quiet hours. You can turn them off any time.'**
  String notificationPrimer(String count);

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @notificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for AurenMax. Turn them on in Android settings, then try again.'**
  String get notificationsOff;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @reminderSummary.
  ///
  /// In en, this message translates to:
  /// **'At most {count} a day. Android may delay reminders, and the app skips late reminders during quiet hours.'**
  String reminderSummary(String count);

  /// No description provided for @quietHours.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get quietHours;

  /// No description provided for @quietFrom.
  ///
  /// In en, this message translates to:
  /// **'From {time}'**
  String quietFrom(String time);

  /// No description provided for @quietTo.
  ///
  /// In en, this message translates to:
  /// **'To {time}'**
  String quietTo(String time);

  /// No description provided for @planNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Your plan for today'**
  String get planNotificationTitle;

  /// No description provided for @planNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Open AurenMax to see today\'s small steps.'**
  String get planNotificationBody;

  /// No description provided for @waterNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'A glass of water now keeps today\'s goal easy.'**
  String get waterNotificationBody;

  /// No description provided for @sleepNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'A good moment to start winding down for tonight.'**
  String get sleepNotificationBody;

  /// No description provided for @reminderChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Gentle daily reminders from AurenMax'**
  String get reminderChannelDescription;

  /// No description provided for @taskWaterTitle.
  ///
  /// In en, this message translates to:
  /// **'Drink water through the day'**
  String get taskWaterTitle;

  /// No description provided for @taskWaterWhy.
  ///
  /// In en, this message translates to:
  /// **'Keep a bottle nearby and sip regularly. Easy habit, big payoff.'**
  String get taskWaterWhy;

  /// No description provided for @taskSkinMorningTitle.
  ///
  /// In en, this message translates to:
  /// **'Morning skin routine'**
  String get taskSkinMorningTitle;

  /// No description provided for @taskSkinMorningWhy.
  ///
  /// In en, this message translates to:
  /// **'Cleanse and moisturize. A simple routine done daily beats a complicated one done rarely.'**
  String get taskSkinMorningWhy;

  /// No description provided for @taskSkinEveningTitle.
  ///
  /// In en, this message translates to:
  /// **'Evening skin routine'**
  String get taskSkinEveningTitle;

  /// No description provided for @taskSkinEveningWhy.
  ///
  /// In en, this message translates to:
  /// **'Wash off the day before bed. Keep it simple and consistent.'**
  String get taskSkinEveningWhy;

  /// No description provided for @taskSkinSunscreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Apply sunscreen'**
  String get taskSkinSunscreenTitle;

  /// No description provided for @taskSkinSunscreenWhy.
  ///
  /// In en, this message translates to:
  /// **'Daily sun protection is a basic habit for healthy-looking skin.'**
  String get taskSkinSunscreenWhy;

  /// No description provided for @taskHairScalpTitle.
  ///
  /// In en, this message translates to:
  /// **'2-minute scalp massage'**
  String get taskHairScalpTitle;

  /// No description provided for @taskHairScalpWhy.
  ///
  /// In en, this message translates to:
  /// **'A tiny habit that helps you stay consistent with hair care.'**
  String get taskHairScalpWhy;

  /// No description provided for @taskHairStyleTitle.
  ///
  /// In en, this message translates to:
  /// **'Style your hair on purpose'**
  String get taskHairStyleTitle;

  /// No description provided for @taskHairStyleWhy.
  ///
  /// In en, this message translates to:
  /// **'Take two minutes to style it before you leave the house.'**
  String get taskHairStyleWhy;

  /// No description provided for @taskGroomingCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'5-minute grooming check'**
  String get taskGroomingCheckTitle;

  /// No description provided for @taskGroomingCheckWhy.
  ///
  /// In en, this message translates to:
  /// **'Nails, beard or face, eyebrows. Small details are noticed.'**
  String get taskGroomingCheckWhy;

  /// No description provided for @taskGroomingTeethTitle.
  ///
  /// In en, this message translates to:
  /// **'Brush and floss'**
  String get taskGroomingTeethTitle;

  /// No description provided for @taskGroomingTeethWhy.
  ///
  /// In en, this message translates to:
  /// **'Oral care is the easiest grooming win.'**
  String get taskGroomingTeethWhy;

  /// No description provided for @taskFitnessWalkTitle.
  ///
  /// In en, this message translates to:
  /// **'20-minute walk'**
  String get taskFitnessWalkTitle;

  /// No description provided for @taskFitnessWalkWhy.
  ///
  /// In en, this message translates to:
  /// **'Light movement every day adds up over weeks.'**
  String get taskFitnessWalkWhy;

  /// No description provided for @taskFitnessPostureTitle.
  ///
  /// In en, this message translates to:
  /// **'10-minute posture routine'**
  String get taskFitnessPostureTitle;

  /// No description provided for @taskFitnessPostureWhy.
  ///
  /// In en, this message translates to:
  /// **'Stretch your chest and strengthen your upper back.'**
  String get taskFitnessPostureWhy;

  /// No description provided for @taskFitnessStrengthTitle.
  ///
  /// In en, this message translates to:
  /// **'15-minute bodyweight workout'**
  String get taskFitnessStrengthTitle;

  /// No description provided for @taskFitnessStrengthWhy.
  ///
  /// In en, this message translates to:
  /// **'Short sessions you actually do beat long ones you skip.'**
  String get taskFitnessStrengthWhy;

  /// No description provided for @taskSleepScreensOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Screens off 30 minutes before bed'**
  String get taskSleepScreensOffTitle;

  /// No description provided for @taskSleepScreensOffWhy.
  ///
  /// In en, this message translates to:
  /// **'A calm wind-down makes it easier to fall asleep.'**
  String get taskSleepScreensOffWhy;

  /// No description provided for @taskSleepFixedTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Go to bed at your set time'**
  String get taskSleepFixedTimeTitle;

  /// No description provided for @taskSleepFixedTimeWhy.
  ///
  /// In en, this message translates to:
  /// **'A regular schedule is the base of good sleep.'**
  String get taskSleepFixedTimeWhy;

  /// No description provided for @taskConfidenceWinTitle.
  ///
  /// In en, this message translates to:
  /// **'Write down one thing you did well'**
  String get taskConfidenceWinTitle;

  /// No description provided for @taskConfidenceWinWhy.
  ///
  /// In en, this message translates to:
  /// **'Noticing your wins builds confidence step by step.'**
  String get taskConfidenceWinWhy;

  /// No description provided for @taskConfidenceStretchTitle.
  ///
  /// In en, this message translates to:
  /// **'Do one small thing outside your comfort zone'**
  String get taskConfidenceStretchTitle;

  /// No description provided for @taskConfidenceStretchWhy.
  ///
  /// In en, this message translates to:
  /// **'Small brave actions grow into real confidence.'**
  String get taskConfidenceStretchWhy;

  /// No description provided for @achievementFirstStepTitle.
  ///
  /// In en, this message translates to:
  /// **'First step'**
  String get achievementFirstStepTitle;

  /// No description provided for @achievementFirstStepWhy.
  ///
  /// In en, this message translates to:
  /// **'Complete your first task.'**
  String get achievementFirstStepWhy;

  /// No description provided for @achievementStreak3Title.
  ///
  /// In en, this message translates to:
  /// **'3-day streak'**
  String get achievementStreak3Title;

  /// No description provided for @achievementStreak3Why.
  ///
  /// In en, this message translates to:
  /// **'Be active 3 days in a row.'**
  String get achievementStreak3Why;

  /// No description provided for @achievementStreak7Title.
  ///
  /// In en, this message translates to:
  /// **'7-day streak'**
  String get achievementStreak7Title;

  /// No description provided for @achievementStreak7Why.
  ///
  /// In en, this message translates to:
  /// **'Be active 7 days in a row.'**
  String get achievementStreak7Why;

  /// No description provided for @achievementStreak30Title.
  ///
  /// In en, this message translates to:
  /// **'30-day streak'**
  String get achievementStreak30Title;

  /// No description provided for @achievementStreak30Why.
  ///
  /// In en, this message translates to:
  /// **'Be active 30 days in a row.'**
  String get achievementStreak30Why;

  /// No description provided for @achievementTasks10Title.
  ///
  /// In en, this message translates to:
  /// **'10 tasks'**
  String get achievementTasks10Title;

  /// No description provided for @achievementTasks10Why.
  ///
  /// In en, this message translates to:
  /// **'Complete 10 tasks.'**
  String get achievementTasks10Why;

  /// No description provided for @achievementTasks50Title.
  ///
  /// In en, this message translates to:
  /// **'50 tasks'**
  String get achievementTasks50Title;

  /// No description provided for @achievementTasks50Why.
  ///
  /// In en, this message translates to:
  /// **'Complete 50 tasks.'**
  String get achievementTasks50Why;

  /// No description provided for @achievementPerfectDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Perfect day'**
  String get achievementPerfectDayTitle;

  /// No description provided for @achievementPerfectDayWhy.
  ///
  /// In en, this message translates to:
  /// **'Complete every task of a day.'**
  String get achievementPerfectDayWhy;

  /// No description provided for @achievementLevel5Title.
  ///
  /// In en, this message translates to:
  /// **'Level 5'**
  String get achievementLevel5Title;

  /// No description provided for @achievementLevel5Why.
  ///
  /// In en, this message translates to:
  /// **'Reach level 5.'**
  String get achievementLevel5Why;

  /// No description provided for @previewTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme Preview'**
  String get previewTheme;

  /// No description provided for @previewTypography.
  ///
  /// In en, this message translates to:
  /// **'Typography'**
  String get previewTypography;

  /// No description provided for @previewH1.
  ///
  /// In en, this message translates to:
  /// **'H1 (28px)'**
  String get previewH1;

  /// No description provided for @previewCoach.
  ///
  /// In en, this message translates to:
  /// **'AurenMax Coach'**
  String get previewCoach;

  /// No description provided for @previewH2.
  ///
  /// In en, this message translates to:
  /// **'H2 (20px)'**
  String get previewH2;

  /// No description provided for @previewFocus.
  ///
  /// In en, this message translates to:
  /// **'Your Daily Focus'**
  String get previewFocus;

  /// No description provided for @previewLarge.
  ///
  /// In en, this message translates to:
  /// **'Body Large (16px)'**
  String get previewLarge;

  /// No description provided for @previewReading.
  ///
  /// In en, this message translates to:
  /// **'This is how the primary reading text looks in the app.'**
  String get previewReading;

  /// No description provided for @previewMedium.
  ///
  /// In en, this message translates to:
  /// **'Body Medium (14px)'**
  String get previewMedium;

  /// No description provided for @previewSecondary.
  ///
  /// In en, this message translates to:
  /// **'Secondary text used for hints and descriptions.'**
  String get previewSecondary;

  /// No description provided for @previewSmall.
  ///
  /// In en, this message translates to:
  /// **'Label Small (12px)'**
  String get previewSmall;

  /// No description provided for @previewMetric.
  ///
  /// In en, this message translates to:
  /// **'METRIC LABEL'**
  String get previewMetric;

  /// No description provided for @previewColors.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get previewColors;

  /// No description provided for @previewAccent.
  ///
  /// In en, this message translates to:
  /// **'Accent (Electric Violet)'**
  String get previewAccent;

  /// No description provided for @previewBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get previewBackground;

  /// No description provided for @previewSurface.
  ///
  /// In en, this message translates to:
  /// **'Surface'**
  String get previewSurface;

  /// No description provided for @previewVariant.
  ///
  /// In en, this message translates to:
  /// **'Surface Variant'**
  String get previewVariant;

  /// No description provided for @previewSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get previewSuccess;

  /// No description provided for @previewWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get previewWarning;

  /// No description provided for @previewError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get previewError;

  /// No description provided for @previewComponents.
  ///
  /// In en, this message translates to:
  /// **'Components'**
  String get previewComponents;

  /// No description provided for @previewCard.
  ///
  /// In en, this message translates to:
  /// **'Card Component'**
  String get previewCard;

  /// No description provided for @previewCorners.
  ///
  /// In en, this message translates to:
  /// **'Using surface color and 24px corners.'**
  String get previewCorners;

  /// No description provided for @previewAction.
  ///
  /// In en, this message translates to:
  /// **'Primary Action Button'**
  String get previewAction;

  /// No description provided for @birthDateTitle.
  ///
  /// In en, this message translates to:
  /// **'What is your date of birth?'**
  String get birthDateTitle;

  /// No description provided for @birthDateBody.
  ///
  /// In en, this message translates to:
  /// **'AurenMax is for people 18 and older. We check your full date and store only the year and your adult confirmation.'**
  String get birthDateBody;

  /// No description provided for @birthDateRecheck.
  ///
  /// In en, this message translates to:
  /// **'Confirm your date of birth to continue using your existing profile.'**
  String get birthDateRecheck;

  /// No description provided for @birthMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get birthMonth;

  /// No description provided for @birthDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get birthDay;

  /// No description provided for @invalidBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid birth date.'**
  String get invalidBirthDate;

  /// No description provided for @retryBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Entered the wrong date?'**
  String get retryBirthDate;

  /// No description provided for @resetData.
  ///
  /// In en, this message translates to:
  /// **'Erase local data'**
  String get resetData;

  /// No description provided for @resetTitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently erase local data?'**
  String get resetTitle;

  /// No description provided for @resetBody.
  ///
  /// In en, this message translates to:
  /// **'This erases your profile, plans, chat, coach memories, trackers, scans, photos, wellbeing data and settings on this phone. You will start over. This cannot be undone.'**
  String get resetBody;

  /// No description provided for @resetFailed.
  ///
  /// In en, this message translates to:
  /// **'The reset could not finish. Try again.'**
  String get resetFailed;

  /// No description provided for @coachAdultOnly.
  ///
  /// In en, this message translates to:
  /// **'AurenMax is for adults. You can talk with a trusted adult if you need support.'**
  String get coachAdultOnly;

  /// No description provided for @coachRestrictive.
  ///
  /// In en, this message translates to:
  /// **'I can help with everyday habits. For worries about food, weight or exercise, a qualified professional can offer support tailored to you.'**
  String get coachRestrictive;

  /// No description provided for @coachAppearance.
  ///
  /// In en, this message translates to:
  /// **'I can help you build a routine that feels manageable. If how you feel about your appearance is weighing on you, consider talking with someone you trust.'**
  String get coachAppearance;

  /// No description provided for @coachMedical.
  ///
  /// In en, this message translates to:
  /// **'A healthcare professional can help you assess symptoms or decide on treatment.'**
  String get coachMedical;

  /// No description provided for @coachRanking.
  ///
  /// In en, this message translates to:
  /// **'I can suggest a grooming or confidence habit. Your appearance doesn’t need a score.'**
  String get coachRanking;

  /// No description provided for @coachSafetyFallback.
  ///
  /// In en, this message translates to:
  /// **'I can help with everyday routines and habits. What would you like to work on?'**
  String get coachSafetyFallback;

  /// No description provided for @coachMemory.
  ///
  /// In en, this message translates to:
  /// **'Coach memory'**
  String get coachMemory;

  /// No description provided for @memoryIntro.
  ///
  /// In en, this message translates to:
  /// **'Add goals, routines or preferences by hand. Keep health details out of memory.'**
  String get memoryIntro;

  /// No description provided for @memoryShareNote.
  ///
  /// In en, this message translates to:
  /// **'Enabled memories may be sent to the local AI model in a development build.'**
  String get memoryShareNote;

  /// No description provided for @memoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No memories yet.'**
  String get memoryEmpty;

  /// No description provided for @memoryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add memory'**
  String get memoryAdd;

  /// No description provided for @memoryEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit memory'**
  String get memoryEdit;

  /// No description provided for @memoryDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete memory'**
  String get memoryDelete;

  /// No description provided for @memoryDeleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete all memories'**
  String get memoryDeleteAll;

  /// No description provided for @memoryDeleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete this memory?'**
  String get memoryDeleteQuestion;

  /// No description provided for @memoryDeleteAllQuestion.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete all coach memories?'**
  String get memoryDeleteAllQuestion;

  /// No description provided for @memoryText.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get memoryText;

  /// No description provided for @memoryCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get memoryCategory;

  /// No description provided for @memoryGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get memoryGoal;

  /// No description provided for @memoryRoutine.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get memoryRoutine;

  /// No description provided for @memoryPreference.
  ///
  /// In en, this message translates to:
  /// **'Preference'**
  String get memoryPreference;

  /// No description provided for @memoryUse.
  ///
  /// In en, this message translates to:
  /// **'Use with AI'**
  String get memoryUse;

  /// No description provided for @memoryEnabled.
  ///
  /// In en, this message translates to:
  /// **'Used with AI'**
  String get memoryEnabled;

  /// No description provided for @memoryDisabled.
  ///
  /// In en, this message translates to:
  /// **'Local only'**
  String get memoryDisabled;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @memoryBlank.
  ///
  /// In en, this message translates to:
  /// **'Enter a memory.'**
  String get memoryBlank;

  /// No description provided for @memoryTooLong.
  ///
  /// In en, this message translates to:
  /// **'Use up to {limit} characters.'**
  String memoryTooLong(String limit);

  /// No description provided for @memoryAtLimit.
  ///
  /// In en, this message translates to:
  /// **'You can keep up to {limit} memories.'**
  String memoryAtLimit(String limit);

  /// No description provided for @memorySensitive.
  ///
  /// In en, this message translates to:
  /// **'Choose an everyday goal, routine or preference without sensitive details.'**
  String get memorySensitive;

  /// No description provided for @memoryFailure.
  ///
  /// In en, this message translates to:
  /// **'The memory change could not be completed.'**
  String get memoryFailure;

  /// No description provided for @memoryLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Coach memory could not be loaded.'**
  String get memoryLoadFailed;

  /// No description provided for @scanStart.
  ///
  /// In en, this message translates to:
  /// **'Start a face scan'**
  String get scanStart;

  /// No description provided for @scanIntro.
  ///
  /// In en, this message translates to:
  /// **'Take a front photo and one turned to the side. We check each photo before estimating facial proportions.'**
  String get scanIntro;

  /// No description provided for @scanLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'AurenMax processes photos on this device. If you save them, they stay here, encrypted, until you delete them.'**
  String get scanLocalOnly;

  /// No description provided for @scanCooldown.
  ///
  /// In en, this message translates to:
  /// **'One saved scan every 24 hours. You can revisit your last scan in the meantime.'**
  String get scanCooldown;

  /// No description provided for @scanOpenCamera.
  ///
  /// In en, this message translates to:
  /// **'Open camera'**
  String get scanOpenCamera;

  /// No description provided for @scanPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow camera access in Android settings to take a scan.'**
  String get scanPermissionDenied;

  /// No description provided for @scanUnsupported.
  ///
  /// In en, this message translates to:
  /// **'The front camera or face analysis is unavailable on this device.'**
  String get scanUnsupported;

  /// No description provided for @scanFrontTitle.
  ///
  /// In en, this message translates to:
  /// **'Front photo'**
  String get scanFrontTitle;

  /// No description provided for @scanFrontHint.
  ///
  /// In en, this message translates to:
  /// **'Look straight at the camera. Keep your head level and your face inside the guide.'**
  String get scanFrontHint;

  /// No description provided for @scanSideTitle.
  ///
  /// In en, this message translates to:
  /// **'Side-angle photo'**
  String get scanSideTitle;

  /// No description provided for @scanSideHint.
  ///
  /// In en, this message translates to:
  /// **'Turn your head partway to either side. Keep your chin level and your face inside the guide.'**
  String get scanSideHint;

  /// No description provided for @scanTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get scanTakePhoto;

  /// No description provided for @scanReview.
  ///
  /// In en, this message translates to:
  /// **'Review both photos'**
  String get scanReview;

  /// No description provided for @scanSave.
  ///
  /// In en, this message translates to:
  /// **'Save encrypted photos'**
  String get scanSave;

  /// No description provided for @scanRetake.
  ///
  /// In en, this message translates to:
  /// **'Retake both photos'**
  String get scanRetake;

  /// No description provided for @scanLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest face scan'**
  String get scanLatest;

  /// No description provided for @scanDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete scan'**
  String get scanDelete;

  /// No description provided for @scanDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete both photos and the measurements from this scan?'**
  String get scanDeleteBody;

  /// No description provided for @scanStorageError.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t access the encrypted scan. Please try again.'**
  String get scanStorageError;

  /// No description provided for @scanNotReady.
  ///
  /// In en, this message translates to:
  /// **'Wait for the camera preview, then try again.'**
  String get scanNotReady;

  /// No description provided for @scanCaptureError.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t check this photo. Try again.'**
  String get scanCaptureError;

  /// No description provided for @scanCameraBusy.
  ///
  /// In en, this message translates to:
  /// **'The camera is in use. Close other camera apps and retry.'**
  String get scanCameraBusy;

  /// No description provided for @scanCameraDisabled.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off. Turn it on in Android settings and retry.'**
  String get scanCameraDisabled;

  /// No description provided for @scanCameraTimeout.
  ///
  /// In en, this message translates to:
  /// **'The camera preview didn’t start in time. Retry to restart the camera.'**
  String get scanCameraTimeout;

  /// No description provided for @scanCameraFailed.
  ///
  /// In en, this message translates to:
  /// **'The front camera couldn’t start. Check camera access and retry.'**
  String get scanCameraFailed;

  /// No description provided for @scanAnalysisError.
  ///
  /// In en, this message translates to:
  /// **'Face analysis couldn’t start. Take the photo again.'**
  String get scanAnalysisError;

  /// No description provided for @scanNoFace.
  ///
  /// In en, this message translates to:
  /// **'Move into the guide so the camera can see your face.'**
  String get scanNoFace;

  /// No description provided for @scanManyFaces.
  ///
  /// In en, this message translates to:
  /// **'Keep only your face in the frame.'**
  String get scanManyFaces;

  /// No description provided for @scanTooFar.
  ///
  /// In en, this message translates to:
  /// **'Move the camera a little closer.'**
  String get scanTooFar;

  /// No description provided for @scanTooNear.
  ///
  /// In en, this message translates to:
  /// **'Move the camera a little farther away.'**
  String get scanTooNear;

  /// No description provided for @scanCenter.
  ///
  /// In en, this message translates to:
  /// **'Center your whole face inside the guide.'**
  String get scanCenter;

  /// No description provided for @scanPose.
  ///
  /// In en, this message translates to:
  /// **'Adjust your head position as shown above.'**
  String get scanPose;

  /// No description provided for @scanDark.
  ///
  /// In en, this message translates to:
  /// **'Face a brighter, even light.'**
  String get scanDark;

  /// No description provided for @scanBright.
  ///
  /// In en, this message translates to:
  /// **'Move away from glare or use softer light.'**
  String get scanBright;

  /// No description provided for @scanBlur.
  ///
  /// In en, this message translates to:
  /// **'Hold still, let the camera focus, and try again.'**
  String get scanBlur;

  /// No description provided for @scanLandmarks.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t measure the outline reliably. Uncover your face and take another photo.'**
  String get scanLandmarks;

  /// No description provided for @appearanceReport.
  ///
  /// In en, this message translates to:
  /// **'Appearance report'**
  String get appearanceReport;

  /// No description provided for @appearanceShapeEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated face shape'**
  String get appearanceShapeEstimate;

  /// No description provided for @scanCaptureTimeout.
  ///
  /// In en, this message translates to:
  /// **'This photo took too long. Tap Retry to restart the camera.'**
  String get scanCaptureTimeout;

  /// No description provided for @appearanceFour.
  ///
  /// In en, this message translates to:
  /// **'4 of 4 measures'**
  String get appearanceFour;

  /// No description provided for @appearanceThree.
  ///
  /// In en, this message translates to:
  /// **'3 of 4 measures'**
  String get appearanceThree;

  /// No description provided for @appearanceRatio.
  ///
  /// In en, this message translates to:
  /// **'Face ratio'**
  String get appearanceRatio;

  /// No description provided for @appearanceMultiplier.
  ///
  /// In en, this message translates to:
  /// **'{ratio}×'**
  String appearanceMultiplier(String ratio);

  /// No description provided for @appearanceRatioHint.
  ///
  /// In en, this message translates to:
  /// **'Height compared to width'**
  String get appearanceRatioHint;

  /// No description provided for @appearanceSpacing.
  ///
  /// In en, this message translates to:
  /// **'Eye spacing'**
  String get appearanceSpacing;

  /// No description provided for @appearanceSpacingHint.
  ///
  /// In en, this message translates to:
  /// **'Centre to centre, as a share of face width'**
  String get appearanceSpacingHint;

  /// No description provided for @appearanceSides.
  ///
  /// In en, this message translates to:
  /// **'Side difference'**
  String get appearanceSides;

  /// No description provided for @appearanceSidesHint.
  ///
  /// In en, this message translates to:
  /// **'How much left and right widths differ'**
  String get appearanceSidesHint;

  /// No description provided for @appearanceLower.
  ///
  /// In en, this message translates to:
  /// **'Lower width'**
  String get appearanceLower;

  /// No description provided for @appearanceLowerHint.
  ///
  /// In en, this message translates to:
  /// **'Width near the jaw compared to the cheeks'**
  String get appearanceLowerHint;

  /// No description provided for @appearanceMissing.
  ///
  /// In en, this message translates to:
  /// **'Not saved'**
  String get appearanceMissing;

  /// No description provided for @appearanceStyles.
  ///
  /// In en, this message translates to:
  /// **'Styles to try'**
  String get appearanceStyles;

  /// No description provided for @appearanceHome.
  ///
  /// In en, this message translates to:
  /// **'At home'**
  String get appearanceHome;

  /// No description provided for @appearanceSalon.
  ///
  /// In en, this message translates to:
  /// **'At the salon'**
  String get appearanceSalon;

  /// No description provided for @appearancePart.
  ///
  /// In en, this message translates to:
  /// **'Soft side part'**
  String get appearancePart;

  /// No description provided for @appearanceVolume.
  ///
  /// In en, this message translates to:
  /// **'Fuller sides'**
  String get appearanceVolume;

  /// No description provided for @appearanceTaper.
  ///
  /// In en, this message translates to:
  /// **'Textured taper'**
  String get appearanceTaper;

  /// No description provided for @appearanceRounded.
  ///
  /// In en, this message translates to:
  /// **'Rounded beard'**
  String get appearanceRounded;

  /// No description provided for @appearanceStubble.
  ///
  /// In en, this message translates to:
  /// **'Light stubble'**
  String get appearanceStubble;

  /// No description provided for @appearanceBoxed.
  ///
  /// In en, this message translates to:
  /// **'Short boxed beard'**
  String get appearanceBoxed;

  /// No description provided for @appearanceClean.
  ///
  /// In en, this message translates to:
  /// **'No beard'**
  String get appearanceClean;

  /// No description provided for @appearanceRoundFrames.
  ///
  /// In en, this message translates to:
  /// **'Round frames'**
  String get appearanceRoundFrames;

  /// No description provided for @appearanceWideFrames.
  ///
  /// In en, this message translates to:
  /// **'Wide frames'**
  String get appearanceWideFrames;

  /// No description provided for @appearanceSlimFrames.
  ///
  /// In en, this message translates to:
  /// **'Slim rectangles'**
  String get appearanceSlimFrames;

  /// No description provided for @appearanceNoFrames.
  ///
  /// In en, this message translates to:
  /// **'No glasses'**
  String get appearanceNoFrames;

  /// No description provided for @appearanceSalonPart.
  ///
  /// In en, this message translates to:
  /// **'Ask for soft layers around a side part.'**
  String get appearanceSalonPart;

  /// No description provided for @appearanceSalonVolume.
  ///
  /// In en, this message translates to:
  /// **'Ask to keep volume at the sides and less height on top.'**
  String get appearanceSalonVolume;

  /// No description provided for @appearanceSalonTaper.
  ///
  /// In en, this message translates to:
  /// **'Show the taper and ask to keep texture on top.'**
  String get appearanceSalonTaper;

  /// No description provided for @faceShapeOval.
  ///
  /// In en, this message translates to:
  /// **'Oval'**
  String get faceShapeOval;

  /// No description provided for @faceShapeRound.
  ///
  /// In en, this message translates to:
  /// **'Round'**
  String get faceShapeRound;

  /// No description provided for @faceShapeSquare.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get faceShapeSquare;

  /// No description provided for @faceShapeOblong.
  ///
  /// In en, this message translates to:
  /// **'Oblong'**
  String get faceShapeOblong;

  /// No description provided for @faceShapeHeart.
  ///
  /// In en, this message translates to:
  /// **'Heart-shaped'**
  String get faceShapeHeart;

  /// No description provided for @faceShapeDiamond.
  ///
  /// In en, this message translates to:
  /// **'Diamond-shaped'**
  String get faceShapeDiamond;

  /// No description provided for @faceShapeUncertain.
  ///
  /// In en, this message translates to:
  /// **'No clear match'**
  String get faceShapeUncertain;

  /// No description provided for @appearanceUncertainty.
  ///
  /// In en, this message translates to:
  /// **'Pose, expression and distance can change these estimates. Small differences between sides are common.'**
  String get appearanceUncertainty;

  /// No description provided for @appearanceReportBasis.
  ///
  /// In en, this message translates to:
  /// **'This report describes one saved photo. It is not a rating, diagnosis or attractiveness score.'**
  String get appearanceReportBasis;

  /// No description provided for @appearanceMeasureHint.
  ///
  /// In en, this message translates to:
  /// **'We compare both sides at five heights, using the midpoint between the eyes. Each difference is relative to the width at that height.'**
  String get appearanceMeasureHint;

  /// No description provided for @appearanceSuggestionNote.
  ///
  /// In en, this message translates to:
  /// **'Starting ideas only. Tap a style to change it for this visit.'**
  String get appearanceSuggestionNote;

  /// No description provided for @appearanceGeometry.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get appearanceGeometry;

  /// No description provided for @appearanceHeightRatio.
  ///
  /// In en, this message translates to:
  /// **'Face height ÷ width'**
  String get appearanceHeightRatio;

  /// No description provided for @appearanceEyeSpacing.
  ///
  /// In en, this message translates to:
  /// **'Eye spacing as a share of face width'**
  String get appearanceEyeSpacing;

  /// No description provided for @appearanceSideDifference.
  ///
  /// In en, this message translates to:
  /// **'Width difference across the midline'**
  String get appearanceSideDifference;

  /// No description provided for @appearanceEyeCenters.
  ///
  /// In en, this message translates to:
  /// **'Eye-centre distance as a share of midface width'**
  String get appearanceEyeCenters;

  /// No description provided for @appearanceLowerContour.
  ///
  /// In en, this message translates to:
  /// **'Lower contour width as a share of midface width'**
  String get appearanceLowerContour;

  /// No description provided for @appearanceBrowNoseSpan.
  ///
  /// In en, this message translates to:
  /// **'Brow line to nose base'**
  String get appearanceBrowNoseSpan;

  /// No description provided for @appearanceNoseChinSpan.
  ///
  /// In en, this message translates to:
  /// **'Nose base to chin'**
  String get appearanceNoseChinSpan;

  /// No description provided for @appearanceVerticalBasis.
  ///
  /// In en, this message translates to:
  /// **'These spans divide the brow-to-chin height. The hairline is outside the measurement.'**
  String get appearanceVerticalBasis;

  /// No description provided for @appearanceCoverageFull.
  ///
  /// In en, this message translates to:
  /// **'Landmarks available: contour, eyes, brow line and nose base.'**
  String get appearanceCoverageFull;

  /// No description provided for @appearanceCoveragePartial.
  ///
  /// In en, this message translates to:
  /// **'The contour and eyes were available. The vertical spans could not be measured.'**
  String get appearanceCoveragePartial;

  /// No description provided for @appearanceLegacyGeometry.
  ///
  /// In en, this message translates to:
  /// **'This older report uses one reference width for all five side comparisons. New scans use the width at each height.'**
  String get appearanceLegacyGeometry;

  /// No description provided for @appearanceSkinPlan.
  ///
  /// In en, this message translates to:
  /// **'Repeat one skincare step you already tolerate.'**
  String get appearanceSkinPlan;

  /// No description provided for @appearanceOpenRoutine.
  ///
  /// In en, this message translates to:
  /// **'Open skincare routine'**
  String get appearanceOpenRoutine;

  /// No description provided for @appearanceHair.
  ///
  /// In en, this message translates to:
  /// **'Hairstyle'**
  String get appearanceHair;

  /// No description provided for @appearanceBeard.
  ///
  /// In en, this message translates to:
  /// **'Beard'**
  String get appearanceBeard;

  /// No description provided for @appearanceGlasses.
  ///
  /// In en, this message translates to:
  /// **'Glasses'**
  String get appearanceGlasses;

  /// No description provided for @appearanceGrooming.
  ///
  /// In en, this message translates to:
  /// **'Grooming'**
  String get appearanceGrooming;

  /// No description provided for @appearanceHairSoft.
  ///
  /// In en, this message translates to:
  /// **'Sweep damp hair to one side and let it dry.'**
  String get appearanceHairSoft;

  /// No description provided for @appearanceHairWidth.
  ///
  /// In en, this message translates to:
  /// **'Lift the sides with your fingers as your hair dries.'**
  String get appearanceHairWidth;

  /// No description provided for @appearanceHairAngles.
  ///
  /// In en, this message translates to:
  /// **'Shape the top with your fingers and smooth the sides.'**
  String get appearanceHairAngles;

  /// No description provided for @appearanceBeardSoft.
  ///
  /// In en, this message translates to:
  /// **'Comb your beard down and round the corners.'**
  String get appearanceBeardSoft;

  /// No description provided for @appearanceBeardWidth.
  ///
  /// In en, this message translates to:
  /// **'Use the same short guard on cheeks and chin.'**
  String get appearanceBeardWidth;

  /// No description provided for @appearanceBeardAngles.
  ///
  /// In en, this message translates to:
  /// **'Keep the chin short and square off the edges.'**
  String get appearanceBeardAngles;

  /// No description provided for @appearanceGlassesSoft.
  ///
  /// In en, this message translates to:
  /// **'Smile in round frames to check they clear your cheeks.'**
  String get appearanceGlassesSoft;

  /// No description provided for @appearanceGlassesWidth.
  ///
  /// In en, this message translates to:
  /// **'Try wide frames and check for pressure at the temples.'**
  String get appearanceGlassesWidth;

  /// No description provided for @appearanceGlassesAngles.
  ///
  /// In en, this message translates to:
  /// **'Try slim frames and check that the bridge stays put.'**
  String get appearanceGlassesAngles;

  /// No description provided for @appearancePlan.
  ///
  /// In en, this message translates to:
  /// **'Your next 3 steps'**
  String get appearancePlan;

  /// No description provided for @appearancePlanAdvice.
  ///
  /// In en, this message translates to:
  /// **'Check the look in daylight before deciding.'**
  String get appearancePlanAdvice;

  /// No description provided for @progressWeek.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get progressWeek;

  /// No description provided for @progressMonth.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get progressMonth;

  /// No description provided for @progressCompleted.
  ///
  /// In en, this message translates to:
  /// **'Habits completed'**
  String get progressCompleted;

  /// No description provided for @progressPlanned.
  ///
  /// In en, this message translates to:
  /// **'Habits planned'**
  String get progressPlanned;

  /// No description provided for @progressActiveDays.
  ///
  /// In en, this message translates to:
  /// **'Days you completed a habit'**
  String get progressActiveDays;

  /// No description provided for @progressNoHabits.
  ///
  /// In en, this message translates to:
  /// **'Complete a habit in Today to start your progress report.'**
  String get progressNoHabits;

  /// No description provided for @progressNextFocus.
  ///
  /// In en, this message translates to:
  /// **'Pick one habit to repeat at a regular time this week.'**
  String get progressNextFocus;

  /// No description provided for @photoTimeline.
  ///
  /// In en, this message translates to:
  /// **'Private photo timeline'**
  String get photoTimeline;

  /// No description provided for @photoLoadOlder.
  ///
  /// In en, this message translates to:
  /// **'Load older scans'**
  String get photoLoadOlder;

  /// No description provided for @photoTimelineIntro.
  ///
  /// In en, this message translates to:
  /// **'Open a saved scan or choose two dates to compare the front photos.'**
  String get photoTimelineIntro;

  /// No description provided for @photoTimelineEmpty.
  ///
  /// In en, this message translates to:
  /// **'Saved scans will appear here.'**
  String get photoTimelineEmpty;

  /// No description provided for @photoOpenScan.
  ///
  /// In en, this message translates to:
  /// **'Open report'**
  String get photoOpenScan;

  /// No description provided for @photoCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare photos'**
  String get photoCompare;

  /// No description provided for @photoSelectPair.
  ///
  /// In en, this message translates to:
  /// **'Choose an earlier and a later scan.'**
  String get photoSelectPair;

  /// No description provided for @photoEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier scan'**
  String get photoEarlier;

  /// No description provided for @photoLater.
  ///
  /// In en, this message translates to:
  /// **'Later scan'**
  String get photoLater;

  /// No description provided for @photoCompareHint.
  ///
  /// In en, this message translates to:
  /// **'Move the slider to reveal each photo. Different lighting, expressions and angles can change what you see.'**
  String get photoCompareHint;

  /// No description provided for @routineTitle.
  ///
  /// In en, this message translates to:
  /// **'Skin routines'**
  String get routineTitle;

  /// No description provided for @routineIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose a few steps you can repeat. Follow product labels and stop using anything that irritates your skin.'**
  String get routineIntro;

  /// No description provided for @routineMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get routineMorning;

  /// No description provided for @routineEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get routineEvening;

  /// No description provided for @routineCleanse.
  ///
  /// In en, this message translates to:
  /// **'Gentle cleansing'**
  String get routineCleanse;

  /// No description provided for @routineMoisturize.
  ///
  /// In en, this message translates to:
  /// **'Moisturize'**
  String get routineMoisturize;

  /// No description provided for @routineSun.
  ///
  /// In en, this message translates to:
  /// **'Apply sunscreen as directed'**
  String get routineSun;

  /// No description provided for @routineFinish.
  ///
  /// In en, this message translates to:
  /// **'Mark routine done'**
  String get routineFinish;

  /// No description provided for @routineDoneToday.
  ///
  /// In en, this message translates to:
  /// **'Done for today'**
  String get routineDoneToday;

  /// No description provided for @routineError.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t update your routine. Try again.'**
  String get routineError;

  /// No description provided for @skinObservationTitle.
  ///
  /// In en, this message translates to:
  /// **'Skin appearance notes'**
  String get skinObservationTitle;

  /// No description provided for @skinObservationHint.
  ///
  /// In en, this message translates to:
  /// **'Record what you notice in similar lighting. This personal check-in is subjective and varies with lighting and products.'**
  String get skinObservationHint;

  /// No description provided for @skinAppearanceSame.
  ///
  /// In en, this message translates to:
  /// **'Looks similar to usual'**
  String get skinAppearanceSame;

  /// No description provided for @skinAppearanceDry.
  ///
  /// In en, this message translates to:
  /// **'Looks drier'**
  String get skinAppearanceDry;

  /// No description provided for @skinAppearanceShiny.
  ///
  /// In en, this message translates to:
  /// **'Looks shinier'**
  String get skinAppearanceShiny;

  /// No description provided for @skinAppearanceUneven.
  ///
  /// In en, this message translates to:
  /// **'Tone looks less even'**
  String get skinAppearanceUneven;

  /// No description provided for @skinAppearanceUnsure.
  ///
  /// In en, this message translates to:
  /// **'Hard to tell'**
  String get skinAppearanceUnsure;

  /// No description provided for @skinObservationDelete.
  ///
  /// In en, this message translates to:
  /// **'Remove today’s note'**
  String get skinObservationDelete;

  /// No description provided for @skinRecentObservations.
  ///
  /// In en, this message translates to:
  /// **'Recent appearance notes'**
  String get skinRecentObservations;

  /// No description provided for @aurenScore.
  ///
  /// In en, this message translates to:
  /// **'Auren Score'**
  String get aurenScore;

  /// No description provided for @aurenScoreHint.
  ///
  /// In en, this message translates to:
  /// **'Based on habit completion over the last 28 days.'**
  String get aurenScoreHint;

  /// No description provided for @aurenScoreHabitOnly.
  ///
  /// In en, this message translates to:
  /// **'Habit-only: scans, photos and appearance notes never change this score.'**
  String get aurenScoreHabitOnly;

  /// No description provided for @habitRankBronze.
  ///
  /// In en, this message translates to:
  /// **'Bronze'**
  String get habitRankBronze;

  /// No description provided for @habitRankSilver.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get habitRankSilver;

  /// No description provided for @habitRankGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get habitRankGold;

  /// No description provided for @habitRankPlatinum.
  ///
  /// In en, this message translates to:
  /// **'Platinum'**
  String get habitRankPlatinum;

  /// No description provided for @habitRankDiamond.
  ///
  /// In en, this message translates to:
  /// **'Diamond'**
  String get habitRankDiamond;

  /// No description provided for @habitRankMaster.
  ///
  /// In en, this message translates to:
  /// **'Master'**
  String get habitRankMaster;

  /// No description provided for @dailyHabitChallenge.
  ///
  /// In en, this message translates to:
  /// **'Daily challenge'**
  String get dailyHabitChallenge;

  /// No description provided for @dailyHabitChallengeHint.
  ///
  /// In en, this message translates to:
  /// **'Complete one habit from today’s plan.'**
  String get dailyHabitChallengeHint;

  /// No description provided for @weeklyHabitChallenge.
  ///
  /// In en, this message translates to:
  /// **'Weekly challenge'**
  String get weeklyHabitChallenge;

  /// No description provided for @weeklyHabitChallengeHint.
  ///
  /// In en, this message translates to:
  /// **'Complete a habit on three different days this week.'**
  String get weeklyHabitChallengeHint;

  /// No description provided for @seasonHabitChallenge.
  ///
  /// In en, this message translates to:
  /// **'Monthly season'**
  String get seasonHabitChallenge;

  /// No description provided for @seasonHabitChallengeHint.
  ///
  /// In en, this message translates to:
  /// **'Complete a habit on twelve different days this month.'**
  String get seasonHabitChallengeHint;

  /// No description provided for @challengeComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get challengeComplete;

  /// No description provided for @shareHabitCard.
  ///
  /// In en, this message translates to:
  /// **'Share progress card'**
  String get shareHabitCard;

  /// No description provided for @shareHabitError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t share the card on this device.'**
  String get shareHabitError;

  /// No description provided for @shareHabitPreviewHint.
  ///
  /// In en, this message translates to:
  /// **'This card includes your habit score and rank. It leaves out your name, photos and measurements.'**
  String get shareHabitPreviewHint;

  /// No description provided for @profileCustomize.
  ///
  /// In en, this message translates to:
  /// **'Customize profile'**
  String get profileCustomize;

  /// No description provided for @profileAvatar.
  ///
  /// In en, this message translates to:
  /// **'Choose an avatar'**
  String get profileAvatar;

  /// No description provided for @profileAvatarStar.
  ///
  /// In en, this message translates to:
  /// **'Star'**
  String get profileAvatarStar;

  /// No description provided for @profileAvatarMoon.
  ///
  /// In en, this message translates to:
  /// **'Moon'**
  String get profileAvatarMoon;

  /// No description provided for @profileAvatarLeaf.
  ///
  /// In en, this message translates to:
  /// **'Leaf'**
  String get profileAvatarLeaf;

  /// No description provided for @profileAvatarPeak.
  ///
  /// In en, this message translates to:
  /// **'Mountain'**
  String get profileAvatarPeak;

  /// No description provided for @profileSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save your profile. Try again.'**
  String get profileSaveError;

  /// No description provided for @premiumTitle.
  ///
  /// In en, this message translates to:
  /// **'AurenMax Premium'**
  String get premiumTitle;

  /// No description provided for @premiumPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview plans'**
  String get premiumPreview;

  /// No description provided for @premiumPreviewNote.
  ///
  /// In en, this message translates to:
  /// **'This is a preview. Purchases and subscriptions are unavailable here.'**
  String get premiumPreviewNote;

  /// No description provided for @premiumCurrent.
  ///
  /// In en, this message translates to:
  /// **'Your current plan'**
  String get premiumCurrent;

  /// No description provided for @premiumFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get premiumFree;

  /// No description provided for @premiumTier.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premiumTier;

  /// No description provided for @premiumFreeHabits.
  ///
  /// In en, this message translates to:
  /// **'Daily habits, routines and challenges'**
  String get premiumFreeHabits;

  /// No description provided for @premiumFreePhotos.
  ///
  /// In en, this message translates to:
  /// **'Private face scans, style advice and photo comparison'**
  String get premiumFreePhotos;

  /// No description provided for @premiumFreeControl.
  ///
  /// In en, this message translates to:
  /// **'Local storage and photo deletion'**
  String get premiumFreeControl;

  /// No description provided for @premiumPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned Premium features'**
  String get premiumPlanned;

  /// No description provided for @premiumPlannedUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available in this build'**
  String get premiumPlannedUnavailable;

  /// No description provided for @premiumMoreStyle.
  ///
  /// In en, this message translates to:
  /// **'More styling options and exportable reports'**
  String get premiumMoreStyle;

  /// No description provided for @premiumDeepCoach.
  ///
  /// In en, this message translates to:
  /// **'Optional extended coaching with your consent'**
  String get premiumDeepCoach;

  /// No description provided for @premiumNoAccount.
  ///
  /// In en, this message translates to:
  /// **'The current app works without an account.'**
  String get premiumNoAccount;

  /// No description provided for @premiumBack.
  ///
  /// In en, this message translates to:
  /// **'Back to AurenMax'**
  String get premiumBack;

  /// No description provided for @wellbeingResources.
  ///
  /// In en, this message translates to:
  /// **'Wellbeing support'**
  String get wellbeingResources;

  /// No description provided for @wellbeingResourcesHint.
  ///
  /// In en, this message translates to:
  /// **'Local support for difficult moments.'**
  String get wellbeingResourcesHint;

  /// No description provided for @wellbeingIntro.
  ///
  /// In en, this message translates to:
  /// **'Everyone goes through hard times. You deserve support without judgement.'**
  String get wellbeingIntro;

  /// No description provided for @wellbeingEmergencyTitle.
  ///
  /// In en, this message translates to:
  /// **'If it is an emergency'**
  String get wellbeingEmergencyTitle;

  /// No description provided for @wellbeingEmergencyBody.
  ///
  /// In en, this message translates to:
  /// **'If you might hurt yourself or someone else, call your local emergency number now or go to the nearest emergency department. Stay with someone you trust.'**
  String get wellbeingEmergencyBody;

  /// No description provided for @wellbeingTrustedTitle.
  ///
  /// In en, this message translates to:
  /// **'Someone you trust'**
  String get wellbeingTrustedTitle;

  /// No description provided for @wellbeingTrustedBody.
  ///
  /// In en, this message translates to:
  /// **'Saying it out loud can make the load lighter. Consider talking to a friend, family member or someone you trust.'**
  String get wellbeingTrustedBody;

  /// No description provided for @wellbeingProfessionalTitle.
  ///
  /// In en, this message translates to:
  /// **'Professional support'**
  String get wellbeingProfessionalTitle;

  /// No description provided for @wellbeingProfessionalBody.
  ///
  /// In en, this message translates to:
  /// **'A doctor, psychologist or qualified counsellor can help. AurenMax does not replace medical or mental-health care.'**
  String get wellbeingProfessionalBody;

  /// No description provided for @wellbeingFoodTitle.
  ///
  /// In en, this message translates to:
  /// **'Food and body image'**
  String get wellbeingFoodTitle;

  /// No description provided for @wellbeingFoodBody.
  ///
  /// In en, this message translates to:
  /// **'If thoughts about food, weight or appearance take up a lot of your day, a qualified professional can support you. Avoid extreme diets and do not blame yourself.'**
  String get wellbeingFoodBody;

  /// No description provided for @wellbeingEverydayTitle.
  ///
  /// In en, this message translates to:
  /// **'Small steps today'**
  String get wellbeingEverydayTitle;

  /// No description provided for @wellbeingEverydayBody.
  ///
  /// In en, this message translates to:
  /// **'Try to sleep, eat regularly and move a little. A pause now is better than another scan or measurement.'**
  String get wellbeingEverydayBody;

  /// No description provided for @wellbeingResourcesNote.
  ///
  /// In en, this message translates to:
  /// **'This screen offers general support, not a diagnosis or treatment. The app does not send this information anywhere.'**
  String get wellbeingResourcesNote;

  /// No description provided for @wellbeingCheckInTitle.
  ///
  /// In en, this message translates to:
  /// **'Let’s pause for a moment'**
  String get wellbeingCheckInTitle;

  /// No description provided for @wellbeingCheckInBody.
  ///
  /// In en, this message translates to:
  /// **'You have tried to scan several times today. Another result will not help right now. Take a break and come back tomorrow if you still want to.'**
  String get wellbeingCheckInBody;

  /// No description provided for @wellbeingLearnMore.
  ///
  /// In en, this message translates to:
  /// **'Get support'**
  String get wellbeingLearnMore;

  /// No description provided for @wellbeingImOkay.
  ///
  /// In en, this message translates to:
  /// **'I’m okay'**
  String get wellbeingImOkay;

  /// No description provided for @wellbeingHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Wellbeing history'**
  String get wellbeingHistoryTitle;

  /// No description provided for @wellbeingHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Signals from repeated scans or difficult coach messages stay on this device. You can delete them at any time.'**
  String get wellbeingHistoryBody;

  /// No description provided for @wellbeingRetentionNote.
  ///
  /// In en, this message translates to:
  /// **'Scan attempts and check-ins expire after 24 hours. Coach safety signals expire after 7 days. The app clears expired data at startup and on return.'**
  String get wellbeingRetentionNote;

  /// No description provided for @wellbeingDeleteHistory.
  ///
  /// In en, this message translates to:
  /// **'Delete wellbeing history'**
  String get wellbeingDeleteHistory;

  /// No description provided for @wellbeingDeleteHistoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete wellbeing signals and scan attempt times? To delete messages, use Clear chat in Coach. The scan cooldown uses the time of the last saved scan.'**
  String get wellbeingDeleteHistoryConfirm;

  /// No description provided for @wellbeingDeleteHistoryDone.
  ///
  /// In en, this message translates to:
  /// **'Wellbeing history deleted.'**
  String get wellbeingDeleteHistoryDone;

  /// No description provided for @wellbeingDeleteHistoryError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t delete wellbeing history. Try again.'**
  String get wellbeingDeleteHistoryError;

  /// No description provided for @coachDistress.
  ///
  /// In en, this message translates to:
  /// **'Thank you for saying that. What you feel matters, and you do not have to carry it alone. If it feels too heavy, talk to someone you trust or a professional. If you think about hurting yourself, contact your local emergency services.'**
  String get coachDistress;

  /// No description provided for @remindersPaused.
  ///
  /// In en, this message translates to:
  /// **'Some saved reminders are paused. Change their times or turn them off to clear this message.'**
  String get remindersPaused;

  /// No description provided for @reminderScheduleError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t update notifications. Reopen the app or try changing the reminder again.'**
  String get reminderScheduleError;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @backLabel.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backLabel;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String stepOf(String step, String total);

  /// No description provided for @onboardingPrivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Private by design'**
  String get onboardingPrivateTitle;

  /// No description provided for @onboardingPrivateBody.
  ///
  /// In en, this message translates to:
  /// **'Plans, scans and photos stay encrypted on your phone.'**
  String get onboardingPrivateBody;

  /// No description provided for @onboardingHabitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Simple daily habits'**
  String get onboardingHabitsTitle;

  /// No description provided for @onboardingHabitsBody.
  ///
  /// In en, this message translates to:
  /// **'One short plan, water and sleep, and a streak you can keep.'**
  String get onboardingHabitsBody;

  /// No description provided for @onboardingProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'See your progress'**
  String get onboardingProgressTitle;

  /// No description provided for @onboardingProgressBody.
  ///
  /// In en, this message translates to:
  /// **'XP, habit ranks and private scan reports without pressure.'**
  String get onboardingProgressBody;

  /// No description provided for @profileEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEdit;

  /// No description provided for @profileBanner.
  ///
  /// In en, this message translates to:
  /// **'Choose a banner'**
  String get profileBanner;

  /// No description provided for @profileAvatarFlame.
  ///
  /// In en, this message translates to:
  /// **'Flame'**
  String get profileAvatarFlame;

  /// No description provided for @profileAvatarCrown.
  ///
  /// In en, this message translates to:
  /// **'Crown'**
  String get profileAvatarCrown;

  /// No description provided for @profileBannerAurora.
  ///
  /// In en, this message translates to:
  /// **'Aurora'**
  String get profileBannerAurora;

  /// No description provided for @profileBannerEmber.
  ///
  /// In en, this message translates to:
  /// **'Ember'**
  String get profileBannerEmber;

  /// No description provided for @profileBannerTide.
  ///
  /// In en, this message translates to:
  /// **'Tide'**
  String get profileBannerTide;

  /// No description provided for @profileBannerMidnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get profileBannerMidnight;

  /// No description provided for @profileLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String profileLevel(String level);

  /// No description provided for @profileLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get profileLevelLabel;

  /// No description provided for @profileTotalXp.
  ///
  /// In en, this message translates to:
  /// **'Total XP'**
  String get profileTotalXp;

  /// No description provided for @profileRank.
  ///
  /// In en, this message translates to:
  /// **'Current rank'**
  String get profileRank;

  /// No description provided for @profileStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get profileStreak;

  /// No description provided for @rankProgression.
  ///
  /// In en, this message translates to:
  /// **'Rank progression'**
  String get rankProgression;

  /// No description provided for @lifetimeRank.
  ///
  /// In en, this message translates to:
  /// **'Lifetime habit rank'**
  String get lifetimeRank;

  /// No description provided for @rankLoadError.
  ///
  /// In en, this message translates to:
  /// **'Your rank could not be loaded.'**
  String get rankLoadError;

  /// No description provided for @rankProgressionHint.
  ///
  /// In en, this message translates to:
  /// **'Each day you earn task XP counts once toward your lifetime rank. Scans and appearance never affect it.'**
  String get rankProgressionHint;

  /// No description provided for @rankLegend.
  ///
  /// In en, this message translates to:
  /// **'Legend'**
  String get rankLegend;

  /// No description provided for @rankNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {rank}'**
  String rankNext(String rank);

  /// No description provided for @rankCredits.
  ///
  /// In en, this message translates to:
  /// **'Task XP {xp} · Credited days {days}'**
  String rankCredits(String xp, String days);

  /// No description provided for @rankNextRequirement.
  ///
  /// In en, this message translates to:
  /// **'Requires {xp} XP and {days} credited days'**
  String rankNextRequirement(String xp, String days);

  /// No description provided for @rankRemaining.
  ///
  /// In en, this message translates to:
  /// **'XP left {xp} · Days left {days}'**
  String rankRemaining(String xp, String days);

  /// No description provided for @rankTop.
  ///
  /// In en, this message translates to:
  /// **'Top rank reached.'**
  String get rankTop;

  /// No description provided for @achievementsLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get achievementsLocked;

  /// No description provided for @achievementsUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get achievementsUnlocked;

  /// No description provided for @achievementsShowAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get achievementsShowAll;

  /// No description provided for @profileMembership.
  ///
  /// In en, this message translates to:
  /// **'Membership'**
  String get profileMembership;

  /// No description provided for @profileFreePlanHint.
  ///
  /// In en, this message translates to:
  /// **'All core features are included offline, with no account.'**
  String get profileFreePlanHint;

  /// No description provided for @profileSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettings;

  /// No description provided for @profilePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy and data'**
  String get profilePrivacy;

  /// No description provided for @profilePrivacyLocal.
  ///
  /// In en, this message translates to:
  /// **'Your profile, plans, scans, chat and wellbeing signals stay encrypted on this phone. There is no account or cloud sync.'**
  String get profilePrivacyLocal;

  /// No description provided for @profileDailyCare.
  ///
  /// In en, this message translates to:
  /// **'Daily care'**
  String get profileDailyCare;

  /// No description provided for @communityEntry.
  ///
  /// In en, this message translates to:
  /// **'Community & challenges'**
  String get communityEntry;

  /// No description provided for @communityEntryHint.
  ///
  /// In en, this message translates to:
  /// **'Local challenges, leaderboards and profile previews'**
  String get communityEntryHint;

  /// No description provided for @communityTitle.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get communityTitle;

  /// No description provided for @communityIntro.
  ///
  /// In en, this message translates to:
  /// **'Local challenges and honest previews. Online features are not connected in this build.'**
  String get communityIntro;

  /// No description provided for @communityPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get communityPreview;

  /// No description provided for @communityUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get communityUnavailable;

  /// No description provided for @communityNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get communityNotConnected;

  /// No description provided for @leaderboardGlobalTitle.
  ///
  /// In en, this message translates to:
  /// **'Global XP leaderboard'**
  String get leaderboardGlobalTitle;

  /// No description provided for @leaderboardGlobalHint.
  ///
  /// In en, this message translates to:
  /// **'Planned for opt-in members ranked by verified habit XP.'**
  String get leaderboardGlobalHint;

  /// No description provided for @leaderboardWeeklyTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly leaderboard'**
  String get leaderboardWeeklyTitle;

  /// No description provided for @leaderboardWeeklyHint.
  ///
  /// In en, this message translates to:
  /// **'This device counts task XP from Monday to Sunday in local time. A future online leaderboard would use server-verified XP and UTC weeks.'**
  String get leaderboardWeeklyHint;

  /// No description provided for @leaderboardUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No accounts or online service are connected, so no other members are shown here.'**
  String get leaderboardUnavailable;

  /// No description provided for @leaderboardYourTotalXp.
  ///
  /// In en, this message translates to:
  /// **'Your XP on this device'**
  String get leaderboardYourTotalXp;

  /// No description provided for @leaderboardYourWeekXp.
  ///
  /// In en, this message translates to:
  /// **'Your local weekly XP'**
  String get leaderboardYourWeekXp;

  /// No description provided for @weeklyChallengesTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly challenges'**
  String get weeklyChallengesTitle;

  /// No description provided for @weeklyChallengesHint.
  ///
  /// In en, this message translates to:
  /// **'Real progress from your habits on this phone.'**
  String get weeklyChallengesHint;

  /// No description provided for @publicProfilePreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Public profile preview'**
  String get publicProfilePreviewTitle;

  /// No description provided for @publicProfilePreviewNote.
  ///
  /// In en, this message translates to:
  /// **'Preview on this device only. Public profiles and online sharing are not available yet, and nothing leaves your phone.'**
  String get publicProfilePreviewNote;

  /// No description provided for @publicProfileNameFallback.
  ///
  /// In en, this message translates to:
  /// **'AurenMax member'**
  String get publicProfileNameFallback;

  /// No description provided for @appearanceRankTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance Rank'**
  String get appearanceRankTitle;

  /// No description provided for @appearanceRankNote.
  ///
  /// In en, this message translates to:
  /// **'Concept preview only. AurenMax does not rate attractiveness or rank people by appearance. This feature is unavailable, and habit ranks never use scans or photos.'**
  String get appearanceRankNote;

  /// No description provided for @appearanceRankConcept.
  ///
  /// In en, this message translates to:
  /// **'Concept'**
  String get appearanceRankConcept;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'es', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
