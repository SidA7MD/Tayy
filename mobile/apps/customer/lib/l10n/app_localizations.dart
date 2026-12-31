import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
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
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('fr'),
  ];

  /// No description provided for @otherLanguage.
  ///
  /// In ar, this message translates to:
  /// **'Français'**
  String get otherLanguage;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @maintenanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'طيّ في صيانة'**
  String get maintenanceTitle;

  /// No description provided for @maintenanceBody.
  ///
  /// In ar, this message translates to:
  /// **'نحسّن الخدمة. عد بعد قليل.'**
  String get maintenanceBody;

  /// No description provided for @updateTitle.
  ///
  /// In ar, this message translates to:
  /// **'حدّث التطبيق'**
  String get updateTitle;

  /// No description provided for @updateBody.
  ///
  /// In ar, this message translates to:
  /// **'هذه النسخة قديمة. حدّثها لتتابع طلباتك.'**
  String get updateBody;

  /// No description provided for @updateButton.
  ///
  /// In ar, this message translates to:
  /// **'تحديث'**
  String get updateButton;

  /// No description provided for @offlineTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال'**
  String get offlineTitle;

  /// No description provided for @offlineBody.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من الإنترنت ثم أعد المحاولة.'**
  String get offlineBody;

  /// No description provided for @errorTitle.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ'**
  String get errorTitle;

  /// No description provided for @errorBody.
  ///
  /// In ar, this message translates to:
  /// **'أعد المحاولة بعد قليل.'**
  String get errorBody;

  /// No description provided for @errorReference.
  ///
  /// In ar, this message translates to:
  /// **'المرجع: {traceId}'**
  String errorReference(String traceId);

  /// No description provided for @tagline.
  ///
  /// In ar, this message translates to:
  /// **'غسيلك يُستلم من بابك ويعود غداً'**
  String get tagline;

  /// No description provided for @signIn.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get createAccount;

  /// No description provided for @phone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get phone;

  /// No description provided for @phoneWrong.
  ///
  /// In ar, this message translates to:
  /// **'رقم موريتاني من 8 أرقام يبدأ بـ 2 أو 3 أو 4'**
  String get phoneWrong;

  /// No description provided for @continueButton.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get continueButton;

  /// No description provided for @codeTitle.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الرمز'**
  String get codeTitle;

  /// No description provided for @codeSentWhatsApp.
  ///
  /// In ar, this message translates to:
  /// **'أرسلنا رمزاً عبر واتساب إلى {phone}'**
  String codeSentWhatsApp(String phone);

  /// No description provided for @codeSentSms.
  ///
  /// In ar, this message translates to:
  /// **'أرسلنا رمزاً عبر رسالة نصية إلى {phone}'**
  String codeSentSms(String phone);

  /// No description provided for @resendIn.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الإرسال بعد {seconds} ث'**
  String resendIn(int seconds);

  /// No description provided for @resend.
  ///
  /// In ar, this message translates to:
  /// **'إعادة إرسال الرمز'**
  String get resend;

  /// No description provided for @fullName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get fullName;

  /// No description provided for @nameRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسمك'**
  String get nameRequired;

  /// No description provided for @district.
  ///
  /// In ar, this message translates to:
  /// **'الحي'**
  String get district;

  /// No description provided for @districtRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختر حيك'**
  String get districtRequired;

  /// No description provided for @districtSoon.
  ///
  /// In ar, this message translates to:
  /// **'قريباً'**
  String get districtSoon;

  /// No description provided for @acceptTerms.
  ///
  /// In ar, this message translates to:
  /// **'أوافق على الشروط وسياسة الخصوصية'**
  String get acceptTerms;

  /// No description provided for @readTerms.
  ///
  /// In ar, this message translates to:
  /// **'قراءة الشروط'**
  String get readTerms;

  /// No description provided for @termsRequired.
  ///
  /// In ar, this message translates to:
  /// **'يجب الموافقة على الشروط'**
  String get termsRequired;

  /// No description provided for @newPhoneSignUp.
  ///
  /// In ar, this message translates to:
  /// **'هذا الرقم ليس لديه حساب بعد. أكمل إنشاء حسابك.'**
  String get newPhoneSignUp;

  /// No description provided for @hello.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً {name}'**
  String hello(String name);

  /// No description provided for @signOut.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get signOut;

  /// No description provided for @error_otp_invalid.
  ///
  /// In ar, this message translates to:
  /// **'الرمز غير صحيح'**
  String get error_otp_invalid;

  /// No description provided for @error_otp_expired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت صلاحية الرمز. اطلب رمزاً جديداً.'**
  String get error_otp_expired;

  /// No description provided for @error_otp_attempts_exhausted.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كثيرة. اطلب رمزاً جديداً.'**
  String get error_otp_attempts_exhausted;

  /// No description provided for @error_rate_limited.
  ///
  /// In ar, this message translates to:
  /// **'طلبات كثيرة. حاول بعد قليل.'**
  String get error_rate_limited;

  /// No description provided for @error_phone_blocked.
  ///
  /// In ar, this message translates to:
  /// **'هذا الرقم موقوف. تواصل مع الدعم.'**
  String get error_phone_blocked;

  /// No description provided for @error_signup_token_invalid.
  ///
  /// In ar, this message translates to:
  /// **'انتهت المهلة. ابدأ من جديد.'**
  String get error_signup_token_invalid;

  /// No description provided for @error_terms_outdated.
  ///
  /// In ar, this message translates to:
  /// **'تغيّرت الشروط. أعد فتح التطبيق.'**
  String get error_terms_outdated;

  /// No description provided for @error_validation_failed.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من المعلومات.'**
  String get error_validation_failed;

  /// No description provided for @error_offline.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال. تحقق من الإنترنت.'**
  String get error_offline;
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return L10nAr();
    case 'fr':
      return L10nFr();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
