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
  String get appTitle => 'ثيابي للسائقين';

  @override
  String get tagline => 'جولتك، عنواناً بعد عنوان.';

  @override
  String get accountsFromThiyabi => 'تنشئ إدارة ثيابي حسابات السائقين.';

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
  String get updateBody => 'هذه النسخة قديمة. حدّثها لتكمل جولتك.';

  @override
  String get updateButton => 'تحديث';

  @override
  String get offlineTitle => 'لا يوجد اتصال';

  @override
  String get errorTitle => 'حدث خطأ';

  @override
  String get errorBody => 'أعد المحاولة بعد قليل.';

  @override
  String get round => 'الجولة';

  @override
  String get remaining => 'متبقية';

  @override
  String get done => 'منجزة';

  @override
  String get cashHeld => 'النقد معك';

  @override
  String get onDuty => 'في الخدمة';

  @override
  String get offDuty => 'خارج الخدمة';

  @override
  String get offlineRound => 'لا يوجد اتصال. جولتك محفوظة في الهاتف.';

  @override
  String get stuckTitle => 'طلب يحتاج إلى الإدارة';

  @override
  String get callDispatch => 'اتصل بالإدارة';

  @override
  String get settled => 'تم الحل، أزل الرسالة';

  @override
  String get kind_pickup => 'استلام';

  @override
  String get kind_dropoff => 'إيداع';

  @override
  String get kind_collect => 'أخذ';

  @override
  String get kind_delivery => 'توصيل';

  @override
  String get kind_other => 'مهمة';

  @override
  String get stop_failed => 'لم يتم';

  @override
  String get stopClosedTitle => 'انتهت هذه الخطوة';

  @override
  String get stopClosedBody => 'أُنجزت أو غيّرتها الإدارة.';

  @override
  String get backToRound => 'العودة إلى الجولة';

  @override
  String get setOff => 'انطلق';

  @override
  String get arrived => 'وصلت';

  @override
  String get openInMaps => 'افتح في خرائط Google';

  @override
  String get callCustomer => 'اتصال بالزبون';

  @override
  String get callLaundry => 'اتصال بالمغسلة';

  @override
  String get pickupFirst => 'استلم أكياس هذا الطلب من الزبون أولاً.';

  @override
  String get collectFirst => 'خذ أكياس هذا الطلب من المغسلة أولاً.';

  @override
  String get sealTitle => 'رقّم واختم الأكياس';

  @override
  String get sealBody => 'ضع ختماً على كل كيس ثم علّمه هنا';

  @override
  String get addBag => '+ كيس آخر';

  @override
  String get removeBag => 'إزالة الكيس';

  @override
  String get customerCode => 'رمز الزبون';

  @override
  String get customerCodeWhy => 'يؤكد أن الأكياس أُخذت من صاحبها.';

  @override
  String get noCode => 'لا يوجد رمز؟';

  @override
  String get noCodeWhy => 'لماذا لا يوجد رمز؟';

  @override
  String get haveCode => 'لدي الرمز';

  @override
  String get noCode_no_phone => 'الهاتف ليس مع الزبون';

  @override
  String get noCode_refused => 'رفض إعطاء الرمز';

  @override
  String get noCode_other => 'سبب آخر';

  @override
  String get confirmPickup => 'تأكيد الاستلام';

  @override
  String get customerProblem => 'مشكلة مع الزبون';

  @override
  String get laundryProblem => 'مشكلة في المغسلة';

  @override
  String get laundryConfirms => 'تؤكد المغسلة الاستلام من تطبيقها.';

  @override
  String get confirmDropoff => 'سلّمت الأكياس';

  @override
  String get collectTitle => 'خذ الأكياس الجاهزة';

  @override
  String get laundryCode => 'رمز المغسلة';

  @override
  String get wrongBag => 'الكيس غير مطابق';

  @override
  String get confirmCollect => 'أخذت الأكياس';

  @override
  String get amountDue => 'المبلغ المطلوب';

  @override
  String get paid => 'مدفوع';

  @override
  String get cash => 'نقداً';

  @override
  String get bankily => 'بنكيلي';

  @override
  String get bankilyReference => 'مرجع التحويل';

  @override
  String get bagsGiven => 'سلّمت الأكياس للزبون';

  @override
  String get confirmDelivery => 'تم التوصيل';

  @override
  String get troubleTitle => 'ما المشكلة؟';

  @override
  String get reason_no_answer => 'الزبون لا يجيب';

  @override
  String get reason_absent => 'الزبون غير موجود';

  @override
  String get reason_refused => 'الزبون يرفض';

  @override
  String get reason_wrong_address => 'العنوان خاطئ';

  @override
  String get reason_bag_mismatch => 'كيس ناقص أو ليس لنا أو ختمه مكسور';

  @override
  String get reason_laundry_closed => 'المغسلة مغلقة';

  @override
  String get reason_other => 'سبب آخر';

  @override
  String get whichOrder => 'أي طلب؟';

  @override
  String get note => 'ملاحظة (اختياري)';

  @override
  String get photo => 'التقط صورة (اختياري)';

  @override
  String get photoAsked => 'التقط صورة للكيس';

  @override
  String get photoTaken => '✓ الصورة جاهزة، التقط أخرى';

  @override
  String get closeStop => 'إغلاق المهمة';

  @override
  String get next_dispatch =>
      'تُغلق المهمة، وتقرر الإدارة ما بعدها. تابع جولتك.';

  @override
  String get next_delivery =>
      'أعد الأكياس إلى المكتب. ستحدد الإدارة موعداً جديداً.';

  @override
  String get next_laundry_closed =>
      'احتفظ بالأكياس معك. ستختار الإدارة مغسلة أخرى.';

  @override
  String get next_bag_mismatch =>
      'يتوقف الطلب حتى تراجعه الإدارة. لا تأخذ الكيس المشكوك فيه.';

  @override
  String get language => 'اللغة';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get error_credentials_invalid => 'الرقم أو الرمز السري غير صحيح.';

  @override
  String get error_current_pin_wrong => 'الرمز الحالي غير صحيح.';

  @override
  String get error_account_locked =>
      'الحساب مقفل. أعد المحاولة بعد 15 دقيقة أو اتصل بالإدارة.';

  @override
  String get error_pin_too_simple => 'هذا الرمز سهل التخمين. اختر غيره.';

  @override
  String get error_rate_limited => 'محاولات كثيرة. انتظر دقيقة.';

  @override
  String get error_validation_failed => 'راجع ما كتبته.';

  @override
  String get error_off_duty => 'ابدأ الخدمة أولاً: يجب أن يكون الضوء أخضر.';

  @override
  String get error_code_wrong => 'الرمز غير صحيح. اطلبه مرة أخرى.';

  @override
  String get error_bags_mismatch => 'هذه ليست أكياس هذا الطلب.';

  @override
  String get error_amount_mismatch => 'تغيّر المبلغ المطلوب. راجعه ثم أكّد.';

  @override
  String get error_reference_used => 'استُعمل هذا المرجع لطلب آخر.';

  @override
  String get error_changed => 'تغيّر هذا الطلب. لا تكمل قبل الاتصال بالإدارة.';

  @override
  String get error_offline => 'لا يوجد اتصال بالإنترنت.';

  @override
  String beforeHour(String hour) {
    return 'قبل $hour';
  }

  @override
  String hoursBetween(String from, String to) {
    return '$from – $to';
  }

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
  String dueAt(String day, String hour) {
    return 'الموعد المطلوب: $day قبل $hour';
  }

  @override
  String stuckOrder(String code) {
    return 'الطلب $code متوقف';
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
  String leaveBags(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تسليم $count كيس',
      many: 'تسليم $count كيساً',
      few: 'تسليم $count أكياس',
      two: 'تسليم كيسين',
      one: 'تسليم كيس واحد',
    );
    return '$_temp0';
  }

  @override
  String unsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إجراء لم يُرسل بعد',
      many: '$count إجراءً لم يُرسل بعد',
      few: '$count إجراءات لم تُرسل بعد',
      two: 'إجراءان لم يُرسلا بعد',
      one: 'إجراء واحد لم يُرسل بعد',
    );
    return '$_temp0';
  }

  @override
  String signOutLater(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'انتظر إرسال $count إجراء قبل الخروج.',
      many: 'انتظر إرسال $count إجراءً قبل الخروج.',
      few: 'انتظر إرسال $count إجراءات قبل الخروج.',
      two: 'انتظر إرسال إجراءين قبل الخروج.',
      one: 'انتظر إرسال إجراء واحد قبل الخروج.',
    );
    return '$_temp0';
  }

  @override
  String noAnswerRule(int calls) {
    return '«الزبون لا يجيب» متاح بعد 10 دقائق من الوصول واتصالين. اتصالاتك: $calls';
  }

  @override
  String get tabRound => 'الجولة';

  @override
  String get tabProfile => 'حسابي';

  @override
  String get thenTitle => 'بعد ذلك';

  @override
  String get stepLeave => 'الانطلاق';

  @override
  String get stepArrive => 'الوصول';

  @override
  String get stepBags => 'الأكياس';

  @override
  String get tapLeave => 'اضغط «انطلق» حين تبدأ الطريق.';

  @override
  String get tapArrived => 'اضغط «وصلت» حين تكون أمام الباب.';

  @override
  String get askCode => 'اطلب الرمز من الزبون';

  @override
  String get missingPickup => 'علّم كل الأكياس واكتب الرمز أولاً.';

  @override
  String get takeMoney => 'خذ المبلغ من الزبون';

  @override
  String get nothingToTake => 'لا تأخذ مالاً، الطلب مدفوع';

  @override
  String get giveBags => 'سلّم الأكياس';

  @override
  String get missingDelivery => 'علّم «سلّمت الأكياس للزبون» أولاً.';

  @override
  String get missingReference => 'اكتب مرجع التحويل أولاً.';

  @override
  String get tickLeft => 'علّم كل كيس تتركه في المغسلة';

  @override
  String get missingDropoff => 'علّم كل أكياس الطلب أولاً.';

  @override
  String get tickTaken => 'علّم كل كيس تأخذه';

  @override
  String get askLaundryCode => 'اطلب الرمز من المغسلة: رمز واحد للكل';

  @override
  String get missingCollect => 'علّم الأكياس واكتب رمز المغسلة أولاً.';

  @override
  String get vehicle => 'المركبة';

  @override
  String get duty => 'الخدمة';

  @override
  String laundryNamed(String name) {
    return 'مغسلة $name';
  }

  @override
  String task_pickup(String name) {
    return 'خذ الأكياس من $name';
  }

  @override
  String task_dropoff(String name) {
    return 'اترك الأكياس في $name';
  }

  @override
  String task_collect(String name) {
    return 'خذ الأكياس النظيفة من $name';
  }

  @override
  String task_delivery(String name) {
    return 'أوصل الأكياس إلى $name';
  }

  @override
  String cashOf(String held, String limit) {
    return '$held من أصل $limit';
  }

  @override
  String get continueMission => 'تابع المهمة';

  @override
  String get goOnDuty => 'ابدأ الخدمة';

  @override
  String get lightOff => 'أنت خارج الخدمة';

  @override
  String get lightOffBody =>
      'اضغط «ابدأ الخدمة»: يضيء الضوء الأخضر وتبدأ مهامك.';

  @override
  String goToCustomer(String name) {
    return 'اذهب إلى $name';
  }

  @override
  String goToLaundry(String name) {
    return 'اذهب إلى $name';
  }

  @override
  String get tabCash => 'النقد';

  @override
  String get cashSubtitle => 'سلّمه للمكتب كل مساء';

  @override
  String get cashToHandOver => 'النقد معي';

  @override
  String get noCash => 'لا نقد معك الآن.';

  @override
  String paymentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دفعة',
      many: '$count دفعة',
      few: '$count دفعات',
      two: 'دفعتان',
      one: 'دفعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String sendFirst(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إجراء لم يُرسل بعد. انتظر الشبكة ثم سلّم النقد.',
      many: '$count إجراءً لم يُرسل بعد. انتظر الشبكة ثم سلّم النقد.',
      few: '$count إجراءات لم تُرسل بعد. انتظر الشبكة ثم سلّم النقد.',
      two: 'إجراءان لم يُرسلا بعد. انتظر الشبكة ثم سلّم النقد.',
      one: 'إجراء واحد لم يُرسل بعد. انتظر الشبكة ثم سلّم النقد.',
    );
    return '$_temp0';
  }

  @override
  String get officeCounts => 'المكتب يعدّ ما سلّمته';

  @override
  String get nextHandover =>
      'النقد الجديد يُسلَّم بعد أن ينتهي المكتب من العد.';

  @override
  String get cashLines => 'من أين جاء';

  @override
  String get pastHandovers => 'ما سلّمته سابقًا';

  @override
  String get noHandovers => 'لم تسلّم أي نقد بعد.';

  @override
  String get handOver => 'تسليم النقد';

  @override
  String get handOverBody => 'عُدّ النقد أولًا ثم اكتب المبلغ.';

  @override
  String get youCounted => 'كم عددت؟ (أوقية)';

  @override
  String get handOverConfirm => 'سلّمت النقد للمكتب';

  @override
  String get handedOver => 'تم إبلاغ المكتب.';

  @override
  String cashMissing(String amount) {
    return 'ينقص $amount. عُدّ مرة أخرى.';
  }

  @override
  String cashExtra(String amount) {
    return 'زيادة $amount.';
  }

  @override
  String get waitingOffice => 'قيد العد';

  @override
  String get exact => 'مطابق';

  @override
  String get short => 'ناقص';

  @override
  String get over => 'زائد';

  @override
  String get myDays => 'أيامي السابقة';

  @override
  String get myDaysHint => 'المهام والنقد، شهرًا بشهر';

  @override
  String get noDays => 'لا مهام منتهية في هذا الشهر.';

  @override
  String get cashTaken => 'النقد الذي استلمته';

  @override
  String get missionsWord => 'المهام';

  @override
  String get daysWord => 'الأيام';

  @override
  String missionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة',
      many: '$count مهمة',
      few: '$count مهام',
      two: 'مهمتان',
      one: 'مهمة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get monthBefore => 'الشهر السابق';

  @override
  String get monthAfter => 'الشهر التالي';

  @override
  String dayAndTime(String day, String time) {
    return '$day · $time';
  }

  @override
  String get error_handover_open => 'المكتب لم يعدّ التسليم السابق بعد.';

  @override
  String get error_nothing_to_hand_over => 'لا نقد معك لتسليمه.';

  @override
  String wasMissing(String amount) {
    return 'نقص $amount';
  }

  @override
  String wasExtra(String amount) {
    return 'زيادة $amount';
  }

  @override
  String get comingTitle => 'الأيام القادمة';

  @override
  String get comingHint =>
      'هذه المهام لك. اضغط على مهمة لتراها أو لتبدأها قبل موعدها.';

  @override
  String get doItToday => 'ابدأها اليوم';

  @override
  String get earlyHint => 'الغسيل جاهز. اتصل بالزبون أولاً ليكون في البيت.';

  @override
  String newMissions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة جديدة',
      many: '$count مهمة جديدة',
      few: '$count مهام جديدة',
      two: 'مهمتان جديدتان',
      one: 'مهمة جديدة',
    );
    return '$_temp0';
  }

  @override
  String get openMission => 'افتح المهمة';

  @override
  String get earlyPickupHint =>
      'اختار الزبون هذا الموعد. للذهاب قبله، اتصل به أولاً.';

  @override
  String get earlyTitle => 'هل وافق الزبون على اليوم؟';

  @override
  String get earlyBody => 'اتصل به قبل أن تنطلق. ستنتقل المهمة إلى جولة اليوم.';

  @override
  String get earlyYes => 'نعم، أنطلق الآن';

  @override
  String get earlyNo => 'ليس اليوم';

  @override
  String get midnight => 'منتصف الليل';

  @override
  String around(String hour) {
    return 'حوالي $hour';
  }

  @override
  String get part_collect => 'الاستلام من الزبائن';

  @override
  String get part_deliver => 'التسليم للزبائن';

  @override
  String task_visit(String name) {
    return 'مرّ على $name';
  }

  @override
  String orderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلب',
      many: '$count طلباً',
      few: '$count طلبات',
      two: 'طلبان',
      one: 'طلب واحد',
      zero: 'لا طلبات',
    );
    return '$_temp0';
  }

  @override
  String toLeave(String load) {
    return 'للترك: $load';
  }

  @override
  String toTake(String load) {
    return 'للأخذ: $load';
  }

  @override
  String notReady(String codes) {
    return 'غير جاهز بعد: $codes';
  }

  @override
  String get notReadyBody =>
      'اطلبها من المغسلة قبل أن تذهب. تظهر هنا بعد أن تضغط المغسلة «الغسيل جاهز».';

  @override
  String get allDone => 'أنهيت كل مهامك';

  @override
  String get nothingYet => 'لا مهام لك الآن';

  @override
  String get noWaiting => 'ستظهر المهام الجديدة هنا وحدها.';

  @override
  String newOrders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلب جديد في الانتظار.',
      many: '$count طلباً جديداً في الانتظار.',
      few: '$count طلبات جديدة في الانتظار.',
      two: 'طلبان جديدان في الانتظار.',
      one: 'طلب جديد واحد في الانتظار.',
    );
    return '$_temp0';
  }

  @override
  String comeAt(String hour) {
    return 'تصل إلى هنا عند $hour.';
  }

  @override
  String get comeWhenSent => 'تظهر هنا حين ترسلها لك الإدارة.';

  @override
  String get cashToGive => 'سلّم النقد إلى المكتب';
}
