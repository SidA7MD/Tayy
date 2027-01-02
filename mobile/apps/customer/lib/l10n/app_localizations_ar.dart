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
  String get retry => 'إعادة المحاولة';

  @override
  String get maintenanceTitle => 'تطبيق ثيابي في صيانة';

  @override
  String get maintenanceBody => 'نحسّن الخدمة. عد بعد قليل.';

  @override
  String get updateTitle => 'حدّث التطبيق';

  @override
  String get updateBody => 'هذه النسخة قديمة. حدّثها لتتابع طلباتك.';

  @override
  String get updateButton => 'تحديث';

  @override
  String get offlineTitle => 'لا يوجد اتصال';

  @override
  String get offlineBody => 'تحقق من الإنترنت ثم أعد المحاولة.';

  @override
  String get errorTitle => 'حدث خطأ';

  @override
  String get errorBody => 'أعد المحاولة بعد قليل.';

  @override
  String errorReference(String traceId) {
    return 'المرجع: $traceId';
  }

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get phone => 'رقم الهاتف';

  @override
  String get phoneWrong => 'رقم موريتاني من 8 أرقام يبدأ بـ 2 أو 3 أو 4';

  @override
  String get continueButton => 'متابعة';

  @override
  String get codeTitle => 'أدخل الرمز';

  @override
  String codeSentWhatsApp(String phone) {
    return 'أرسلنا رمزاً عبر واتساب إلى $phone';
  }

  @override
  String codeSentSms(String phone) {
    return 'أرسلنا رمزاً عبر رسالة نصية إلى $phone';
  }

  @override
  String resendIn(int seconds) {
    return 'إعادة الإرسال بعد $seconds ث';
  }

  @override
  String get resend => 'إعادة إرسال الرمز';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get nameRequired => 'اكتب اسمك';

  @override
  String get district => 'الحي';

  @override
  String get districtRequired => 'اختر حيك';

  @override
  String get districtSoon => 'قريباً';

  @override
  String get acceptTerms => 'أوافق على الشروط وسياسة الخصوصية';

  @override
  String get readTerms => 'قراءة الشروط';

  @override
  String get termsRequired => 'يجب الموافقة على الشروط';

  @override
  String get newPhoneSignUp => 'هذا الرقم ليس لديه حساب بعد. أكمل إنشاء حسابك.';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get error_otp_invalid => 'الرمز غير صحيح';

  @override
  String get error_otp_expired => 'انتهت صلاحية الرمز. اطلب رمزاً جديداً.';

  @override
  String get error_otp_attempts_exhausted =>
      'محاولات كثيرة. اطلب رمزاً جديداً.';

  @override
  String get error_rate_limited => 'طلبات كثيرة. حاول بعد قليل.';

  @override
  String get error_phone_blocked => 'هذا الرقم موقوف. تواصل مع الدعم.';

  @override
  String get error_signup_token_invalid => 'انتهت المهلة. ابدأ من جديد.';

  @override
  String get error_terms_outdated => 'تغيّرت الشروط. أعد فتح التطبيق.';

  @override
  String get error_validation_failed => 'تحقق من المعلومات.';

  @override
  String get error_offline => 'لا يوجد اتصال. تحقق من الإنترنت.';

  @override
  String goodMorning(String name) {
    return 'صباح الخير، $name';
  }

  @override
  String goodEvening(String name) {
    return 'مساء الخير، $name';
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
  String get status_booked => 'تم الحجز';

  @override
  String get status_pickup_en_route => 'السائق في الطريق';

  @override
  String get status_collected => 'تم الاستلام';

  @override
  String get status_washing => 'في الغسيل';

  @override
  String get status_ready => 'جاهز';

  @override
  String get status_out_for_delivery => 'في الطريق إليك';

  @override
  String get status_delivered => 'تم التسليم';

  @override
  String get status_cancelled => 'ملغى';

  @override
  String get status_on_hold => 'الدعم يتابع طلبك';

  @override
  String get status_unknown => 'قيد المتابعة';

  @override
  String get pickupCode => 'رمز الاستلام';

  @override
  String get step_washing => 'الغسيل';

  @override
  String get priceEstimate => 'تقدير';

  @override
  String get priceFinal => 'السعر النهائي';

  @override
  String get priceAfterCount => 'يُحدَّد السعر بعد عدّ القطع';

  @override
  String get deliveryFee => 'رسوم التوصيل';

  @override
  String get cancelOrder => 'إلغاء الطلب';

  @override
  String cancelTitle(String code) {
    return 'لماذا تلغي طلبك $code؟';
  }

  @override
  String get cancel_changed_mind => 'غيّرت رأيي';

  @override
  String get cancel_wrong_time => 'الموعد لا يناسبني';

  @override
  String get cancel_wrong_address => 'العنوان غير صحيح';

  @override
  String get cancel_other => 'سبب آخر';

  @override
  String get keepOrder => 'الاحتفاظ بالطلب';

  @override
  String get error_order_locked =>
      'فات الأوان لتغيير الطلب من هنا. تواصل مع الدعم.';

  @override
  String get error_not_found => 'لم نجد هذا الطلب.';

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabOrders => 'طلباتي';

  @override
  String get tabAccount => 'حسابي';

  @override
  String get today => 'اليوم';

  @override
  String get tomorrow => 'غداً';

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
  String hoursFromTo(String start, String end) {
    return 'من $start إلى $end';
  }

  @override
  String dayAndHours(String day, String hours) {
    return '$day، $hours';
  }

  @override
  String beforeHour(String day, String hour) {
    return '$day قبل $hour';
  }

  @override
  String comingBack(String when) {
    return 'ستصلك $when';
  }

  @override
  String atHour(String day, String hour) {
    return '$day، $hour';
  }

  @override
  String get pickupFrom => 'الاستلام من';

  @override
  String get homeTagline => 'نأخذ ملابسك اليوم ونعيدها نظيفة غداً.';

  @override
  String get nextWindow => 'أقرب موعد للاستلام';

  @override
  String get prices => 'الأسعار';

  @override
  String get perPiece => 'للقطعة الواحدة';

  @override
  String get ongoing => 'جارية الآن';

  @override
  String get ordersSubtitle => 'كل ما أرسلته إلينا';

  @override
  String get ordersEmpty => 'لم ترسل إلينا شيئاً بعد.';

  @override
  String get showMore => 'عرض المزيد';

  @override
  String get head_booked => 'تم حجز الاستلام';

  @override
  String get head_pickup_en_route => 'السائق في الطريق';

  @override
  String get head_collected => 'استلمنا ملابسك';

  @override
  String get head_washing => 'ملابسك في الغسيل';

  @override
  String get head_ready => 'ملابسك جاهزة';

  @override
  String get head_out_for_delivery => 'ملابسك في الطريق';

  @override
  String get head_delivered => 'تم التسليم';

  @override
  String get head_cancelled => 'أُلغي الطلب';

  @override
  String get pickupCodeHint => 'لا تعطِ الرمز إلا عند تسليم الأكياس للسائق.';

  @override
  String get step_picked_up => 'تم الاستلام';

  @override
  String get step_counted => 'تم عدّ القطع';

  @override
  String get step_ready => 'جاهز';

  @override
  String get step_delivered => 'التوصيل';

  @override
  String get language => 'اللغة';

  @override
  String get book => 'اطلب الاستلام';

  @override
  String stepOf(int step, int total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get goBack => 'رجوع';

  @override
  String get bagsTitle => 'كم كيساً لديك؟';

  @override
  String get bagsSubtitle => 'ضع ملابسك في أي كيس. نعدّ القطع بعد الاستلام.';

  @override
  String bagsCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'كيس',
      many: 'كيساً',
      few: 'أكياس',
      two: 'كيسان',
      one: 'كيس',
    );
    return '$_temp0';
  }

  @override
  String oneLess(String what) {
    return 'إنقاص $what';
  }

  @override
  String oneMore(String what) {
    return 'زيادة $what';
  }

  @override
  String get bagsWord => 'الأكياس';

  @override
  String get washing => 'الغسيل';

  @override
  String get separateWhites => 'فصل الأبيض';

  @override
  String get lightStarch => 'نشا خفيف';

  @override
  String get estimateTitle => 'تقدير السعر (اختياري)';

  @override
  String get estimateHint => 'أضف عدد القطع تقريباً';

  @override
  String get estimatedAmount => 'المبلغ التقديري';

  @override
  String get addressTitle => 'عنوان الاستلام';

  @override
  String get noAddress => 'لا يوجد عنوان محفوظ بعد.';

  @override
  String get driverNote => 'ملاحظة للسائق';

  @override
  String get useAddress => 'اعتماد هذا العنوان';

  @override
  String get reviewTitle => 'راجع طلبك';

  @override
  String get change => 'تغيير';

  @override
  String get payOnReturn => 'الدفع عند الإرجاع';

  @override
  String get payCash => 'نقداً';

  @override
  String get payBankily => 'عبر بنكيلي';

  @override
  String get payTitle => 'كيف تدفع عند إرجاع ملابسك؟';

  @override
  String get finalAfterCount => 'يُحدَّد المبلغ النهائي بعد عدّ القطع.';

  @override
  String get confirmOrder => 'تأكيد الطلب';

  @override
  String get bookedTitle => 'تم حجز الاستلام';

  @override
  String orderNumber(String code) {
    return 'طلب رقم $code';
  }

  @override
  String get pickupWord => 'الاستلام';

  @override
  String get returnWord => 'الإرجاع';

  @override
  String get bookedHint =>
      'ضع الأكياس قرب الباب. رمز الاستلام في صفحة طلبك: أعطه للسائق عند تسليم الأكياس.';

  @override
  String get followOrder => 'متابعة الطلب';

  @override
  String get backHome => 'العودة إلى الرئيسية';

  @override
  String get error_slot_full =>
      'اكتمل العدد هذا المساء قبل وصول طلبك. خياراتك محفوظة.';

  @override
  String get error_slot_closed => 'أُغلق الطلب لهذا المساء. خياراتك محفوظة.';

  @override
  String get error_zone_closed => 'لا نخدم هذا الحي بعد. اختر عنواناً آخر.';

  @override
  String get error_below_minimum => 'المبلغ أقل من الحد الأدنى للطلب.';

  @override
  String get error_too_many_open_orders =>
      'لديك ثلاثة طلبات جارية. انتظر انتهاء أحدها.';

  @override
  String get error_booking_closed => 'الحجز متوقف الآن. حاول لاحقاً.';

  @override
  String get myAddresses => 'عناويني';

  @override
  String get addAddress => 'إضافة عنوان جديد';

  @override
  String get defaultAddress => 'الافتراضي';

  @override
  String get newAddress => 'عنوان جديد';

  @override
  String get editAddress => 'تعديل العنوان';

  @override
  String get addressSubtitle => 'املأ هذا وأنت أمام الباب';

  @override
  String get saveAddress => 'حفظ العنوان';

  @override
  String get removeAddress => 'حذف العنوان';

  @override
  String get keepAddress => 'الاحتفاظ به';

  @override
  String removeAddressTitle(String label) {
    return 'هل تحذف «$label»؟';
  }

  @override
  String get addressHome => 'المنزل';

  @override
  String get addressWork => 'المكتب';

  @override
  String get addressOther => 'آخر';

  @override
  String get addressLabel => 'اسم العنوان';

  @override
  String get addressLabelRequired => 'أعطِ العنوان اسماً';

  @override
  String get addressLine => 'الشارع والبيت';

  @override
  String get addressLineRequired => 'صف مكان البيت';

  @override
  String get pinTitle => 'الموقع على الخريطة';

  @override
  String get pinHint => 'يصل السائق إلى هذه النقطة.';

  @override
  String get pinRequired => 'حدد موقعك أولاً';

  @override
  String get pinSaved => 'تم تحديد الموقع';

  @override
  String pinPrecise(int meters) {
    return 'بدقة $meters م';
  }

  @override
  String pinRough(int meters) {
    return 'الدقة ضعيفة ($meters م). اخرج إلى الباب وأعد المحاولة.';
  }

  @override
  String get checkOnMap => 'تحقق على الخريطة';

  @override
  String get useMyPosition => 'استعمال موقعي الحالي';

  @override
  String get usePositionAgain => 'تحديد الموقع من جديد';

  @override
  String get locating => 'جارٍ تحديد الموقع…';

  @override
  String get locationOff => 'خدمة الموقع مطفأة في هاتفك.';

  @override
  String get locationDenied => 'نحتاج إلى إذن الموقع لوضع العنوان.';

  @override
  String get locationBlocked => 'إذن الموقع مرفوض. اسمح به من إعدادات الهاتف.';

  @override
  String get locationNotFound => 'لم نجد موقعك. اخرج إلى الباب وأعد المحاولة.';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get makeDefault => 'جعله العنوان الافتراضي';

  @override
  String get error_location_outside_zone =>
      'هذا الموقع خارج الحي المختار، أو في حي لا نخدمه بعد.';

  @override
  String get error_address_in_use =>
      'طلب جارٍ يستعمل هذا العنوان. احذفه بعد انتهائه.';

  @override
  String get welcomeTitle => 'غسيلك،';

  @override
  String get welcomePromise => 'دون عناء.';

  @override
  String get welcomeBody =>
      'نأخذ كيس ملابسك من باب بيتك، ونعيده نظيفاً في اليوم التالي.';

  @override
  String get start => 'ابدأ الآن';

  @override
  String get haveAccount => 'لدي حساب';

  @override
  String get welcomeBack => 'مرحباً بعودتك';

  @override
  String get signInBody => 'سجّل الدخول برقم هاتفك.';

  @override
  String get sendCode => 'أرسل لي الرمز';

  @override
  String get newToThiyabi => 'جديد على ثيابي؟';

  @override
  String get signUpBody => 'ثلاث معلومات ويصبح طلبك الأول جاهزاً.';

  @override
  String get createMyAccount => 'إنشاء الحساب';

  @override
  String get chooseDistrict => 'اختر الحي';

  @override
  String get payWithBankily => 'الدفع عبر بنكيلي';

  @override
  String get payNow => 'ادفع';

  @override
  String payAmount(String amount) {
    return 'ادفع $amount';
  }

  @override
  String get toPay => 'المبلغ المطلوب';

  @override
  String get payHow =>
      'أنشئ رمز دفع في تطبيق بنكيلي، ثم اكتبه هنا مع رقمك في بنكيلي.';

  @override
  String get bankilyPhone => 'رقمك في بنكيلي';

  @override
  String get bankilyCode => 'رمز الدفع';

  @override
  String get bankilyCodeWrong => 'من 4 إلى 8 أرقام';

  @override
  String get bankilyCodeSafe => 'يُستعمل الرمز مرة واحدة ولا نحتفظ به.';

  @override
  String get waitingTitle => 'ننتظر رد بنكيلي';

  @override
  String get waitingBody => 'قد يستغرق ذلك 20 ثانية. لا تغلق الصفحة.';

  @override
  String get unclearTitle => 'ما زلنا نتحقق';

  @override
  String get unclearBody =>
      'لم يؤكد بنكيلي بعد. لا تدفع مرة أخرى: نتابع نحن، ويمكنك إغلاق الصفحة.';

  @override
  String get paidTitle => 'تم الدفع';

  @override
  String get paidBody => 'شكرًا. لا شيء تدفعه للسائق.';

  @override
  String get seeOrder => 'عرض الطلب';

  @override
  String get payment_paid => 'مدفوع';

  @override
  String get payment_pending => 'نتحقق من الدفع. لا تدفع مرة أخرى.';

  @override
  String get payment_refunded => 'تم استرداد المبلغ';

  @override
  String get payment_part_refunded => 'استُرد جزء من المبلغ';

  @override
  String get error_payment_refused =>
      'رفض بنكيلي الدفع. تحقق من الرقم والرمز والرصيد. لم يُسحب أي مبلغ.';

  @override
  String get error_bankily_unavailable =>
      'بنكيلي لا يجيب الآن. لم يُسحب أي مبلغ. يمكنك الدفع عند التسليم.';

  @override
  String get error_already_paid => 'هذا الطلب مدفوع.';

  @override
  String get error_payment_pending => 'هناك دفعة قيد التحقق. لا تدفع مرة أخرى.';

  @override
  String get error_not_final_price => 'السعر ليس نهائيًا بعد. حاول بعد قليل.';

  @override
  String get help => 'تحتاج مساعدة؟';

  @override
  String helpHint(String hours) {
    return 'راسلنا على واتساب، $hours';
  }

  @override
  String helpAbout(String code) {
    return 'مرحباً، بخصوص الطلب $code:';
  }

  @override
  String get midnight => 'منتصف الليل';

  @override
  String arrivalBetween(String start, String end) {
    return 'يصل السائق بين $start و$end';
  }

  @override
  String get fullTitle => 'اكتمل العدد هذا المساء';

  @override
  String get closedTitle => 'نحن مغلقون الآن';

  @override
  String opensAgain(String day, String hour) {
    return 'نفتح من جديد $day عند $hour.';
  }

  @override
  String get closedForNow => 'لا يمكن الطلب في الوقت الحالي.';

  @override
  String orderBefore(String day, String hour) {
    return 'اطلب $day قبل $hour.';
  }
}
