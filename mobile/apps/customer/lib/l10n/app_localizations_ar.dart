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
}
