// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class L10nAr extends L10n {
  L10nAr([String locale = 'ar']) : super(locale);

  @override
  String get otherLanguage => 'Français';

  @override
  String get phone => 'رقم الهاتف';

  @override
  String get phoneWrong => 'رقم موريتاني من 8 أرقام يبدأ بـ 2 أو 3 أو 4';

  @override
  String get pin => 'الرمز السري';

  @override
  String get pinWrong => 'ستة أرقام';

  @override
  String get signIn => 'دخول';

  @override
  String get newPinTitle => 'اختر رمزك السري';

  @override
  String get newPinBody => 'ستة أرقام تعرفها وحدك، بدل الرمز الذي استلمته.';

  @override
  String get currentPin => 'الرمز الحالي';

  @override
  String get newPin => 'الرمز الجديد';

  @override
  String get repeatPin => 'أعد كتابة الرمز الجديد';

  @override
  String get pinDifferent => 'الرمزان مختلفان';

  @override
  String get save => 'حفظ';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get maintenanceTitle => 'تطبيق ثيابي في صيانة';

  @override
  String get maintenanceBody => 'نحسّن الخدمة. عد بعد قليل.';

  @override
  String get updateTitle => 'حدّث التطبيق';

  @override
  String get updateButton => 'تحديث';

  @override
  String get offlineTitle => 'لا يوجد اتصال';

  @override
  String get errorTitle => 'حدث خطأ';

  @override
  String get errorBody => 'أعد المحاولة بعد قليل.';

  @override
  String get language => 'اللغة';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get error_credentials_invalid => 'الرقم أو الرمز السري غير صحيح.';

  @override
  String get error_current_pin_wrong => 'الرمز الحالي غير صحيح.';

  @override
  String get error_pin_too_simple => 'هذا الرمز سهل التخمين. اختر غيره.';

  @override
  String get error_rate_limited => 'محاولات كثيرة. انتظر دقيقة.';

  @override
  String get error_validation_failed => 'راجع ما كتبته.';

  @override
  String get error_offline => 'لا يوجد اتصال بالإنترنت.';

  @override
  String hourMorning(String hour) {
    return '$hour صباحاً';
  }

  @override
  String hourNoon(String hour) {
    return '$hour ظهراً';
  }

  @override
  String hourEvening(String hour) {
    return '$hour مساءً';
  }

  @override
  String version(String number) {
    return 'النسخة $number';
  }

  @override
  String bagCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count كيس',
      many: '$count كيساً',
      few: '$count أكياس',
      two: 'كيسان',
      one: 'كيس واحد',
    );
    return '$_temp0';
  }

  @override
  String pieceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قطعة',
      many: '$count قطعة',
      few: '$count قطع',
      two: 'قطعتان',
      one: 'قطعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String laundryNamed(String name) {
    return 'مغسلة $name';
  }

  @override
  String get appTitle => 'ثيابي للمغاسل';

  @override
  String get tagline => 'اغسل ما نرسله إليك، وأبلغنا عندما يجهز.';

  @override
  String get accountsFromThiyabi =>
      'تنشئ إدارة ثيابي الحسابات بعد توقيع العقد.';

  @override
  String get updateBody => 'هذه النسخة قديمة. حدّثها لتتابع العمل.';

  @override
  String get tabJobs => 'الأعمال';

  @override
  String get tabLaundry => 'المغسلة';

  @override
  String get today => 'اليوم';

  @override
  String get tomorrow => 'غداً';

  @override
  String get yesterday => 'أمس';

  @override
  String readyBefore(String day, String hour) {
    return 'جاهز $day قبل $hour';
  }

  @override
  String get state_incoming => 'قادم';

  @override
  String get state_to_count => 'جديد';

  @override
  String get state_washing => 'قيد الغسيل';

  @override
  String get state_ready => 'جاهز';

  @override
  String get state_gone => 'غادر';

  @override
  String get state_hold => 'معلّق';

  @override
  String get sectionTodo => 'للعمل الآن';

  @override
  String get sectionReady => 'في انتظار السائق';

  @override
  String get sectionComing => 'في الطريق إليك';

  @override
  String get noJobs => 'لا توجد أعمال الآن. ستظهر هنا.';

  @override
  String get offlineJobs => 'لا يوجد اتصال. هذه آخر الأعمال المعروفة.';

  @override
  String get paused =>
      'أوقفت استقبال الطلبات الجديدة. يمكنك تشغيله من «المغسلة».';

  @override
  String get driverComes => 'السائق سيأتي لأخذه';

  @override
  String get notCollectedYet => 'السائق لم يأخذ الأكياس من الزبون بعد';

  @override
  String get holdBody => 'نراجع مشكلة في هذا الطلب. لا تغسله قبل أن نتصل بك.';

  @override
  String get receive => 'استلمت الأكياس';

  @override
  String get receiveTitle => 'استلام الأكياس';

  @override
  String get receiveBody => 'ضع علامة على كل كيس وصل، مع رقم ختمه.';

  @override
  String get tickAll => 'ضع علامة على كل الأكياس.';

  @override
  String get countTitle => 'عدّ القطع';

  @override
  String get countHint =>
      'اضغط على الرقم لكتابته. يمكنك تصحيح العد خلال 15 دقيقة.';

  @override
  String get correctHint => 'صحّح العدد ثم احفظ.';

  @override
  String howMany(String name) {
    return 'كم قطعة: $name';
  }

  @override
  String oneLess(String what) {
    return 'إنقاص: $what';
  }

  @override
  String oneMore(String what) {
    return 'زيادة: $what';
  }

  @override
  String get separateWhites => 'البياض وحده';

  @override
  String get lightStarch => 'نشا خفيف';

  @override
  String get startWashing => 'ابدأ الغسيل';

  @override
  String get saveCount => 'احفظ التصحيح';

  @override
  String fixCountUntil(String hour) {
    return 'تصحيح العد (حتى $hour)';
  }

  @override
  String get washingDone => 'الغسيل جاهز';

  @override
  String get readyTitle => 'هل كل الملابس جاهزة؟';

  @override
  String readyBody(String pieces) {
    return '$pieces مغسولة وفي أكياسها. سيأتي السائق لأخذها.';
  }

  @override
  String get readyYes => 'نعم، جاهزة';

  @override
  String get notYet => 'ليس بعد';

  @override
  String get sayCode => 'اقرأ هذا الرمز للسائق';

  @override
  String get problem => 'مشكلة؟';

  @override
  String get problemCall => 'مشكلة؟ أبلغنا';

  @override
  String get callThiyabi => 'اتصل بالإدارة';

  @override
  String get issueTitle => 'ما المشكلة؟';

  @override
  String get issue_stain => 'بقعة قبل الغسيل';

  @override
  String get issue_damaged => 'ملابس ممزقة أو تالفة';

  @override
  String get issue_wrong_bag => 'كيس ناقص أو ليس من هذا الطلب';

  @override
  String get issue_missing_piece => 'قطعة ناقصة';

  @override
  String get issue_other => 'مشكلة أخرى';

  @override
  String get wrongBagHint => 'سيتوقف هذا الطلب حتى ترد الإدارة.';

  @override
  String get note => 'ملاحظة (اختياري)';

  @override
  String get photo => 'التقط صورة';

  @override
  String get photoTaken => 'الصورة جاهزة، التقط غيرها';

  @override
  String get sendIssue => 'أرسل إلى الإدارة';

  @override
  String get issueSent => 'وصلت المشكلة إلى الإدارة.';

  @override
  String get jobClosedTitle => 'تغيّر هذا الطلب';

  @override
  String get jobClosedBody => 'أنجزه شخص آخر، أو غيّرته الإدارة.';

  @override
  String get backToJobs => 'العودة إلى الأعمال';

  @override
  String get load => 'حمل المغسلة';

  @override
  String loadOf(String load) {
    return '$load قطعة في اليوم';
  }

  @override
  String get newOrders => 'الطلبات الجديدة';

  @override
  String get accept => 'أستقبلها';

  @override
  String get pause => 'متوقفة';

  @override
  String get pauseHint => 'عند التوقف تبقى الطلبات التي وصلتك.';

  @override
  String get pausedByThiyabi =>
      'أوقفت الإدارة الطلبات الجديدة لمغسلتك. اتصل بنا.';

  @override
  String get error_account_locked =>
      'الحساب مقفل. حاول بعد 15 دقيقة أو اتصل بالإدارة.';

  @override
  String get error_bags_mismatch => 'هذه ليست أكياس هذا الطلب.';

  @override
  String get error_count_empty => 'عدّ قطعة واحدة على الأقل.';

  @override
  String get error_count_locked => 'انتهت 15 دقيقة. اتصل بالإدارة لتصحيح العد.';

  @override
  String get error_changed =>
      'تغيّر هذا الطلب، أو لم تصلنا بعد تحديثات السائق. حاول بعد قليل أو اتصل بالإدارة.';

  @override
  String get tabMoney => 'مستحقاتي';

  @override
  String get moneySubtitle => 'ما كسبته وما دُفع لك';

  @override
  String get moneyWaiting => 'مبلغ في الانتظار';

  @override
  String nextPayout(String day) {
    return 'الدفعة القادمة: $day';
  }

  @override
  String get historyTitle => 'الأعمال المنتهية';

  @override
  String get historyHint => 'ابحث عن طلب أو اختر شهرًا';

  @override
  String get sinceLastPayout => 'لم تُدفع بعد';

  @override
  String get nothingWaiting =>
      'لا مبالغ في الانتظار. يظهر هنا كل طلب عندما يجهز.';

  @override
  String get payouts => 'الدفعات';

  @override
  String get noPayouts => 'لا دفعات حتى الآن. تُدفع المستحقات كل خميس.';

  @override
  String get showMore => 'عرض المزيد';

  @override
  String orderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلب',
      many: '$count طلبًا',
      few: '$count طلبات',
      two: 'طلبان',
      one: 'طلب واحد',
    );
    return '$_temp0';
  }

  @override
  String untilDay(String day) {
    return 'حتى $day';
  }

  @override
  String referenceOf(String reference) {
    return 'بنكيلي $reference';
  }

  @override
  String get payoutPaid => 'مدفوع';

  @override
  String get payoutPrepared => 'قيد التحضير';

  @override
  String get paymentWaiting => 'في الانتظار';

  @override
  String get payoutTitle => 'طلبات هذه الدفعة';

  @override
  String get findOrder => 'رقم الطلب';

  @override
  String get monthBefore => 'الشهر السابق';

  @override
  String get monthAfter => 'الشهر التالي';

  @override
  String get nothingFound => 'لا يوجد طلب بهذا الرقم.';

  @override
  String get nothingThatMonth => 'لا أعمال منتهية في هذا الشهر.';

  @override
  String get monthEarned => 'ما كسبته في هذا الشهر';

  @override
  String get ordersWord => 'الطلبات';

  @override
  String get piecesWord => 'القطع';

  @override
  String get jobAmount => 'قيمة هذا العمل';

  @override
  String get washingNow => 'قيد الغسيل الآن';

  @override
  String get lastJobs => 'آخر الأعمال المنتهية';

  @override
  String get pricePerPiece => 'ما تكسبه عن كل قطعة';

  @override
  String get step_coming =>
      'الآن دور السائق: عليه أولاً أن يأخذ الأكياس من الزبون في تطبيقه. ستصلك قريباً.';

  @override
  String get step_receive => 'الأكياس في الطريق. أكّد استلامها عندما تصل.';

  @override
  String get step_count =>
      'الأكياس عندك. عدّ القطع، وبعدها يمكنك أن تقول إن الغسيل جاهز.';

  @override
  String get step_wash => 'اغسل القطع ثم اضغط «الغسيل جاهز». سيظهر رمز السائق.';

  @override
  String get step_ready => 'انتهى العمل. اقرأ هذا الرمز للسائق عندما يأتي.';

  @override
  String get pageOfJob => 'تفاصيل الطلب';

  @override
  String get path_taken => 'السائق يأخذ الأكياس من الزبون';

  @override
  String get path_received => 'تستلم الأكياس';

  @override
  String get path_counted => 'تعدّ القطع وتعرف ما ستكسبه';

  @override
  String get path_washed => 'تغسل ثم تضغط «الغسيل جاهز»';

  @override
  String get path_code => 'تقرأ الرمز للسائق عندما يأتي';

  @override
  String get pathTitle => 'خطوات هذا الطلب';

  @override
  String newJobs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلب جديد',
      many: '$count طلباً جديداً',
      few: '$count طلبات جديدة',
      two: 'طلبان جديدان',
      one: 'طلب جديد',
    );
    return '$_temp0';
  }

  @override
  String bagsOnTheWay(String code) {
    return '$code: السائق أخذ الأكياس وهو قادم';
  }

  @override
  String get sectionTonight => 'للإنهاء اليوم';

  @override
  String tonightBefore(String hour) {
    return 'يجب أن يجهز قبل $hour';
  }

  @override
  String get tonightDone => 'كل شيء جاهز لهذا المساء';

  @override
  String get tonightNothing => 'لا شيء للإنهاء اليوم';

  @override
  String tonightReady(String ready, String total) {
    return '$ready من $total جاهز';
  }

  @override
  String get tonightLate => 'انتهى الوقت';

  @override
  String timeLeft(String time) {
    return 'بقي $time';
  }

  @override
  String hoursLeft(String hours, String minutes) {
    return '$hours س $minutes د';
  }

  @override
  String minutesLeft(String minutes) {
    return '$minutes د';
  }

  @override
  String visitAt(String hour) {
    return 'يمر السائق حوالي $hour.';
  }

  @override
  String visitTakes(String orders) {
    return 'يأخذ: $orders';
  }

  @override
  String visitLeaves(String orders) {
    return 'يترك: $orders';
  }

  @override
  String get oneCode => 'رمز واحد للسائق، لكل هذه الطلبات';

  @override
  String recounted(String pieces) {
    return 'أعدت العدّ: $pieces';
  }

  @override
  String get tickOrders => 'ضع علامة على كل أكياس الطلب لتأكيده.';

  @override
  String receiveAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'استلم كل شيء: $count طلب',
      many: 'استلم كل شيء: $count طلباً',
      few: 'استلم كل شيء: $count طلبات',
      two: 'استلم كل شيء: طلبان',
      one: 'استلم كل شيء: طلب واحد',
      zero: 'استلم كل شيء: لا طلبات',
    );
    return '$_temp0';
  }
}
