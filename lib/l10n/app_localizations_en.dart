// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSystem => 'Phone language';

  @override
  String get languageNote => 'The app changes language right away.';

  @override
  String get today => 'Today';

  @override
  String get scan => 'Scan';

  @override
  String get coach => 'Coach';

  @override
  String get progress => 'Progress';

  @override
  String get me => 'Me';

  @override
  String get scanPlaceholder => 'Scan Screen Placeholder';

  @override
  String get progressPlaceholder => 'Progress Screen Placeholder';

  @override
  String get databaseError => 'AurenMax could not open its secure database.';

  @override
  String get startupError => 'AurenMax could not finish starting.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get retry => 'Retry';

  @override
  String get pageMissing => 'Page not found';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get continueLabel => 'Continue';

  @override
  String get planError => 'Your plan could not be loaded.';

  @override
  String earnedXp(String xp) {
    return '+$xp XP';
  }

  @override
  String newLevel(String level) {
    return 'Level $level!';
  }

  @override
  String achievementAward(String title) {
    return 'Achievement: $title';
  }

  @override
  String get summarySeparator => '  ·  ';

  @override
  String get markDone => 'Mark done';

  @override
  String get markPending => 'Mark as not done';

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String namedGreeting(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String planCounts(String done, String total) {
    return '$done of $total done';
  }

  @override
  String get planComplete => 'All done for today. Nice work.';

  @override
  String get taskDetailsHint => 'Tap a task to see why it matters.';

  @override
  String get taskUnavailable => 'Task details unavailable';

  @override
  String streakDays(int days, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$number day streak',
    );
    return '$_temp0';
  }

  @override
  String xpProgress(String current, String target, String level) {
    return 'XP $current / $target · Level $level';
  }

  @override
  String get achievements => 'Achievements';

  @override
  String achievementsUnlockedCount(String unlocked, String total) {
    return '$unlocked of $total unlocked';
  }

  @override
  String get achievementsEmpty => 'Complete a habit to start unlocking badges.';

  @override
  String get water => 'Water';

  @override
  String waterCount(String amount, String goal) {
    return '$amount / $goal ml';
  }

  @override
  String addWater(String amount) {
    return '+ $amount ml';
  }

  @override
  String get undo => 'Undo';

  @override
  String get week => 'This week';

  @override
  String waterGoal(String goal) {
    return 'Daily goal: $goal ml';
  }

  @override
  String get lowerGoal => 'Lower goal';

  @override
  String get raiseGoal => 'Raise goal';

  @override
  String get sleep => 'Sleep';

  @override
  String bedtime(String time) {
    return 'Bedtime $time';
  }

  @override
  String wake(String time) {
    return 'Wake $time';
  }

  @override
  String get sleepQuality => 'How did you sleep? (optional)';

  @override
  String get saveSleep => 'Save sleep';

  @override
  String get sleepSaved => 'Sleep saved';

  @override
  String get sleepTimesError => 'Check your times';

  @override
  String get welcome => 'Welcome to AurenMax';

  @override
  String get welcomeBody =>
      'Your private self-improvement coach. Your data stays on your phone, encrypted. For adults (18+) only.';

  @override
  String get getStarted => 'Get started';

  @override
  String get birthYear => 'Birth year';

  @override
  String get consentTitle => 'Before we start';

  @override
  String get consentInstructions => 'Please read and accept all three.';

  @override
  String get consentPrivacy =>
      'My stored data stays encrypted on this phone. In a development build, coach messages can be sent to a developer’s local AI model.';

  @override
  String get consentMedical =>
      'AurenMax is not a medical service. It does not diagnose or treat anything.';

  @override
  String get consentEstimates =>
      'Scores and AI results are rough estimates, not facts.';

  @override
  String get onboardingSaveError =>
      'We couldn’t save your setup. Your entries are still here. Try again.';

  @override
  String get consentMissing => 'Please accept all three consents.';

  @override
  String get aboutYou => 'About you';

  @override
  String get profileOptional => 'Optional. You can change all of this later.';

  @override
  String get finish => 'Finish';

  @override
  String get nickname => 'Nickname';

  @override
  String get chooseGoals => 'What do you want to work on?';

  @override
  String get skin => 'Skin';

  @override
  String get hair => 'Hair';

  @override
  String get grooming => 'Grooming';

  @override
  String get fitness => 'Fitness';

  @override
  String get confidence => 'Confidence';

  @override
  String get adultsOnly => 'AurenMax is 18+ only';

  @override
  String get underAgeBody =>
      'You must be 18 or older to use this app. Nothing was saved.';

  @override
  String get coachSleepPrompt => 'How can I sleep better?';

  @override
  String get coachWaterPrompt => 'Help me drink more water';

  @override
  String get coachMorningPrompt => 'A simple morning routine';

  @override
  String get coachUnavailable =>
      'Can\'t reach the AI model. Check that it is running.';

  @override
  String get coachModelMissing => 'The AI model isn\'t installed.';

  @override
  String get coachTimeout => 'The coach took too long.';

  @override
  String get coachBadResponse => 'Something went wrong with the reply.';

  @override
  String get deleteChatTitle => 'Delete this chat?';

  @override
  String get deleteChatBody =>
      'This deletes all messages and their derived Coach safety signals from this phone.';

  @override
  String get yourCoach => 'Your coach';

  @override
  String get coachTopics => 'Ask about sleep, water, routines or habits.';

  @override
  String get coachNotEnabled =>
      'The coach isn\'t available in this version yet.';

  @override
  String get thinking => 'Thinking...';

  @override
  String get deleteChat => 'Delete chat';

  @override
  String get noReply => 'No reply yet.';

  @override
  String get coachDarijaUnclear =>
      'I’m not sure I understood your Darija in Latin letters. Could you rephrase it in English, French, or Arabic script? Those are better supported.';

  @override
  String get coachNextStepQuestion =>
      'What’s the main thing getting in the way right now?';

  @override
  String get coachDisclaimer => 'AI can be wrong. Not medical advice.';

  @override
  String get coachMessage => 'Message your coach';

  @override
  String get stop => 'Stop';

  @override
  String get send => 'Send';

  @override
  String get crisisReply =>
      'I\'m glad you said something, and I\'m sorry it feels this heavy. I\'m an app, so I can\'t help in an emergency. Please contact your local emergency number or a doctor now, and tell someone you trust so you are not alone with this. If you might act on these thoughts, go to the nearest emergency department.';

  @override
  String get dailyPlan => 'Daily plan';

  @override
  String get reminderWater => 'Water break';

  @override
  String get reminderSleep => 'Wind down';

  @override
  String reminderLimit(String count) {
    return 'You can have at most $count reminders a day.';
  }

  @override
  String reminderTooClose(String name) {
    return '$name is inside or too close to your quiet hours. Leave more than one hour before they start.';
  }

  @override
  String get notificationPermission => 'Allow notifications?';

  @override
  String notificationPrimer(String count) {
    return 'AurenMax sends at most $count gentle reminders a day, planned outside your quiet hours. You can turn them off any time.';
  }

  @override
  String get notNow => 'Not now';

  @override
  String get allow => 'Allow';

  @override
  String get notificationsOff =>
      'Notifications are off for AurenMax. Turn them on in Android settings, then try again.';

  @override
  String get reminders => 'Reminders';

  @override
  String reminderSummary(String count) {
    return 'At most $count a day. Android may delay reminders, and the app skips late reminders during quiet hours.';
  }

  @override
  String get quietHours => 'Quiet hours';

  @override
  String quietFrom(String time) {
    return 'From $time';
  }

  @override
  String quietTo(String time) {
    return 'To $time';
  }

  @override
  String get planNotificationTitle => 'Your plan for today';

  @override
  String get planNotificationBody =>
      'Open AurenMax to see today\'s small steps.';

  @override
  String get waterNotificationBody =>
      'A glass of water now keeps today\'s goal easy.';

  @override
  String get sleepNotificationBody =>
      'A good moment to start winding down for tonight.';

  @override
  String get reminderChannelDescription =>
      'Gentle daily reminders from AurenMax';

  @override
  String get taskWaterTitle => 'Drink water through the day';

  @override
  String get taskWaterWhy =>
      'Keep a bottle nearby and sip regularly. Easy habit, big payoff.';

  @override
  String get taskSkinMorningTitle => 'Morning skin routine';

  @override
  String get taskSkinMorningWhy =>
      'Cleanse and moisturize. A simple routine done daily beats a complicated one done rarely.';

  @override
  String get taskSkinEveningTitle => 'Evening skin routine';

  @override
  String get taskSkinEveningWhy =>
      'Wash off the day before bed. Keep it simple and consistent.';

  @override
  String get taskSkinSunscreenTitle => 'Apply sunscreen';

  @override
  String get taskSkinSunscreenWhy =>
      'Daily sun protection is a basic habit for healthy-looking skin.';

  @override
  String get taskHairScalpTitle => '2-minute scalp massage';

  @override
  String get taskHairScalpWhy =>
      'A tiny habit that helps you stay consistent with hair care.';

  @override
  String get taskHairStyleTitle => 'Style your hair on purpose';

  @override
  String get taskHairStyleWhy =>
      'Take two minutes to style it before you leave the house.';

  @override
  String get taskGroomingCheckTitle => '5-minute grooming check';

  @override
  String get taskGroomingCheckWhy =>
      'Nails, beard or face, eyebrows. Small details are noticed.';

  @override
  String get taskGroomingTeethTitle => 'Brush and floss';

  @override
  String get taskGroomingTeethWhy => 'Oral care is the easiest grooming win.';

  @override
  String get taskFitnessWalkTitle => '20-minute walk';

  @override
  String get taskFitnessWalkWhy =>
      'Light movement every day adds up over weeks.';

  @override
  String get taskFitnessPostureTitle => '10-minute posture routine';

  @override
  String get taskFitnessPostureWhy =>
      'Stretch your chest and strengthen your upper back.';

  @override
  String get taskFitnessStrengthTitle => '15-minute bodyweight workout';

  @override
  String get taskFitnessStrengthWhy =>
      'Short sessions you actually do beat long ones you skip.';

  @override
  String get taskSleepScreensOffTitle => 'Screens off 30 minutes before bed';

  @override
  String get taskSleepScreensOffWhy =>
      'A calm wind-down makes it easier to fall asleep.';

  @override
  String get taskSleepFixedTimeTitle => 'Go to bed at your set time';

  @override
  String get taskSleepFixedTimeWhy =>
      'A regular schedule is the base of good sleep.';

  @override
  String get taskConfidenceWinTitle => 'Write down one thing you did well';

  @override
  String get taskConfidenceWinWhy =>
      'Noticing your wins builds confidence step by step.';

  @override
  String get taskConfidenceStretchTitle =>
      'Do one small thing outside your comfort zone';

  @override
  String get taskConfidenceStretchWhy =>
      'Small brave actions grow into real confidence.';

  @override
  String get achievementFirstStepTitle => 'First step';

  @override
  String get achievementFirstStepWhy => 'Complete your first task.';

  @override
  String get achievementStreak3Title => '3-day streak';

  @override
  String get achievementStreak3Why => 'Be active 3 days in a row.';

  @override
  String get achievementStreak7Title => '7-day streak';

  @override
  String get achievementStreak7Why => 'Be active 7 days in a row.';

  @override
  String get achievementStreak30Title => '30-day streak';

  @override
  String get achievementStreak30Why => 'Be active 30 days in a row.';

  @override
  String get achievementTasks10Title => '10 tasks';

  @override
  String get achievementTasks10Why => 'Complete 10 tasks.';

  @override
  String get achievementTasks50Title => '50 tasks';

  @override
  String get achievementTasks50Why => 'Complete 50 tasks.';

  @override
  String get achievementPerfectDayTitle => 'Perfect day';

  @override
  String get achievementPerfectDayWhy => 'Complete every task of a day.';

  @override
  String get achievementLevel5Title => 'Level 5';

  @override
  String get achievementLevel5Why => 'Reach level 5.';

  @override
  String get previewTheme => 'Theme Preview';

  @override
  String get previewTypography => 'Typography';

  @override
  String get previewH1 => 'H1 (28px)';

  @override
  String get previewCoach => 'AurenMax Coach';

  @override
  String get previewH2 => 'H2 (20px)';

  @override
  String get previewFocus => 'Your Daily Focus';

  @override
  String get previewLarge => 'Body Large (16px)';

  @override
  String get previewReading =>
      'This is how the primary reading text looks in the app.';

  @override
  String get previewMedium => 'Body Medium (14px)';

  @override
  String get previewSecondary =>
      'Secondary text used for hints and descriptions.';

  @override
  String get previewSmall => 'Label Small (12px)';

  @override
  String get previewMetric => 'METRIC LABEL';

  @override
  String get previewColors => 'Colors';

  @override
  String get previewAccent => 'Accent (Electric Violet)';

  @override
  String get previewBackground => 'Background';

  @override
  String get previewSurface => 'Surface';

  @override
  String get previewVariant => 'Surface Variant';

  @override
  String get previewSuccess => 'Success';

  @override
  String get previewWarning => 'Warning';

  @override
  String get previewError => 'Error';

  @override
  String get previewComponents => 'Components';

  @override
  String get previewCard => 'Card Component';

  @override
  String get previewCorners => 'Using surface color and 24px corners.';

  @override
  String get previewAction => 'Primary Action Button';

  @override
  String get birthDateTitle => 'What is your date of birth?';

  @override
  String get birthDateBody =>
      'AurenMax is for people 18 and older. We check your full date and store only the year and your adult confirmation.';

  @override
  String get birthDateRecheck =>
      'Confirm your date of birth to continue using your existing profile.';

  @override
  String get birthMonth => 'Month';

  @override
  String get birthDay => 'Day';

  @override
  String get invalidBirthDate => 'Enter a valid birth date.';

  @override
  String get retryBirthDate => 'Entered the wrong date?';

  @override
  String get resetData => 'Erase local data';

  @override
  String get resetTitle => 'Permanently erase local data?';

  @override
  String get resetBody =>
      'This erases your profile, plans, chat, coach memories, trackers, scans, photos, wellbeing data and settings on this phone. You will start over. This cannot be undone.';

  @override
  String get resetFailed => 'The reset could not finish. Try again.';

  @override
  String get coachAdultOnly =>
      'AurenMax is for adults. You can talk with a trusted adult if you need support.';

  @override
  String get coachRestrictive =>
      'I can help with everyday habits. For worries about food, weight or exercise, a qualified professional can offer support tailored to you.';

  @override
  String get coachAppearance =>
      'I can help you build a routine that feels manageable. If how you feel about your appearance is weighing on you, consider talking with someone you trust.';

  @override
  String get coachMedical =>
      'A healthcare professional can help you assess symptoms or decide on treatment.';

  @override
  String get coachRanking =>
      'I can suggest a grooming or confidence habit. Your appearance doesn’t need a score.';

  @override
  String get coachSafetyFallback =>
      'I can help with everyday routines and habits. What would you like to work on?';

  @override
  String get coachMemory => 'Coach memory';

  @override
  String get memoryIntro =>
      'Add goals, routines or preferences by hand. Keep health details out of memory.';

  @override
  String get memoryShareNote =>
      'Enabled memories may be sent to the local AI model in a development build.';

  @override
  String get memoryEmpty => 'No memories yet.';

  @override
  String get memoryAdd => 'Add memory';

  @override
  String get memoryEdit => 'Edit memory';

  @override
  String get memoryDelete => 'Delete memory';

  @override
  String get memoryDeleteAll => 'Delete all memories';

  @override
  String get memoryDeleteQuestion => 'Permanently delete this memory?';

  @override
  String get memoryDeleteAllQuestion =>
      'Permanently delete all coach memories?';

  @override
  String get memoryText => 'Memory';

  @override
  String get memoryCategory => 'Category';

  @override
  String get memoryGoal => 'Goal';

  @override
  String get memoryRoutine => 'Routine';

  @override
  String get memoryPreference => 'Preference';

  @override
  String get memoryUse => 'Use with AI';

  @override
  String get memoryEnabled => 'Used with AI';

  @override
  String get memoryDisabled => 'Local only';

  @override
  String get save => 'Save';

  @override
  String get memoryBlank => 'Enter a memory.';

  @override
  String memoryTooLong(String limit) {
    return 'Use up to $limit characters.';
  }

  @override
  String memoryAtLimit(String limit) {
    return 'You can keep up to $limit memories.';
  }

  @override
  String get memorySensitive =>
      'Choose an everyday goal, routine or preference without sensitive details.';

  @override
  String get memoryFailure => 'The memory change could not be completed.';

  @override
  String get memoryLoadFailed => 'Coach memory could not be loaded.';

  @override
  String get scanStart => 'Start a face scan';

  @override
  String get scanIntro =>
      'Take a front photo and one turned to the side. We check each photo before estimating facial proportions.';

  @override
  String get scanLocalOnly =>
      'AurenMax processes photos on this device. If you save them, they stay here, encrypted, until you delete them.';

  @override
  String get scanCooldown =>
      'One saved scan every 24 hours. You can revisit your last scan in the meantime.';

  @override
  String get scanOpenCamera => 'Open camera';

  @override
  String get scanPermissionDenied =>
      'Allow camera access in Android settings to take a scan.';

  @override
  String get scanUnsupported =>
      'The front camera or face analysis is unavailable on this device.';

  @override
  String get scanFrontTitle => 'Front photo';

  @override
  String get scanFrontHint =>
      'Look straight at the camera. Keep your head level and your face inside the guide.';

  @override
  String get scanSideTitle => 'Side-angle photo';

  @override
  String get scanSideHint =>
      'Turn your head partway to either side. Keep your chin level and your face inside the guide.';

  @override
  String get scanTakePhoto => 'Take photo';

  @override
  String get scanReview => 'Review both photos';

  @override
  String get scanSave => 'Save encrypted photos';

  @override
  String get scanRetake => 'Retake both photos';

  @override
  String get scanLatest => 'Latest face scan';

  @override
  String get scanDelete => 'Delete scan';

  @override
  String get scanDeleteBody =>
      'Permanently delete both photos and the measurements from this scan?';

  @override
  String get scanStorageError =>
      'We couldn’t access the encrypted scan. Please try again.';

  @override
  String get scanNotReady => 'Wait for the camera preview, then try again.';

  @override
  String get scanCaptureError => 'We couldn’t check this photo. Try again.';

  @override
  String get scanCameraBusy =>
      'The camera is in use. Close other camera apps and retry.';

  @override
  String get scanCameraDisabled =>
      'Camera access is off. Turn it on in Android settings and retry.';

  @override
  String get scanCameraTimeout =>
      'The camera preview didn’t start in time. Retry to restart the camera.';

  @override
  String get scanCameraFailed =>
      'The front camera couldn’t start. Check camera access and retry.';

  @override
  String get scanAnalysisError =>
      'Face analysis couldn’t start. Take the photo again.';

  @override
  String get scanNoFace =>
      'Move into the guide so the camera can see your face.';

  @override
  String get scanManyFaces => 'Keep only your face in the frame.';

  @override
  String get scanTooFar => 'Move the camera a little closer.';

  @override
  String get scanTooNear => 'Move the camera a little farther away.';

  @override
  String get scanCenter => 'Center your whole face inside the guide.';

  @override
  String get scanPose => 'Adjust your head position as shown above.';

  @override
  String get scanDark => 'Face a brighter, even light.';

  @override
  String get scanBright => 'Move away from glare or use softer light.';

  @override
  String get scanBlur => 'Hold still, let the camera focus, and try again.';

  @override
  String get scanLandmarks =>
      'We couldn’t measure the outline reliably. Uncover your face and take another photo.';

  @override
  String get appearanceReport => 'Appearance report';

  @override
  String get appearanceShapeEstimate => 'Estimated face shape';

  @override
  String get scanCaptureTimeout =>
      'This photo took too long. Tap Retry to restart the camera.';

  @override
  String get appearanceFour => '4 of 4 measures';

  @override
  String get appearanceThree => '3 of 4 measures';

  @override
  String get appearanceRatio => 'Face ratio';

  @override
  String appearanceMultiplier(String ratio) {
    return '$ratio×';
  }

  @override
  String get appearanceRatioHint => 'Height compared to width';

  @override
  String get appearanceSpacing => 'Eye spacing';

  @override
  String get appearanceSpacingHint =>
      'Centre to centre, as a share of face width';

  @override
  String get appearanceSides => 'Side difference';

  @override
  String get appearanceSidesHint => 'How much left and right widths differ';

  @override
  String get appearanceLower => 'Lower width';

  @override
  String get appearanceLowerHint => 'Width near the jaw compared to the cheeks';

  @override
  String get appearanceMissing => 'Not saved';

  @override
  String get appearanceStyles => 'Styles to try';

  @override
  String get appearanceHome => 'At home';

  @override
  String get appearanceSalon => 'At the salon';

  @override
  String get appearancePart => 'Soft side part';

  @override
  String get appearanceVolume => 'Fuller sides';

  @override
  String get appearanceTaper => 'Textured taper';

  @override
  String get appearanceRounded => 'Rounded beard';

  @override
  String get appearanceStubble => 'Light stubble';

  @override
  String get appearanceBoxed => 'Short boxed beard';

  @override
  String get appearanceClean => 'No beard';

  @override
  String get appearanceRoundFrames => 'Round frames';

  @override
  String get appearanceWideFrames => 'Wide frames';

  @override
  String get appearanceSlimFrames => 'Slim rectangles';

  @override
  String get appearanceNoFrames => 'No glasses';

  @override
  String get appearanceSalonPart => 'Ask for soft layers around a side part.';

  @override
  String get appearanceSalonVolume =>
      'Ask to keep volume at the sides and less height on top.';

  @override
  String get appearanceSalonTaper =>
      'Show the taper and ask to keep texture on top.';

  @override
  String get faceShapeOval => 'Oval';

  @override
  String get faceShapeRound => 'Round';

  @override
  String get faceShapeSquare => 'Square';

  @override
  String get faceShapeOblong => 'Oblong';

  @override
  String get faceShapeHeart => 'Heart-shaped';

  @override
  String get faceShapeDiamond => 'Diamond-shaped';

  @override
  String get faceShapeUncertain => 'No clear match';

  @override
  String get appearanceUncertainty =>
      'Pose, expression and distance can change these estimates. Small differences between sides are common.';

  @override
  String get appearanceReportBasis =>
      'This report describes one saved photo. It is not a rating, diagnosis or attractiveness score.';

  @override
  String get appearanceMeasureHint =>
      'We compare both sides at five heights, using the midpoint between the eyes. Each difference is relative to the width at that height.';

  @override
  String get appearanceSuggestionNote =>
      'Starting ideas only. Tap a style to change it for this visit.';

  @override
  String get appearanceGeometry => 'View details';

  @override
  String get appearanceHeightRatio => 'Face height ÷ width';

  @override
  String get appearanceEyeSpacing => 'Eye spacing as a share of face width';

  @override
  String get appearanceSideDifference => 'Width difference across the midline';

  @override
  String get appearanceEyeCenters =>
      'Eye-centre distance as a share of midface width';

  @override
  String get appearanceLowerContour =>
      'Lower contour width as a share of midface width';

  @override
  String get appearanceBrowNoseSpan => 'Brow line to nose base';

  @override
  String get appearanceNoseChinSpan => 'Nose base to chin';

  @override
  String get appearanceVerticalBasis =>
      'These spans divide the brow-to-chin height. The hairline is outside the measurement.';

  @override
  String get appearanceCoverageFull =>
      'Landmarks available: contour, eyes, brow line and nose base.';

  @override
  String get appearanceCoveragePartial =>
      'The contour and eyes were available. The vertical spans could not be measured.';

  @override
  String get appearanceLegacyGeometry =>
      'This older report uses one reference width for all five side comparisons. New scans use the width at each height.';

  @override
  String get appearanceSkinPlan =>
      'Repeat one skincare step you already tolerate.';

  @override
  String get appearanceOpenRoutine => 'Open skincare routine';

  @override
  String get appearanceHair => 'Hairstyle';

  @override
  String get appearanceBeard => 'Beard';

  @override
  String get appearanceGlasses => 'Glasses';

  @override
  String get appearanceGrooming => 'Grooming';

  @override
  String get appearanceHairSoft =>
      'Sweep damp hair to one side and let it dry.';

  @override
  String get appearanceHairWidth =>
      'Lift the sides with your fingers as your hair dries.';

  @override
  String get appearanceHairAngles =>
      'Shape the top with your fingers and smooth the sides.';

  @override
  String get appearanceBeardSoft =>
      'Comb your beard down and round the corners.';

  @override
  String get appearanceBeardWidth =>
      'Use the same short guard on cheeks and chin.';

  @override
  String get appearanceBeardAngles =>
      'Keep the chin short and square off the edges.';

  @override
  String get appearanceGlassesSoft =>
      'Smile in round frames to check they clear your cheeks.';

  @override
  String get appearanceGlassesWidth =>
      'Try wide frames and check for pressure at the temples.';

  @override
  String get appearanceGlassesAngles =>
      'Try slim frames and check that the bridge stays put.';

  @override
  String get appearancePlan => 'Your next 3 steps';

  @override
  String get appearancePlanAdvice =>
      'Check the look in daylight before deciding.';

  @override
  String get progressWeek => 'Last 7 days';

  @override
  String get progressMonth => 'Last 30 days';

  @override
  String get progressCompleted => 'Habits completed';

  @override
  String get progressPlanned => 'Habits planned';

  @override
  String get progressActiveDays => 'Days you completed a habit';

  @override
  String get progressNoHabits =>
      'Complete a habit in Today to start your progress report.';

  @override
  String get progressNextFocus =>
      'Pick one habit to repeat at a regular time this week.';

  @override
  String get photoTimeline => 'Private photo timeline';

  @override
  String get photoLoadOlder => 'Load older scans';

  @override
  String get photoTimelineIntro =>
      'Open a saved scan or choose two dates to compare the front photos.';

  @override
  String get photoTimelineEmpty => 'Saved scans will appear here.';

  @override
  String get photoOpenScan => 'Open report';

  @override
  String get photoCompare => 'Compare photos';

  @override
  String get photoSelectPair => 'Choose an earlier and a later scan.';

  @override
  String get photoEarlier => 'Earlier scan';

  @override
  String get photoLater => 'Later scan';

  @override
  String get photoCompareHint =>
      'Move the slider to reveal each photo. Different lighting, expressions and angles can change what you see.';

  @override
  String get routineTitle => 'Skin routines';

  @override
  String get routineIntro =>
      'Choose a few steps you can repeat. Follow product labels and stop using anything that irritates your skin.';

  @override
  String get routineMorning => 'Morning';

  @override
  String get routineEvening => 'Evening';

  @override
  String get routineCleanse => 'Gentle cleansing';

  @override
  String get routineMoisturize => 'Moisturize';

  @override
  String get routineSun => 'Apply sunscreen as directed';

  @override
  String get routineFinish => 'Mark routine done';

  @override
  String get routineDoneToday => 'Done for today';

  @override
  String get routineError => 'We couldn’t update your routine. Try again.';

  @override
  String get skinObservationTitle => 'Skin appearance notes';

  @override
  String get skinObservationHint =>
      'Record what you notice in similar lighting. This personal check-in is subjective and varies with lighting and products.';

  @override
  String get skinAppearanceSame => 'Looks similar to usual';

  @override
  String get skinAppearanceDry => 'Looks drier';

  @override
  String get skinAppearanceShiny => 'Looks shinier';

  @override
  String get skinAppearanceUneven => 'Tone looks less even';

  @override
  String get skinAppearanceUnsure => 'Hard to tell';

  @override
  String get skinObservationDelete => 'Remove today’s note';

  @override
  String get skinRecentObservations => 'Recent appearance notes';

  @override
  String get aurenScore => 'Auren Score';

  @override
  String get aurenScoreHint =>
      'Based on habit completion over the last 28 days.';

  @override
  String get aurenScoreHabitOnly =>
      'Habit-only: scans, photos and appearance notes never change this score.';

  @override
  String get habitRankBronze => 'Bronze';

  @override
  String get habitRankSilver => 'Silver';

  @override
  String get habitRankGold => 'Gold';

  @override
  String get habitRankPlatinum => 'Platinum';

  @override
  String get habitRankDiamond => 'Diamond';

  @override
  String get habitRankMaster => 'Master';

  @override
  String get dailyHabitChallenge => 'Daily challenge';

  @override
  String get dailyHabitChallengeHint => 'Complete one habit from today’s plan.';

  @override
  String get weeklyHabitChallenge => 'Weekly challenge';

  @override
  String get weeklyHabitChallengeHint =>
      'Complete a habit on three different days this week.';

  @override
  String get seasonHabitChallenge => 'Monthly season';

  @override
  String get seasonHabitChallengeHint =>
      'Complete a habit on twelve different days this month.';

  @override
  String get challengeComplete => 'Complete';

  @override
  String get shareHabitCard => 'Share progress card';

  @override
  String get shareHabitError => 'Couldn’t share the card on this device.';

  @override
  String get shareHabitPreviewHint =>
      'This card includes your habit score and rank. It leaves out your name, photos and measurements.';

  @override
  String get profileCustomize => 'Customize profile';

  @override
  String get profileAvatar => 'Choose an avatar';

  @override
  String get profileAvatarStar => 'Star';

  @override
  String get profileAvatarMoon => 'Moon';

  @override
  String get profileAvatarLeaf => 'Leaf';

  @override
  String get profileAvatarPeak => 'Mountain';

  @override
  String get profileSaveError => 'Couldn’t save your profile. Try again.';

  @override
  String get premiumTitle => 'AurenMax Premium';

  @override
  String get premiumPreview => 'Preview plans';

  @override
  String get premiumPreviewNote =>
      'This is a preview. Purchases and subscriptions are unavailable here.';

  @override
  String get premiumCurrent => 'Your current plan';

  @override
  String get premiumFree => 'Free';

  @override
  String get premiumTier => 'Premium';

  @override
  String get premiumFreeHabits => 'Daily habits, routines and challenges';

  @override
  String get premiumFreePhotos =>
      'Private face scans, style advice and photo comparison';

  @override
  String get premiumFreeControl => 'Local storage and photo deletion';

  @override
  String get premiumPlanned => 'Planned Premium features';

  @override
  String get premiumPlannedUnavailable => 'Not available in this build';

  @override
  String get premiumMoreStyle => 'More styling options and exportable reports';

  @override
  String get premiumDeepCoach => 'Optional extended coaching with your consent';

  @override
  String get premiumNoAccount => 'The current app works without an account.';

  @override
  String get premiumBack => 'Back to AurenMax';

  @override
  String get wellbeingResources => 'Wellbeing support';

  @override
  String get wellbeingResourcesHint => 'Local support for difficult moments.';

  @override
  String get wellbeingIntro =>
      'Everyone goes through hard times. You deserve support without judgement.';

  @override
  String get wellbeingEmergencyTitle => 'If it is an emergency';

  @override
  String get wellbeingEmergencyBody =>
      'If you might hurt yourself or someone else, call your local emergency number now or go to the nearest emergency department. Stay with someone you trust.';

  @override
  String get wellbeingTrustedTitle => 'Someone you trust';

  @override
  String get wellbeingTrustedBody =>
      'Saying it out loud can make the load lighter. Consider talking to a friend, family member or someone you trust.';

  @override
  String get wellbeingProfessionalTitle => 'Professional support';

  @override
  String get wellbeingProfessionalBody =>
      'A doctor, psychologist or qualified counsellor can help. AurenMax does not replace medical or mental-health care.';

  @override
  String get wellbeingFoodTitle => 'Food and body image';

  @override
  String get wellbeingFoodBody =>
      'If thoughts about food, weight or appearance take up a lot of your day, a qualified professional can support you. Avoid extreme diets and do not blame yourself.';

  @override
  String get wellbeingEverydayTitle => 'Small steps today';

  @override
  String get wellbeingEverydayBody =>
      'Try to sleep, eat regularly and move a little. A pause now is better than another scan or measurement.';

  @override
  String get wellbeingResourcesNote =>
      'This screen offers general support, not a diagnosis or treatment. The app does not send this information anywhere.';

  @override
  String get wellbeingCheckInTitle => 'Let’s pause for a moment';

  @override
  String get wellbeingCheckInBody =>
      'You have tried to scan several times today. Another result will not help right now. Take a break and come back tomorrow if you still want to.';

  @override
  String get wellbeingLearnMore => 'Get support';

  @override
  String get wellbeingImOkay => 'I’m okay';

  @override
  String get wellbeingHistoryTitle => 'Wellbeing history';

  @override
  String get wellbeingHistoryBody =>
      'Signals from repeated scans or difficult coach messages stay on this device. You can delete them at any time.';

  @override
  String get wellbeingRetentionNote =>
      'Scan attempts and check-ins expire after 24 hours. Coach safety signals expire after 7 days. The app clears expired data at startup and on return.';

  @override
  String get wellbeingDeleteHistory => 'Delete wellbeing history';

  @override
  String get wellbeingDeleteHistoryConfirm =>
      'Delete wellbeing signals and scan attempt times? To delete messages, use Clear chat in Coach. The scan cooldown uses the time of the last saved scan.';

  @override
  String get wellbeingDeleteHistoryDone => 'Wellbeing history deleted.';

  @override
  String get wellbeingDeleteHistoryError =>
      'Couldn’t delete wellbeing history. Try again.';

  @override
  String get coachDistress =>
      'Thank you for saying that. What you feel matters, and you do not have to carry it alone. If it feels too heavy, talk to someone you trust or a professional. If you think about hurting yourself, contact your local emergency services.';

  @override
  String get remindersPaused =>
      'Some saved reminders are paused. Change their times or turn them off to clear this message.';

  @override
  String get reminderScheduleError =>
      'Couldn’t update notifications. Reopen the app or try changing the reminder again.';

  @override
  String get tabHome => 'Home';

  @override
  String get tabProfile => 'Profile';

  @override
  String get backLabel => 'Back';

  @override
  String stepOf(String step, String total) {
    return 'Step $step of $total';
  }

  @override
  String get onboardingPrivateTitle => 'Private by design';

  @override
  String get onboardingPrivateBody =>
      'Plans, scans and photos stay encrypted on your phone.';

  @override
  String get onboardingHabitsTitle => 'Simple daily habits';

  @override
  String get onboardingHabitsBody =>
      'One short plan, water and sleep, and a streak you can keep.';

  @override
  String get onboardingProgressTitle => 'See your progress';

  @override
  String get onboardingProgressBody =>
      'XP, habit ranks and private scan reports without pressure.';

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get profileBanner => 'Choose a banner';

  @override
  String get profileAvatarFlame => 'Flame';

  @override
  String get profileAvatarCrown => 'Crown';

  @override
  String get profileBannerAurora => 'Aurora';

  @override
  String get profileBannerEmber => 'Ember';

  @override
  String get profileBannerTide => 'Tide';

  @override
  String get profileBannerMidnight => 'Midnight';

  @override
  String profileLevel(String level) {
    return 'Level $level';
  }

  @override
  String get profileLevelLabel => 'Level';

  @override
  String get profileTotalXp => 'Total XP';

  @override
  String get profileRank => 'Current rank';

  @override
  String get profileStreak => 'Streak';

  @override
  String get rankProgression => 'Rank progression';

  @override
  String get lifetimeRank => 'Lifetime habit rank';

  @override
  String get rankLoadError => 'Your rank could not be loaded.';

  @override
  String get rankProgressionHint =>
      'Each day you earn task XP counts once toward your lifetime rank. Scans and appearance never affect it.';

  @override
  String get rankLegend => 'Legend';

  @override
  String rankNext(String rank) {
    return 'Next: $rank';
  }

  @override
  String rankCredits(String xp, String days) {
    return 'Task XP $xp · Credited days $days';
  }

  @override
  String rankNextRequirement(String xp, String days) {
    return 'Requires $xp XP and $days credited days';
  }

  @override
  String rankRemaining(String xp, String days) {
    return 'XP left $xp · Days left $days';
  }

  @override
  String get rankTop => 'Top rank reached.';

  @override
  String get achievementsLocked => 'Locked';

  @override
  String get achievementsUnlocked => 'Unlocked';

  @override
  String get achievementsShowAll => 'See all';

  @override
  String get profileMembership => 'Membership';

  @override
  String get profileFreePlanHint =>
      'All core features are included offline, with no account.';

  @override
  String get profileSettings => 'Settings';

  @override
  String get profilePrivacy => 'Privacy and data';

  @override
  String get profilePrivacyLocal =>
      'Your profile, plans, scans, chat and wellbeing signals stay encrypted on this phone. There is no account or cloud sync.';

  @override
  String get profileDailyCare => 'Daily care';

  @override
  String get communityEntry => 'Community & challenges';

  @override
  String get communityEntryHint =>
      'Local challenges, leaderboards and profile previews';

  @override
  String get communityTitle => 'Community';

  @override
  String get communityIntro =>
      'Local challenges and honest previews. Online features are not connected in this build.';

  @override
  String get communityPreview => 'Preview';

  @override
  String get communityUnavailable => 'Unavailable';

  @override
  String get communityNotConnected => 'Not connected';

  @override
  String get leaderboardGlobalTitle => 'Global XP leaderboard';

  @override
  String get leaderboardGlobalHint =>
      'Planned for opt-in members ranked by verified habit XP.';

  @override
  String get leaderboardWeeklyTitle => 'Weekly leaderboard';

  @override
  String get leaderboardWeeklyHint =>
      'This device counts task XP from Monday to Sunday in local time. A future online leaderboard would use server-verified XP and UTC weeks.';

  @override
  String get leaderboardUnavailable =>
      'No accounts or online service are connected, so no other members are shown here.';

  @override
  String get leaderboardYourTotalXp => 'Your XP on this device';

  @override
  String get leaderboardYourWeekXp => 'Your local weekly XP';

  @override
  String get weeklyChallengesTitle => 'Weekly challenges';

  @override
  String get weeklyChallengesHint =>
      'Real progress from your habits on this phone.';

  @override
  String get publicProfilePreviewTitle => 'Public profile preview';

  @override
  String get publicProfilePreviewNote =>
      'Preview on this device only. Public profiles and online sharing are not available yet, and nothing leaves your phone.';

  @override
  String get publicProfileNameFallback => 'AurenMax member';

  @override
  String get appearanceRankTitle => 'Appearance Rank';

  @override
  String get appearanceRankNote =>
      'Concept preview only. AurenMax does not rate attractiveness or rank people by appearance. This feature is unavailable, and habit ranks never use scans or photos.';

  @override
  String get appearanceRankConcept => 'Concept';
}
