// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get languageTitle => 'اللغة';

  @override
  String get languageSystem => 'لغة الهاتف';

  @override
  String get languageNote => 'تتغير لغة التطبيق فوراً.';

  @override
  String get today => 'اليوم';

  @override
  String get scan => 'الفحص';

  @override
  String get coach => 'المدرّب';

  @override
  String get progress => 'التقدّم';

  @override
  String get me => 'حسابي';

  @override
  String get scanPlaceholder => 'ستتوفر شاشة الفحص قريبًا.';

  @override
  String get progressPlaceholder => 'ستتوفر شاشة التقدّم قريبًا.';

  @override
  String get databaseError => 'تعذّر على AurenMax فتح قاعدة البيانات الآمنة.';

  @override
  String get startupError => 'تعذّر إكمال تشغيل AurenMax.';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get retry => 'أعِد المحاولة';

  @override
  String get pageMissing => 'الصفحة غير موجودة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get continueLabel => 'متابعة';

  @override
  String get planError => 'تعذّر تحميل خطتك.';

  @override
  String earnedXp(String xp) {
    return '+$xp نقطة خبرة';
  }

  @override
  String newLevel(String level) {
    return 'المستوى $level!';
  }

  @override
  String achievementAward(String title) {
    return 'إنجاز: $title';
  }

  @override
  String get summarySeparator => '  ·  ';

  @override
  String get markDone => 'وضع علامة اكتمال';

  @override
  String get markPending => 'وضع علامة غير مكتملة';

  @override
  String get goodMorning => 'صباح الخير';

  @override
  String get goodAfternoon => 'مساء الخير';

  @override
  String get goodEvening => 'مساء الخير';

  @override
  String namedGreeting(String greeting, String name) {
    return '$greeting، $name';
  }

  @override
  String planCounts(String done, String total) {
    return 'أُنجز $done من $total';
  }

  @override
  String get planComplete => 'أكملت مهام اليوم. أحسنت!';

  @override
  String get taskDetailsHint => 'اضغط على مهمة لمعرفة فائدتها.';

  @override
  String get taskUnavailable => 'تفاصيل المهمة غير متاحة';

  @override
  String streakDays(int days, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$number يومًا متتاليًا',
      few: '$number أيام متتالية',
      two: 'يومان متتاليان ($number)',
      one: 'يوم متتالٍ واحد ($number)',
      zero: 'لا أيام متتالية ($number)',
    );
    return '$_temp0';
  }

  @override
  String xpProgress(String current, String target, String level) {
    return 'نقاط الخبرة $current / $target · المستوى $level';
  }

  @override
  String get achievements => 'الإنجازات';

  @override
  String achievementsUnlockedCount(String unlocked, String total) {
    return 'تم فتح $unlocked من $total';
  }

  @override
  String get achievementsEmpty => 'أكمل عادة لتبدأ في فتح الشارات.';

  @override
  String get water => 'الماء';

  @override
  String waterCount(String amount, String goal) {
    return '$amount من $goal مل';
  }

  @override
  String addWater(String amount) {
    return 'إضافة $amount مل';
  }

  @override
  String get undo => 'تراجع';

  @override
  String get week => 'هذا الأسبوع';

  @override
  String waterGoal(String goal) {
    return 'الهدف اليومي: $goal مل';
  }

  @override
  String get lowerGoal => 'خفض الهدف';

  @override
  String get raiseGoal => 'رفع الهدف';

  @override
  String get sleep => 'النوم';

  @override
  String bedtime(String time) {
    return 'وقت النوم $time';
  }

  @override
  String wake(String time) {
    return 'وقت الاستيقاظ $time';
  }

  @override
  String get sleepQuality => 'كيف كان نومك؟ (اختياري)';

  @override
  String get saveSleep => 'حفظ بيانات النوم';

  @override
  String get sleepSaved => 'تم حفظ بيانات النوم';

  @override
  String get sleepTimesError => 'تحقّق من الأوقات';

  @override
  String get welcome => 'مرحبًا بك في AurenMax';

  @override
  String get welcomeBody =>
      'مدرّبك الشخصي لتطوير الذات. تُحفظ بياناتك مخزّنةً ومشفّرة على هاتفك. للبالغين فقط (١٨ سنة فأكثر).';

  @override
  String get getStarted => 'ابدأ';

  @override
  String get birthYear => 'سنة الميلاد';

  @override
  String get consentTitle => 'قبل أن نبدأ';

  @override
  String get consentInstructions =>
      'يرجى قراءة البنود الثلاثة والموافقة عليها.';

  @override
  String get consentPrivacy =>
      'تبقى بياناتي المخزّنة مشفّرة على هذا الهاتف. في نسخة التطوير، قد تُرسل رسائل المدرّب إلى نموذج الذكاء الاصطناعي المحلي لدى المطوّر.';

  @override
  String get consentMedical =>
      'AurenMax ليس خدمة طبية ولا يقدّم تشخيصًا أو علاجًا.';

  @override
  String get consentEstimates =>
      'المؤشرات ونتائج الذكاء الاصطناعي تقديرات تقريبية وليست حقائق.';

  @override
  String get onboardingSaveError =>
      'تعذّر حفظ إعداداتك. لا تزال بياناتك في هذه الشاشة. حاول مرة أخرى.';

  @override
  String get consentMissing => 'يرجى الموافقة على البنود الثلاثة.';

  @override
  String get aboutYou => 'نبذة عنك';

  @override
  String get profileOptional => 'اختياري. يمكنك تغيير هذه المعلومات لاحقًا.';

  @override
  String get finish => 'إنهاء';

  @override
  String get nickname => 'الاسم المستعار';

  @override
  String get chooseGoals => 'ما الذي ترغب في تحسينه؟';

  @override
  String get skin => 'البشرة';

  @override
  String get hair => 'الشعر';

  @override
  String get grooming => 'العناية الشخصية';

  @override
  String get fitness => 'اللياقة';

  @override
  String get confidence => 'الثقة بالنفس';

  @override
  String get adultsOnly => 'AurenMax للبالغين فقط';

  @override
  String get underAgeBody =>
      'يجب أن يكون عمرك ١٨ سنة فأكثر لاستخدام التطبيق. لم يُحفَظ شيء.';

  @override
  String get coachSleepPrompt => 'كيف يمكنني تحسين نومي؟';

  @override
  String get coachWaterPrompt => 'ساعدني على شرب المزيد من الماء';

  @override
  String get coachMorningPrompt => 'روتين صباحي بسيط';

  @override
  String get coachUnavailable =>
      'تعذّر الاتصال بنموذج الذكاء الاصطناعي. تحقّق من أنه يعمل.';

  @override
  String get coachModelMissing => 'نموذج الذكاء الاصطناعي غير مثبّت.';

  @override
  String get coachTimeout => 'استغرق المدرّب وقتًا طويلًا للرد.';

  @override
  String get coachBadResponse => 'حدث خطأ أثناء إعداد الردّ.';

  @override
  String get deleteChatTitle => 'حذف هذه المحادثة؟';

  @override
  String get deleteChatBody =>
      'ستُحذف جميع الرسائل وإشارات السلامة المستخلصة منها من هذا الهاتف.';

  @override
  String get yourCoach => 'مدرّبك';

  @override
  String get coachTopics => 'اسأل عن النوم أو شرب الماء أو الروتين أو العادات.';

  @override
  String get coachNotEnabled => 'المدرّب غير متاح بعد في هذه النسخة.';

  @override
  String get thinking => 'جارٍ التفكير…';

  @override
  String get deleteChat => 'حذف المحادثة';

  @override
  String get noReply => 'لم يصل ردّ بعد.';

  @override
  String get coachDarijaUnclear =>
      'لم أفهم رسالتك بالدارجة المكتوبة بالحروف اللاتينية بما يكفي للإجابة. هل يمكنك إعادة صياغتها بالإنجليزية أو الفرنسية أو بالحروف العربية؟ أفهم هذه الخيارات بشكل أفضل.';

  @override
  String get coachNextStepQuestion => 'ما العقبة الرئيسية التي تواجهك الآن؟';

  @override
  String get coachDisclaimer => 'قد يخطئ الذكاء الاصطناعي. هذا ليس نصيحة طبية.';

  @override
  String get coachMessage => 'اكتب إلى مدرّبك';

  @override
  String get stop => 'إيقاف';

  @override
  String get send => 'إرسال';

  @override
  String get crisisReply =>
      'شكرًا لأنك تحدثت عمّا تمرّ به. يبدو أن الأمر ثقيل جدًا عليك. أنا تطبيق ولا أستطيع التدخّل في حالة طارئة. اتصل الآن برقم الطوارئ المحلي أو بطبيب، وأخبر شخصًا تثق به ليكون معك. إذا كنت تخشى أن تتصرف بناءً على هذه الأفكار، فتوجّه إلى أقرب قسم للطوارئ.';

  @override
  String get dailyPlan => 'الخطة اليومية';

  @override
  String get reminderWater => 'استراحة لشرب الماء';

  @override
  String get reminderSleep => 'الاستعداد للنوم';

  @override
  String reminderLimit(String count) {
    return 'يمكنك ضبط $count تذكيرات يوميًا كحد أقصى.';
  }

  @override
  String reminderTooClose(String name) {
    return 'يقع تذكير «$name» داخل ساعات الهدوء أو قريبًا جدًا من بدايتها. اترك أكثر من ساعة قبل أن تبدأ.';
  }

  @override
  String get notificationPermission => 'السماح بالإشعارات؟';

  @override
  String notificationPrimer(String count) {
    return 'يرسل AurenMax ما يصل إلى $count تذكيرات يوميًا خارج ساعات الهدوء. يمكنك إيقافها في أي وقت.';
  }

  @override
  String get notNow => 'ليس الآن';

  @override
  String get allow => 'السماح';

  @override
  String get notificationsOff =>
      'إشعارات AurenMax متوقفة. شغّلها من إعدادات Android ثم حاول مرة أخرى.';

  @override
  String get reminders => 'التذكيرات';

  @override
  String reminderSummary(String count) {
    return 'الحد الأقصى $count يوميًا. قد يؤخر أندرويد التذكيرات، ويتخطى التطبيق المتأخر منها خلال ساعات الهدوء.';
  }

  @override
  String get quietHours => 'ساعات الهدوء';

  @override
  String quietFrom(String time) {
    return 'من $time';
  }

  @override
  String quietTo(String time) {
    return 'إلى $time';
  }

  @override
  String get planNotificationTitle => 'خطتك لليوم';

  @override
  String get planNotificationBody =>
      'افتح AurenMax للاطلاع على خطوات اليوم البسيطة.';

  @override
  String get waterNotificationBody =>
      'يساعدك كوب من الماء الآن على بلوغ هدف اليوم.';

  @override
  String get sleepNotificationBody =>
      'حان وقت الاسترخاء استعدادًا للنوم الليلة.';

  @override
  String get reminderChannelDescription => 'تذكيرات يومية من AurenMax';

  @override
  String get taskWaterTitle => 'اشرب الماء خلال اليوم';

  @override
  String get taskWaterWhy => 'ضع زجاجة ماء في متناول يدك واشرب منها على فترات.';

  @override
  String get taskSkinMorningTitle => 'روتين البشرة الصباحي';

  @override
  String get taskSkinMorningWhy =>
      'نظّف بشرتك ورطّبها. الروتين البسيط المنتظم أسهل من الروتين المعقّد المتقطّع.';

  @override
  String get taskSkinEveningTitle => 'روتين البشرة المسائي';

  @override
  String get taskSkinEveningWhy =>
      'اغسل بشرتك قبل النوم. اجعل روتينك بسيطًا ومنتظمًا.';

  @override
  String get taskSkinSunscreenTitle => 'ضع واقي الشمس';

  @override
  String get taskSkinSunscreenWhy =>
      'الحماية من الشمس عادة بسيطة يمكنك إدراجها في روتينك اليومي.';

  @override
  String get taskHairScalpTitle => 'تدليك فروة الرأس لدقيقتين';

  @override
  String get taskHairScalpWhy =>
      'عادة صغيرة تساعدك على الانتظام في العناية بالشعر.';

  @override
  String get taskHairStyleTitle => 'صفّف شعرك بالطريقة التي تحبّها';

  @override
  String get taskHairStyleWhy => 'خصّص دقيقتين لتصفيفه قبل الخروج.';

  @override
  String get taskGroomingCheckTitle => 'خمس دقائق للعناية الشخصية';

  @override
  String get taskGroomingCheckWhy =>
      'اختر خطوة بسيطة للعناية بأظافرك أو لحيتك أو وجهك أو حاجبيك.';

  @override
  String get taskGroomingTeethTitle => 'نظّف أسنانك بالفرشاة والخيط';

  @override
  String get taskGroomingTeethWhy =>
      'العناية بالفم خطوة بسيطة ضمن روتينك اليومي.';

  @override
  String get taskFitnessWalkTitle => 'المشي لمدة ٢٠ دقيقة';

  @override
  String get taskFitnessWalkWhy =>
      'يساعدك بعض النشاط الخفيف يوميًا على الانتظام في الحركة.';

  @override
  String get taskFitnessPostureTitle => 'تمارين القوام لمدة ١٠ دقائق';

  @override
  String get taskFitnessPostureWhy => 'مدّد عضلات الصدر بلطف وقوِّ أعلى الظهر.';

  @override
  String get taskFitnessStrengthTitle => 'تمارين بوزن الجسم لمدة ١٥ دقيقة';

  @override
  String get taskFitnessStrengthWhy => 'يسهل المواظبة على الجلسات القصيرة.';

  @override
  String get taskSleepScreensOffTitle => 'أطفئ الشاشات قبل النوم بـ٣٠ دقيقة';

  @override
  String get taskSleepScreensOffWhy => 'قد يساعدك الاسترخاء بهدوء على النوم.';

  @override
  String get taskSleepFixedTimeTitle => 'اذهب إلى النوم في موعدك المحدد';

  @override
  String get taskSleepFixedTimeWhy =>
      'يساعدك الموعد المنتظم على بناء روتين للنوم.';

  @override
  String get taskConfidenceWinTitle => 'دوّن شيئًا واحدًا أحسنت فعله';

  @override
  String get taskConfidenceWinWhy =>
      'يساعدك ملاحظة إنجازاتك على بناء الثقة خطوةً بخطوة.';

  @override
  String get taskConfidenceStretchTitle => 'جرّب خطوة صغيرة خارج منطقة راحتك';

  @override
  String get taskConfidenceStretchWhy =>
      'تساعدك الخطوات الصغيرة الشجاعة على تنمية الثقة.';

  @override
  String get achievementFirstStepTitle => 'الخطوة الأولى';

  @override
  String get achievementFirstStepWhy => 'أكمل مهمتك الأولى.';

  @override
  String get achievementStreak3Title => '٣ أيام متتالية';

  @override
  String get achievementStreak3Why => 'كن نشطًا ٣ أيام متتالية.';

  @override
  String get achievementStreak7Title => '٧ أيام متتالية';

  @override
  String get achievementStreak7Why => 'كن نشطًا ٧ أيام متتالية.';

  @override
  String get achievementStreak30Title => '٣٠ يومًا متتاليًا';

  @override
  String get achievementStreak30Why => 'كن نشطًا ٣٠ يومًا متتاليًا.';

  @override
  String get achievementTasks10Title => '١٠ مهام';

  @override
  String get achievementTasks10Why => 'أكمل ١٠ مهام.';

  @override
  String get achievementTasks50Title => '٥٠ مهمة';

  @override
  String get achievementTasks50Why => 'أكمل ٥٠ مهمة.';

  @override
  String get achievementPerfectDayTitle => 'يوم مكتمل';

  @override
  String get achievementPerfectDayWhy => 'أكمل جميع مهام يوم واحد.';

  @override
  String get achievementLevel5Title => 'المستوى ٥';

  @override
  String get achievementLevel5Why => 'بلّغ المستوى ٥.';

  @override
  String get previewTheme => 'معاينة المظهر';

  @override
  String get previewTypography => 'الخطوط';

  @override
  String get previewH1 => 'عنوان ١ (٢٨ بكسل)';

  @override
  String get previewCoach => 'مدرّب AurenMax';

  @override
  String get previewH2 => 'عنوان ٢ (٢٠ بكسل)';

  @override
  String get previewFocus => 'تركيزك اليومي';

  @override
  String get previewLarge => 'نص كبير (١٦ بكسل)';

  @override
  String get previewReading => 'هذا مثال على النص الرئيسي في التطبيق.';

  @override
  String get previewMedium => 'نص متوسط (١٤ بكسل)';

  @override
  String get previewSecondary => 'نص ثانوي للتلميحات والأوصاف.';

  @override
  String get previewSmall => 'تسمية صغيرة (١٢ بكسل)';

  @override
  String get previewMetric => 'تسمية المؤشر';

  @override
  String get previewColors => 'الألوان';

  @override
  String get previewAccent => 'لون التمييز (بنفسجي ساطع)';

  @override
  String get previewBackground => 'الخلفية';

  @override
  String get previewSurface => 'السطح';

  @override
  String get previewVariant => 'سطح ثانوي';

  @override
  String get previewSuccess => 'نجاح';

  @override
  String get previewWarning => 'تنبيه';

  @override
  String get previewError => 'خطأ';

  @override
  String get previewComponents => 'المكوّنات';

  @override
  String get previewCard => 'بطاقة';

  @override
  String get previewCorners => 'لون السطح وزوايا بنصف قطر ٢٤ بكسل.';

  @override
  String get previewAction => 'زر الإجراء الرئيسي';

  @override
  String get birthDateTitle => 'ما تاريخ ميلادك؟';

  @override
  String get birthDateBody =>
      'AurenMax لمن بلغوا ١٨ سنة فأكثر. نتحقّق من التاريخ الكامل ونحتفظ فقط بالسنة وتأكيد بلوغك.';

  @override
  String get birthDateRecheck =>
      'أكّد تاريخ ميلادك لمتابعة استخدام ملفك الحالي.';

  @override
  String get birthMonth => 'الشهر';

  @override
  String get birthDay => 'اليوم';

  @override
  String get invalidBirthDate => 'أدخل تاريخ ميلاد صحيحًا.';

  @override
  String get retryBirthDate => 'هل أدخلت تاريخًا خاطئًا؟';

  @override
  String get resetData => 'مسح البيانات المحلية';

  @override
  String get resetTitle => 'مسح البيانات المحلية نهائيًا؟';

  @override
  String get resetBody =>
      'سيُمسح ملفك وخططك ومحادثاتك وذاكرة المدرّب وسجلاتك وعمليات مسح الوجه وصورك وبيانات الرفاهية وإعداداتك من هذا الهاتف. ستبدأ من جديد، ولا يمكن التراجع عن ذلك.';

  @override
  String get resetFailed => 'تعذّر إكمال المسح. حاول مرة أخرى.';

  @override
  String get coachAdultOnly =>
      'AurenMax للبالغين. إذا احتجت إلى الدعم فحاول التحدّث إلى شخص بالغ تثق به.';

  @override
  String get coachRestrictive =>
      'يمكنني مساعدتك في العادات اليومية. إذا كنت قلقًا بشأن الطعام أو الوزن أو التمارين، فيمكن لمختصّ مؤهل تقديم دعم يناسبك.';

  @override
  String get coachAppearance =>
      'يمكنني مساعدتك على بناء روتين يسهل عليك اتباعه. إذا كان شعورك تجاه مظهرك يثقل عليك، ففكّر في التحدّث إلى شخص تثق به.';

  @override
  String get coachMedical =>
      'يمكن لمختصّ في الرعاية الصحية مساعدتك على تقييم الأعراض أو تحديد العلاج.';

  @override
  String get coachRanking =>
      'يمكنني اقتراح عادة للعناية الشخصية أو تعزيز الثقة. مظهرك لا يحتاج إلى تقييم رقمي.';

  @override
  String get coachSafetyFallback =>
      'يمكنني مساعدتك في الروتين والعادات اليومية. ما الذي ترغب في تحسينه؟';

  @override
  String get coachMemory => 'ذاكرة المدرّب';

  @override
  String get memoryIntro =>
      'أضف أهدافًا أو عادات أو تفضيلات يدويًا، وتجنّب حفظ المعلومات الصحية.';

  @override
  String get memoryShareNote =>
      'في نسخة التطوير، قد تُرسل عناصر الذاكرة المفعّلة إلى نموذج الذكاء الاصطناعي المحلي.';

  @override
  String get memoryEmpty => 'لا توجد عناصر في الذاكرة بعد.';

  @override
  String get memoryAdd => 'إضافة عنصر للذاكرة';

  @override
  String get memoryEdit => 'تعديل عنصر الذاكرة';

  @override
  String get memoryDelete => 'حذف عنصر الذاكرة';

  @override
  String get memoryDeleteAll => 'حذف جميع عناصر الذاكرة';

  @override
  String get memoryDeleteQuestion => 'حذف عنصر الذاكرة نهائيًا؟';

  @override
  String get memoryDeleteAllQuestion => 'حذف ذاكرة المدرّب كلها نهائيًا؟';

  @override
  String get memoryText => 'عنصر الذاكرة';

  @override
  String get memoryCategory => 'الفئة';

  @override
  String get memoryGoal => 'هدف';

  @override
  String get memoryRoutine => 'روتين';

  @override
  String get memoryPreference => 'تفضيل';

  @override
  String get memoryUse => 'الاستخدام مع الذكاء الاصطناعي';

  @override
  String get memoryEnabled => 'مفعّل مع الذكاء الاصطناعي';

  @override
  String get memoryDisabled => 'محلي فقط';

  @override
  String get save => 'حفظ';

  @override
  String get memoryBlank => 'أدخل نصًّا للذاكرة.';

  @override
  String memoryTooLong(String limit) {
    return 'استخدم $limit حرفًا كحد أقصى.';
  }

  @override
  String memoryAtLimit(String limit) {
    return 'يمكنك الاحتفاظ بما يصل إلى $limit عنصرًا في الذاكرة.';
  }

  @override
  String get memorySensitive =>
      'اختر هدفًا أو روتينًا أو تفضيلًا يوميًا دون تفاصيل حسّاسة.';

  @override
  String get memoryFailure => 'تعذّر إكمال تعديل الذاكرة.';

  @override
  String get memoryLoadFailed => 'تعذّر تحميل ذاكرة المدرّب.';

  @override
  String get scanStart => 'ابدأ مسح الوجه';

  @override
  String get scanIntro =>
      'التقط صورة أمامية وأخرى والوجه ملتفت إلى الجانب. نتحقق من كل صورة قبل تقدير نسب الوجه.';

  @override
  String get scanLocalOnly =>
      'يحلل AurenMax الصور على هذا الجهاز. إذا حفظتها، فستبقى عليه مشفّرة حتى تحذفها.';

  @override
  String get scanCooldown =>
      'يمكنك حفظ مسح واحد كل 24 ساعة. ويمكنك مراجعة آخر مسح في هذه الأثناء.';

  @override
  String get scanOpenCamera => 'افتح الكاميرا';

  @override
  String get scanPermissionDenied =>
      'اسمح بالوصول إلى الكاميرا من إعدادات Android لإجراء المسح.';

  @override
  String get scanUnsupported =>
      'الكاميرا الأمامية أو تحليل الوجه غير متاح على هذا الجهاز.';

  @override
  String get scanFrontTitle => 'صورة أمامية';

  @override
  String get scanFrontHint =>
      'انظر مباشرة إلى الكاميرا وأبقِ رأسك مستويًا ووجهك داخل الإطار.';

  @override
  String get scanSideTitle => 'صورة بزاوية جانبية';

  @override
  String get scanSideHint =>
      'أدر رأسك جزئيًا إلى أي جانب، وأبقِ ذقنك مستويًا ووجهك داخل الإطار.';

  @override
  String get scanTakePhoto => 'التقط الصورة';

  @override
  String get scanReview => 'راجع الصورتين';

  @override
  String get scanSave => 'احفظ الصور مشفّرة';

  @override
  String get scanRetake => 'أعد التقاط الصورتين';

  @override
  String get scanLatest => 'آخر مسح للوجه';

  @override
  String get scanDelete => 'احذف المسح';

  @override
  String get scanDeleteBody =>
      'هل تريد حذف الصورتين والقياسات من هذا المسح نهائيًا؟';

  @override
  String get scanStorageError =>
      'تعذّر الوصول إلى المسح المشفّر. حاول مرة أخرى.';

  @override
  String get scanNotReady => 'انتظر ظهور معاينة الكاميرا، ثم حاول مرة أخرى.';

  @override
  String get scanCaptureError => 'تعذّر التحقق من هذه الصورة. حاول مرة أخرى.';

  @override
  String get scanCameraBusy =>
      'الكاميرا قيد الاستخدام. أغلق التطبيقات الأخرى التي تستخدمها ثم أعِد المحاولة.';

  @override
  String get scanCameraDisabled =>
      'الوصول إلى الكاميرا معطّل. فعّله في إعدادات Android ثم أعِد المحاولة.';

  @override
  String get scanCameraTimeout =>
      'استغرق ظهور المعاينة وقتًا طويلًا. أعِد المحاولة لتشغيل الكاميرا من جديد.';

  @override
  String get scanCameraFailed =>
      'تعذّر تشغيل الكاميرا الأمامية. تحقّق من إذن الوصول إلى الكاميرا ثم أعِد المحاولة.';

  @override
  String get scanAnalysisError =>
      'تعذّر بدء تحليل الوجه. التقط الصورة مرة أخرى.';

  @override
  String get scanNoFace => 'ضع وجهك داخل الإطار حتى تتمكن الكاميرا من رؤيته.';

  @override
  String get scanManyFaces => 'أبقِ وجهك وحده داخل الإطار.';

  @override
  String get scanTooFar => 'قرّب الكاميرا قليلًا.';

  @override
  String get scanTooNear => 'أبعد الكاميرا قليلًا.';

  @override
  String get scanCenter => 'وسّط وجهك بالكامل داخل الإطار.';

  @override
  String get scanPose => 'اضبط وضع رأسك وفق التعليمات أعلاه.';

  @override
  String get scanDark => 'واجه ضوءًا أقوى ومتجانسًا.';

  @override
  String get scanBright => 'ابتعد عن الوهج أو استخدم ضوءًا ألطف.';

  @override
  String get scanBlur => 'اثبت قليلًا ودع الكاميرا تركّز ثم حاول مرة أخرى.';

  @override
  String get scanLandmarks =>
      'تعذّر قياس حدود الوجه بشكل موثوق. اكشف وجهك والتقط صورة أخرى.';

  @override
  String get appearanceReport => 'تقرير المظهر';

  @override
  String get appearanceShapeEstimate => 'شكل الوجه التقريبي';

  @override
  String get scanCaptureTimeout =>
      'استغرق التقاط الصورة وقتًا طويلًا. اضغط على إعادة المحاولة لتشغيل الكاميرا من جديد.';

  @override
  String get appearanceFour => '٤ من ٤ قياسات';

  @override
  String get appearanceThree => '٣ من ٤ قياسات';

  @override
  String get appearanceRatio => 'نسبة الوجه';

  @override
  String appearanceMultiplier(String ratio) {
    return '$ratio×';
  }

  @override
  String get appearanceRatioHint => 'الطول مقارنة بالعرض';

  @override
  String get appearanceSpacing => 'تباعد العينين';

  @override
  String get appearanceSpacingHint => 'بين مركزي العينين كنسبة من عرض الوجه';

  @override
  String get appearanceSides => 'فرق الجانبين';

  @override
  String get appearanceSidesHint => 'مدى اختلاف عرض الجانبين';

  @override
  String get appearanceLower => 'عرض أسفل الوجه';

  @override
  String get appearanceLowerHint => 'العرض قرب الفك مقارنة بعرض الخدّين';

  @override
  String get appearanceMissing => 'غير محفوظ';

  @override
  String get appearanceStyles => 'إطلالات للتجربة';

  @override
  String get appearanceHome => 'في المنزل';

  @override
  String get appearanceSalon => 'في الصالون';

  @override
  String get appearancePart => 'فرق جانبي ناعم';

  @override
  String get appearanceVolume => 'شعر أكثف على الجانبين';

  @override
  String get appearanceTaper => 'تدرّج بتموّجات';

  @override
  String get appearanceRounded => 'لحية مستديرة';

  @override
  String get appearanceStubble => 'لحية خفيفة';

  @override
  String get appearanceBoxed => 'لحية قصيرة مربّعة';

  @override
  String get appearanceClean => 'بدون لحية';

  @override
  String get appearanceRoundFrames => 'إطار دائري';

  @override
  String get appearanceWideFrames => 'إطار عريض';

  @override
  String get appearanceSlimFrames => 'إطار مستطيل رفيع';

  @override
  String get appearanceNoFrames => 'بدون نظارات';

  @override
  String get appearanceSalonPart => 'اطلب طبقات ناعمة حول فرق جانبي.';

  @override
  String get appearanceSalonVolume =>
      'اطلب الحفاظ على كثافة الجانبين وتقليل الارتفاع في الأعلى.';

  @override
  String get appearanceSalonTaper =>
      'اعرض مثال التدرّج واطلب إبقاء التموجات في الأعلى.';

  @override
  String get faceShapeOval => 'بيضاوي';

  @override
  String get faceShapeRound => 'مستدير';

  @override
  String get faceShapeSquare => 'مربع';

  @override
  String get faceShapeOblong => 'مستطيل';

  @override
  String get faceShapeHeart => 'على شكل قلب';

  @override
  String get faceShapeDiamond => 'معيّن';

  @override
  String get faceShapeUncertain => 'لا يوجد تطابق واضح';

  @override
  String get appearanceUncertainty =>
      'قد تتغيّر التقديرات مع الوضعية والتعبير والمسافة. الفروق البسيطة بين الجانبين شائعة.';

  @override
  String get appearanceReportBasis =>
      'يصف هذا التقرير صورة واحدة محفوظة. وهو ليس تقييمًا ولا تشخيصًا ولا درجة جاذبية.';

  @override
  String get appearanceMeasureHint =>
      'نقارن الجانبين عند خمسة مستويات انطلاقًا من منتصف المسافة بين العينين. يُحسب كل فرق كنسبة من العرض عند مستواه.';

  @override
  String get appearanceSuggestionNote =>
      'أفكار أولية. اضغط على أي نمط لتغييره خلال هذه الزيارة.';

  @override
  String get appearanceGeometry => 'عرض التفاصيل';

  @override
  String get appearanceHeightRatio => 'ارتفاع الوجه ÷ عرضه';

  @override
  String get appearanceEyeSpacing => 'المسافة بين العينين نسبةً إلى عرض الوجه';

  @override
  String get appearanceSideDifference => 'اختلاف العرض حول خط منتصف الوجه';

  @override
  String get appearanceEyeCenters =>
      'المسافة بين مركزي العينين نسبة إلى عرض منتصف الوجه';

  @override
  String get appearanceLowerContour =>
      'عرض الجزء السفلي من محيط الوجه نسبة إلى عرض منتصف الوجه';

  @override
  String get appearanceBrowNoseSpan => 'من خط الحاجبين إلى قاعدة الأنف';

  @override
  String get appearanceNoseChinSpan => 'من قاعدة الأنف إلى الذقن';

  @override
  String get appearanceVerticalBasis =>
      'يقسّم هذان الجزءان المسافة من الحاجبين إلى الذقن. لا يشمل القياس خط الشعر.';

  @override
  String get appearanceCoverageFull =>
      'المعالم المتاحة: محيط الوجه، والعينان، وخط الحاجبين، وقاعدة الأنف.';

  @override
  String get appearanceCoveragePartial =>
      'تم تحديد محيط الوجه والعينين. تعذّر قياس المسافات الرأسية.';

  @override
  String get appearanceLegacyGeometry =>
      'يستخدم هذا التقرير القديم عرضًا واحدًا للمقارنات الخمس بين الجانبين. تستخدم الفحوص الجديدة العرض عند كل مستوى.';

  @override
  String get appearanceSkinPlan => 'كرّر خطوة عناية اعتادت عليها بشرتك.';

  @override
  String get appearanceOpenRoutine => 'فتح روتين العناية بالبشرة';

  @override
  String get appearanceHair => 'تسريحة الشعر';

  @override
  String get appearanceBeard => 'اللحية';

  @override
  String get appearanceGlasses => 'النظارات';

  @override
  String get appearanceGrooming => 'العناية الشخصية';

  @override
  String get appearanceHairSoft => 'صفّف شعرك الرطب إلى جانب واحد واتركه يجف.';

  @override
  String get appearanceHairWidth =>
      'ارفع الشعر على الجانبين بأصابعك أثناء جفافه.';

  @override
  String get appearanceHairAngles =>
      'شكّل الشعر في الأعلى بأصابعك وملّس الجانبين.';

  @override
  String get appearanceBeardSoft => 'مشّط لحيتك إلى الأسفل ودوّر الأطراف.';

  @override
  String get appearanceBeardWidth =>
      'استخدم مشط التشذيب القصير نفسه للخدّين والذقن.';

  @override
  String get appearanceBeardAngles =>
      'أبقِ شعر الذقن قصيرًا وشذّب الأطراف بشكل مربّع.';

  @override
  String get appearanceGlassesSoft =>
      'ابتسم للتأكد من أن الإطار الدائري لا يلامس خدّيك.';

  @override
  String get appearanceGlassesWidth =>
      'جرّب إطارًا عريضًا وتأكّد من راحة الصدغين.';

  @override
  String get appearanceGlassesAngles =>
      'جرّب إطارًا رفيعًا وتأكّد من ثباته على الأنف.';

  @override
  String get appearancePlan => 'خطواتك الثلاث التالية';

  @override
  String get appearancePlanAdvice =>
      'شاهد الإطلالة في ضوء النهار قبل الاختيار.';

  @override
  String get progressWeek => 'آخر 7 أيام';

  @override
  String get progressMonth => 'آخر 30 يومًا';

  @override
  String get progressCompleted => 'العادات المكتملة';

  @override
  String get progressPlanned => 'العادات المخططة';

  @override
  String get progressActiveDays => 'أيام أكملت فيها عادة';

  @override
  String get progressNoHabits => 'أكمل عادة في صفحة اليوم لبدء تقرير تقدّمك.';

  @override
  String get progressNextFocus =>
      'اختر عادة واحدة وكررها في وقت ثابت هذا الأسبوع.';

  @override
  String get photoTimeline => 'السجل الزمني للصور الخاصة';

  @override
  String get photoLoadOlder => 'تحميل الفحوصات الأقدم';

  @override
  String get photoTimelineIntro =>
      'افتح مسحًا محفوظًا أو اختر تاريخين لمقارنة الصور الأمامية.';

  @override
  String get photoTimelineEmpty => 'ستظهر عمليات المسح المحفوظة هنا.';

  @override
  String get photoOpenScan => 'افتح التقرير';

  @override
  String get photoCompare => 'قارن الصور';

  @override
  String get photoSelectPair => 'اختر مسحًا أقدم وآخر أحدث.';

  @override
  String get photoEarlier => 'المسح الأقدم';

  @override
  String get photoLater => 'المسح الأحدث';

  @override
  String get photoCompareHint =>
      'حرّك شريط التمرير لإظهار كل صورة. قد تغيّر الإضاءة والتعبير والزاوية ما تراه.';

  @override
  String get routineTitle => 'روتين العناية بالبشرة';

  @override
  String get routineIntro =>
      'اختر خطوات قليلة تستطيع تكرارها. اتبع تعليمات المنتجات وتوقف عن استخدام ما يسبب تهيجًا لبشرتك.';

  @override
  String get routineMorning => 'صباحًا';

  @override
  String get routineEvening => 'مساءً';

  @override
  String get routineCleanse => 'تنظيف لطيف';

  @override
  String get routineMoisturize => 'ترطيب';

  @override
  String get routineSun => 'ضع واقي الشمس وفق التعليمات';

  @override
  String get routineFinish => 'حدّد الروتين كمكتمل';

  @override
  String get routineDoneToday => 'مكتمل اليوم';

  @override
  String get routineError => 'تعذّر تحديث روتينك. حاول مرة أخرى.';

  @override
  String get skinObservationTitle => 'ملاحظات عن مظهر البشرة';

  @override
  String get skinObservationHint =>
      'سجّل ما تلاحظه في إضاءة متشابهة. هذه ملاحظة شخصية قد تتأثر بالإضاءة والمنتجات.';

  @override
  String get skinAppearanceSame => 'تبدو كما هي عادةً';

  @override
  String get skinAppearanceDry => 'تبدو أكثر جفافًا';

  @override
  String get skinAppearanceShiny => 'تبدو أكثر لمعانًا';

  @override
  String get skinAppearanceUneven => 'يبدو لونها أقل تجانسًا';

  @override
  String get skinAppearanceUnsure => 'يصعب التحديد';

  @override
  String get skinObservationDelete => 'احذف ملاحظة اليوم';

  @override
  String get skinRecentObservations => 'ملاحظات المظهر الأخيرة';

  @override
  String get aurenScore => 'نتيجة Auren';

  @override
  String get aurenScoreHint => 'تستند إلى إكمال العادات خلال آخر 28 يومًا.';

  @override
  String get aurenScoreHabitOnly =>
      'العادات فقط: لا تغيّر الفحوص والصور وملاحظات المظهر هذه الدرجة أبدًا.';

  @override
  String get habitRankBronze => 'برونزي';

  @override
  String get habitRankSilver => 'فضي';

  @override
  String get habitRankGold => 'ذهبي';

  @override
  String get habitRankPlatinum => 'بلاتيني';

  @override
  String get habitRankDiamond => 'ألماسي';

  @override
  String get habitRankMaster => 'ماستر';

  @override
  String get dailyHabitChallenge => 'التحدي اليومي';

  @override
  String get dailyHabitChallengeHint => 'أكمل عادة واحدة من خطة اليوم.';

  @override
  String get weeklyHabitChallenge => 'التحدي الأسبوعي';

  @override
  String get weeklyHabitChallengeHint =>
      'أكمل عادة في ثلاثة أيام مختلفة هذا الأسبوع.';

  @override
  String get seasonHabitChallenge => 'موسم الشهر';

  @override
  String get seasonHabitChallengeHint =>
      'أكمل عادة في اثني عشر يومًا مختلفًا هذا الشهر.';

  @override
  String get challengeComplete => 'مكتمل';

  @override
  String get shareHabitCard => 'شارك بطاقة التقدّم';

  @override
  String get shareHabitError => 'تعذّرت مشاركة البطاقة على هذا الجهاز.';

  @override
  String get shareHabitPreviewHint =>
      'تتضمن هذه البطاقة نتيجة عاداتك ورتبتك. لا تعرض اسمك أو صورك أو قياساتك.';

  @override
  String get profileCustomize => 'خصّص ملفك الشخصي';

  @override
  String get profileAvatar => 'اختر صورة رمزية';

  @override
  String get profileAvatarStar => 'نجمة';

  @override
  String get profileAvatarMoon => 'قمر';

  @override
  String get profileAvatarLeaf => 'ورقة نبات';

  @override
  String get profileAvatarPeak => 'جبل';

  @override
  String get profileSaveError => 'تعذّر حفظ ملفك الشخصي. حاول مرة أخرى.';

  @override
  String get premiumTitle => 'AurenMax بريميوم';

  @override
  String get premiumPreview => 'معاينة الخطط';

  @override
  String get premiumPreviewNote =>
      'هذه معاينة فقط. لا تتوفر فيها عمليات شراء أو اشتراكات.';

  @override
  String get premiumCurrent => 'خطتك الحالية';

  @override
  String get premiumFree => 'مجاني';

  @override
  String get premiumTier => 'بريميوم';

  @override
  String get premiumFreeHabits => 'العادات والروتين والتحديات اليومية';

  @override
  String get premiumFreePhotos => 'مسح خاص للوجه ونصائح للمظهر ومقارنة الصور';

  @override
  String get premiumFreeControl => 'تخزين محلي وحذف الصور';

  @override
  String get premiumPlanned => 'ميزات بريميوم المخطط لها';

  @override
  String get premiumPlannedUnavailable => 'غير متاح في هذا الإصدار';

  @override
  String get premiumMoreStyle => 'خيارات إضافية للمظهر وتقارير قابلة للتصدير';

  @override
  String get premiumDeepCoach => 'إرشاد موسّع اختياري بعد موافقتك';

  @override
  String get premiumNoAccount => 'يعمل التطبيق الحالي من دون حساب.';

  @override
  String get premiumBack => 'العودة إلى AurenMax';

  @override
  String get wellbeingResources => 'الدعم والرفاهية';

  @override
  String get wellbeingResourcesHint => 'مصادر محلية للحظات الصعبة.';

  @override
  String get wellbeingIntro =>
      'يمرّ الجميع بأوقات صعبة. أنت تستحق دعمًا دون حكم.';

  @override
  String get wellbeingEmergencyTitle => 'في حالة الطوارئ';

  @override
  String get wellbeingEmergencyBody =>
      'إذا كنت تخشى أن تؤذي نفسك أو شخصًا آخر، فاتصل الآن برقم الطوارئ المحلي أو توجّه إلى أقرب قسم للطوارئ. ابقَ مع شخص تثق به.';

  @override
  String get wellbeingTrustedTitle => 'شخص تثق به';

  @override
  String get wellbeingTrustedBody =>
      'قد يخفّف قول ما تشعر به الحمل عنك. فكّر في التحدّث إلى صديق أو فرد من العائلة أو شخص تثق به.';

  @override
  String get wellbeingProfessionalTitle => 'دعم مختص';

  @override
  String get wellbeingProfessionalBody =>
      'يمكن لطبيب أو أخصائي نفسي أو مستشار مؤهل مساعدتك. لا يغني AurenMax عن الرعاية الطبية أو النفسية.';

  @override
  String get wellbeingFoodTitle => 'الطعام وصورة الجسد';

  @override
  String get wellbeingFoodBody =>
      'إذا كانت أفكارك عن الطعام أو الوزن أو المظهر تستهلك جزءًا كبيرًا من يومك، فيمكن لمختص مؤهل دعمك. تجنّب الحميات القاسية ولا تلُم نفسك.';

  @override
  String get wellbeingEverydayTitle => 'خطوات صغيرة اليوم';

  @override
  String get wellbeingEverydayBody =>
      'حاول أن تنام وتأكل بانتظام وتتحرّك قليلًا. الاستراحة الآن أفضل من مسح أو قياس آخر.';

  @override
  String get wellbeingResourcesNote =>
      'تقدّم هذه الشاشة دعمًا عامًا، وليست تشخيصًا أو علاجًا. لا يرسل التطبيق هذه المعلومات إلى أي مكان.';

  @override
  String get wellbeingCheckInTitle => 'لنتوقف لحظة';

  @override
  String get wellbeingCheckInBody =>
      'حاولت المسح عدة مرات اليوم. نتيجة أخرى لن تفيدك الآن. خذ استراحة وعُد غدًا إن أردت.';

  @override
  String get wellbeingLearnMore => 'احصل على دعم';

  @override
  String get wellbeingImOkay => 'أنا بخير';

  @override
  String get wellbeingHistoryTitle => 'سجل الرفاهية';

  @override
  String get wellbeingHistoryBody =>
      'تبقى الإشارات الناتجة عن المسح المتكرر أو رسائل الإرشاد الصعبة على هذا الجهاز. يمكنك حذفها في أي وقت.';

  @override
  String get wellbeingRetentionNote =>
      'تنتهي صلاحية محاولات المسح وتنبيهات الاستراحة بعد 24 ساعة. وتنتهي صلاحية إشارات السلامة الخاصة بالمدرّب بعد 7 أيام. يحذف التطبيق البيانات المنتهية عند تشغيله أو العودة إليه.';

  @override
  String get wellbeingDeleteHistory => 'حذف سجل الرفاهية';

  @override
  String get wellbeingDeleteHistoryConfirm =>
      'هل تريد حذف إشارات الرفاهية وأوقات محاولات المسح؟ لحذف الرسائل، استخدم خيار حذف المحادثة في المدرّب. تُحسب فترة الانتظار من وقت آخر مسح محفوظ.';

  @override
  String get wellbeingDeleteHistoryDone => 'تم حذف سجل الرفاهية.';

  @override
  String get wellbeingDeleteHistoryError =>
      'تعذّر حذف سجل الرفاهية. حاول مرة أخرى.';

  @override
  String get coachDistress =>
      'شكرًا لأنك قلت ذلك. ما تشعر به مهم، ولست مضطرًا لحمل هذا وحدك. إذا أصبح ثقيلًا جدًا، فتحدّث إلى شخص تثق به أو إلى مختص. إذا فكرت في إيذاء نفسك، فاتصل بخدمات الطوارئ المحلية.';

  @override
  String get remindersPaused =>
      'بعض التذكيرات المحفوظة متوقفة مؤقتًا. غيّر أوقاتها أو أوقفها لإخفاء هذه الرسالة.';

  @override
  String get reminderScheduleError =>
      'تعذّر تحديث الإشعارات. أعد فتح التطبيق أو حاول تغيير التذكير مرة أخرى.';

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabProfile => 'حسابي';

  @override
  String get backLabel => 'رجوع';

  @override
  String stepOf(String step, String total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get onboardingPrivateTitle => 'خصوصية بالتصميم';

  @override
  String get onboardingPrivateBody =>
      'تبقى خططك وفحوصاتك وصورك مشفّرة على هاتفك.';

  @override
  String get onboardingHabitsTitle => 'عادات يومية بسيطة';

  @override
  String get onboardingHabitsBody =>
      'خطة قصيرة، ماء ونوم، وسلسلة يمكنك الحفاظ عليها.';

  @override
  String get onboardingProgressTitle => 'تابع تقدّمك';

  @override
  String get onboardingProgressBody =>
      'نقاط XP ورتب العادات وتقارير فحص خاصة دون ضغط.';

  @override
  String get profileEdit => 'تعديل الملف';

  @override
  String get profileBanner => 'اختر الخلفية';

  @override
  String get profileAvatarFlame => 'لهب';

  @override
  String get profileAvatarCrown => 'تاج';

  @override
  String get profileBannerAurora => 'الشفق';

  @override
  String get profileBannerEmber => 'الجمر';

  @override
  String get profileBannerTide => 'المدّ';

  @override
  String get profileBannerMidnight => 'منتصف الليل';

  @override
  String profileLevel(String level) {
    return 'المستوى $level';
  }

  @override
  String get profileLevelLabel => 'المستوى';

  @override
  String get profileTotalXp => 'مجموع XP';

  @override
  String get profileRank => 'الرتبة الحالية';

  @override
  String get profileStreak => 'السلسلة';

  @override
  String get rankProgression => 'تقدّم الرتب';

  @override
  String get lifetimeRank => 'رتبة العادات التراكمية';

  @override
  String get rankLoadError => 'تعذّر تحميل رتبتك.';

  @override
  String get rankProgressionHint =>
      'يُحتسب كل يوم تكسب فيه نقاط خبرة من المهام مرة واحدة لرتبتك التراكمية. لا تؤثر الفحوص أو المظهر فيها.';

  @override
  String get rankLegend => 'الأسطورة';

  @override
  String rankNext(String rank) {
    return 'التالي: $rank';
  }

  @override
  String rankCredits(String xp, String days) {
    return 'نقاط خبرة المهام $xp · الأيام المحتسبة $days';
  }

  @override
  String rankNextRequirement(String xp, String days) {
    return 'نقاط الخبرة المطلوبة $xp · الأيام المطلوبة $days';
  }

  @override
  String rankRemaining(String xp, String days) {
    return 'نقاط الخبرة المتبقية $xp · الأيام المتبقية $days';
  }

  @override
  String get rankTop => 'بلغت أعلى رتبة.';

  @override
  String get achievementsLocked => 'مقفل';

  @override
  String get achievementsUnlocked => 'مفتوح';

  @override
  String get achievementsShowAll => 'عرض الكل';

  @override
  String get profileMembership => 'العضوية';

  @override
  String get profileFreePlanHint =>
      'كل الميزات الأساسية متاحة دون اتصال ودون حساب.';

  @override
  String get profileSettings => 'الإعدادات';

  @override
  String get profilePrivacy => 'الخصوصية والبيانات';

  @override
  String get profilePrivacyLocal =>
      'يبقى ملفك وخططك وفحوصاتك ومحادثاتك ومؤشرات رفاهيتك مشفّرة على هذا الهاتف. لا يوجد حساب ولا مزامنة سحابية.';

  @override
  String get profileDailyCare => 'العناية اليومية';

  @override
  String get communityEntry => 'المجتمع والتحديات';

  @override
  String get communityEntryHint => 'تحديات محلية ولوحات ترتيب ومعاينات للملف';

  @override
  String get communityTitle => 'المجتمع';

  @override
  String get communityIntro =>
      'تحديات محلية ومعاينات صادقة. الميزات عبر الإنترنت غير متصلة في هذه النسخة.';

  @override
  String get communityPreview => 'معاينة';

  @override
  String get communityUnavailable => 'غير متاح';

  @override
  String get communityNotConnected => 'غير متصل';

  @override
  String get leaderboardGlobalTitle => 'لوحة صدارة XP العالمية';

  @override
  String get leaderboardGlobalHint =>
      'مخطط لها لأعضاء يختارون المشاركة، بترتيب حسب XP العادات الموثّق.';

  @override
  String get leaderboardWeeklyTitle => 'لوحة الصدارة الأسبوعية';

  @override
  String get leaderboardWeeklyHint =>
      'يجمع هذا الجهاز نقاط خبرة المهام من الاثنين إلى الأحد بالتوقيت المحلي. ستعتمد أي لوحة صدارة مستقبلية عبر الإنترنت على نقاط يتحقق منها الخادم وأسابيع بالتوقيت العالمي المنسق (UTC).';

  @override
  String get leaderboardUnavailable =>
      'لا توجد حسابات أو خدمة عبر الإنترنت متصلة، لذلك لا يُعرض أي عضو آخر هنا.';

  @override
  String get leaderboardYourTotalXp => 'نقاط XP على هذا الجهاز';

  @override
  String get leaderboardYourWeekXp => 'نقاط خبرتك لهذا الأسبوع المحلي';

  @override
  String get weeklyChallengesTitle => 'تحديات الأسبوع';

  @override
  String get weeklyChallengesHint => 'تقدّم حقيقي من عاداتك على هذا الهاتف.';

  @override
  String get publicProfilePreviewTitle => 'معاينة الملف العام';

  @override
  String get publicProfilePreviewNote =>
      'معاينة على هذا الجهاز فقط. الملفات العامة والمشاركة عبر الإنترنت غير متاحة بعد، ولا شيء يغادر هاتفك.';

  @override
  String get publicProfileNameFallback => 'عضو AurenMax';

  @override
  String get appearanceRankTitle => 'رتبة المظهر';

  @override
  String get appearanceRankNote =>
      'معاينة تصوّرية فقط. لا يقيّم AurenMax الجاذبية ولا يرتّب الأشخاص حسب المظهر. هذه الميزة غير متاحة، ورتب العادات لا تستخدم الفحوصات أو الصور أبدًا.';

  @override
  String get appearanceRankConcept => 'تصوّر';
}
