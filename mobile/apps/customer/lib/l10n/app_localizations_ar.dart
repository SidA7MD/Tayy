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
  String get maintenanceTitle => 'طيّ في صيانة';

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
  String get tagline => 'غسيلك يُستلم من بابك ويعود غداً';

  @override
  String get signIn => 'تسجيل الدخول';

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
  String hello(String name) {
    return 'مرحباً $name';
  }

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
  String get account => 'الحساب';

  @override
  String goodMorning(String name) {
    return 'صباح الخير، $name';
  }

  @override
  String goodEvening(String name) {
    return 'مساء الخير، $name';
  }

  @override
  String get yourOrders => 'طلباتك الجارية';

  @override
  String get nextWindow => 'أقرب موعد للاستلام';

  @override
  String get noWindow => 'لا يوجد موعد متاح الآن';

  @override
  String windowOn(String day, String from, String to) {
    return '$day، من $from إلى $to';
  }

  @override
  String get prices => 'الأسعار للقطعة';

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
  String get pickup => 'الاستلام';

  @override
  String returnBefore(String time, String day) {
    return 'التسليم قبل $time، $day';
  }

  @override
  String get pickupCode => 'رمز الاستلام';

  @override
  String get pickupCodeHint => 'أعطه للسائق بعد إغلاق الأكياس';

  @override
  String get stages => 'المراحل';

  @override
  String get step_picked_up => 'الاستلام';

  @override
  String get step_counted => 'عدّ القطع';

  @override
  String get step_washing => 'الغسيل';

  @override
  String get step_ready => 'جاهز';

  @override
  String get step_delivered => 'التسليم';

  @override
  String get price => 'السعر';

  @override
  String get priceEstimate => 'تقدير';

  @override
  String get priceFinal => 'السعر النهائي';

  @override
  String get priceAfterCount => 'يُحدَّد السعر بعد عدّ القطع';

  @override
  String get deliveryFee => 'رسوم التوصيل';

  @override
  String get total => 'المجموع';

  @override
  String get address => 'العنوان';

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
      'لم يعد بالإمكان إلغاء الطلب هنا. تواصل مع الدعم.';

  @override
  String get error_not_found => 'لم نجد هذا الطلب.';
}
