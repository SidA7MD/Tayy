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
  /// **'تطبيق ثيابي في صيانة'**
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

  /// No description provided for @goodMorning.
  ///
  /// In ar, this message translates to:
  /// **'صباح الخير، {name}'**
  String goodMorning(String name);

  /// No description provided for @goodEvening.
  ///
  /// In ar, this message translates to:
  /// **'مساء الخير، {name}'**
  String goodEvening(String name);

  /// No description provided for @bagCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{كيس واحد} two{كيسان} few{{count} أكياس} many{{count} كيساً} other{{count} كيس}}'**
  String bagCount(int count);

  /// No description provided for @pieceCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{قطعة واحدة} two{قطعتان} few{{count} قطع} many{{count} قطعة} other{{count} قطعة}}'**
  String pieceCount(int count);

  /// No description provided for @status_booked.
  ///
  /// In ar, this message translates to:
  /// **'تم الحجز'**
  String get status_booked;

  /// No description provided for @status_pickup_en_route.
  ///
  /// In ar, this message translates to:
  /// **'السائق في الطريق'**
  String get status_pickup_en_route;

  /// No description provided for @status_collected.
  ///
  /// In ar, this message translates to:
  /// **'تم الاستلام'**
  String get status_collected;

  /// No description provided for @status_washing.
  ///
  /// In ar, this message translates to:
  /// **'في الغسيل'**
  String get status_washing;

  /// No description provided for @status_ready.
  ///
  /// In ar, this message translates to:
  /// **'جاهز'**
  String get status_ready;

  /// No description provided for @status_out_for_delivery.
  ///
  /// In ar, this message translates to:
  /// **'في الطريق إليك'**
  String get status_out_for_delivery;

  /// No description provided for @status_delivered.
  ///
  /// In ar, this message translates to:
  /// **'تم التسليم'**
  String get status_delivered;

  /// No description provided for @status_cancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغى'**
  String get status_cancelled;

  /// No description provided for @status_on_hold.
  ///
  /// In ar, this message translates to:
  /// **'الدعم يتابع طلبك'**
  String get status_on_hold;

  /// No description provided for @status_unknown.
  ///
  /// In ar, this message translates to:
  /// **'قيد المتابعة'**
  String get status_unknown;

  /// No description provided for @pickupCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز الاستلام'**
  String get pickupCode;

  /// No description provided for @step_washing.
  ///
  /// In ar, this message translates to:
  /// **'الغسيل'**
  String get step_washing;

  /// No description provided for @priceEstimate.
  ///
  /// In ar, this message translates to:
  /// **'تقدير'**
  String get priceEstimate;

  /// No description provided for @priceFinal.
  ///
  /// In ar, this message translates to:
  /// **'السعر النهائي'**
  String get priceFinal;

  /// No description provided for @priceAfterCount.
  ///
  /// In ar, this message translates to:
  /// **'يُحدَّد السعر بعد عدّ القطع'**
  String get priceAfterCount;

  /// No description provided for @deliveryFee.
  ///
  /// In ar, this message translates to:
  /// **'رسوم التوصيل'**
  String get deliveryFee;

  /// No description provided for @cancelOrder.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الطلب'**
  String get cancelOrder;

  /// No description provided for @cancelTitle.
  ///
  /// In ar, this message translates to:
  /// **'لماذا تلغي طلبك {code}؟'**
  String cancelTitle(String code);

  /// No description provided for @cancel_changed_mind.
  ///
  /// In ar, this message translates to:
  /// **'غيّرت رأيي'**
  String get cancel_changed_mind;

  /// No description provided for @cancel_wrong_time.
  ///
  /// In ar, this message translates to:
  /// **'الموعد لا يناسبني'**
  String get cancel_wrong_time;

  /// No description provided for @cancel_wrong_address.
  ///
  /// In ar, this message translates to:
  /// **'العنوان غير صحيح'**
  String get cancel_wrong_address;

  /// No description provided for @cancel_other.
  ///
  /// In ar, this message translates to:
  /// **'سبب آخر'**
  String get cancel_other;

  /// No description provided for @keepOrder.
  ///
  /// In ar, this message translates to:
  /// **'الاحتفاظ بالطلب'**
  String get keepOrder;

  /// No description provided for @error_order_locked.
  ///
  /// In ar, this message translates to:
  /// **'فات الأوان لتغيير الطلب من هنا. تواصل مع الدعم.'**
  String get error_order_locked;

  /// No description provided for @error_not_found.
  ///
  /// In ar, this message translates to:
  /// **'لم نجد هذا الطلب.'**
  String get error_not_found;

  /// No description provided for @tabHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get tabHome;

  /// No description provided for @tabOrders.
  ///
  /// In ar, this message translates to:
  /// **'طلباتي'**
  String get tabOrders;

  /// No description provided for @tabAccount.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get tabAccount;

  /// No description provided for @today.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In ar, this message translates to:
  /// **'غداً'**
  String get tomorrow;

  /// No description provided for @hourMorning.
  ///
  /// In ar, this message translates to:
  /// **'{hour} صباحاً'**
  String hourMorning(String hour);

  /// No description provided for @hourNoon.
  ///
  /// In ar, this message translates to:
  /// **'{hour} ظهراً'**
  String hourNoon(String hour);

  /// No description provided for @hourEvening.
  ///
  /// In ar, this message translates to:
  /// **'{hour} مساءً'**
  String hourEvening(String hour);

  /// No description provided for @hoursFromTo.
  ///
  /// In ar, this message translates to:
  /// **'من {start} إلى {end}'**
  String hoursFromTo(String start, String end);

  /// No description provided for @dayAndHours.
  ///
  /// In ar, this message translates to:
  /// **'{day}، {hours}'**
  String dayAndHours(String day, String hours);

  /// No description provided for @beforeHour.
  ///
  /// In ar, this message translates to:
  /// **'{day} قبل {hour}'**
  String beforeHour(String day, String hour);

  /// No description provided for @comingBack.
  ///
  /// In ar, this message translates to:
  /// **'ستصلك {when}'**
  String comingBack(String when);

  /// No description provided for @atHour.
  ///
  /// In ar, this message translates to:
  /// **'{day}، {hour}'**
  String atHour(String day, String hour);

  /// No description provided for @pickupFrom.
  ///
  /// In ar, this message translates to:
  /// **'الاستلام من'**
  String get pickupFrom;

  /// No description provided for @homeTagline.
  ///
  /// In ar, this message translates to:
  /// **'نأخذ ملابسك اليوم ونعيدها نظيفة غداً.'**
  String get homeTagline;

  /// No description provided for @nextWindow.
  ///
  /// In ar, this message translates to:
  /// **'أقرب موعد للاستلام'**
  String get nextWindow;

  /// No description provided for @prices.
  ///
  /// In ar, this message translates to:
  /// **'الأسعار'**
  String get prices;

  /// No description provided for @perPiece.
  ///
  /// In ar, this message translates to:
  /// **'للقطعة الواحدة'**
  String get perPiece;

  /// No description provided for @ongoing.
  ///
  /// In ar, this message translates to:
  /// **'جارية الآن'**
  String get ongoing;

  /// No description provided for @ordersSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'كل ما أرسلته إلينا'**
  String get ordersSubtitle;

  /// No description provided for @ordersEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم ترسل إلينا شيئاً بعد.'**
  String get ordersEmpty;

  /// No description provided for @showMore.
  ///
  /// In ar, this message translates to:
  /// **'عرض المزيد'**
  String get showMore;

  /// No description provided for @head_booked.
  ///
  /// In ar, this message translates to:
  /// **'تم حجز الاستلام'**
  String get head_booked;

  /// No description provided for @head_pickup_en_route.
  ///
  /// In ar, this message translates to:
  /// **'السائق في الطريق'**
  String get head_pickup_en_route;

  /// No description provided for @head_collected.
  ///
  /// In ar, this message translates to:
  /// **'استلمنا ملابسك'**
  String get head_collected;

  /// No description provided for @head_washing.
  ///
  /// In ar, this message translates to:
  /// **'ملابسك في الغسيل'**
  String get head_washing;

  /// No description provided for @head_ready.
  ///
  /// In ar, this message translates to:
  /// **'ملابسك جاهزة'**
  String get head_ready;

  /// No description provided for @head_out_for_delivery.
  ///
  /// In ar, this message translates to:
  /// **'ملابسك في الطريق'**
  String get head_out_for_delivery;

  /// No description provided for @head_delivered.
  ///
  /// In ar, this message translates to:
  /// **'تم التسليم'**
  String get head_delivered;

  /// No description provided for @head_cancelled.
  ///
  /// In ar, this message translates to:
  /// **'أُلغي الطلب'**
  String get head_cancelled;

  /// No description provided for @pickupCodeHint.
  ///
  /// In ar, this message translates to:
  /// **'لا تعطِ الرمز إلا عند تسليم الأكياس للسائق.'**
  String get pickupCodeHint;

  /// No description provided for @step_picked_up.
  ///
  /// In ar, this message translates to:
  /// **'تم الاستلام'**
  String get step_picked_up;

  /// No description provided for @step_counted.
  ///
  /// In ar, this message translates to:
  /// **'تم عدّ القطع'**
  String get step_counted;

  /// No description provided for @step_ready.
  ///
  /// In ar, this message translates to:
  /// **'جاهز'**
  String get step_ready;

  /// No description provided for @step_delivered.
  ///
  /// In ar, this message translates to:
  /// **'التوصيل'**
  String get step_delivered;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get language;

  /// No description provided for @book.
  ///
  /// In ar, this message translates to:
  /// **'اطلب الاستلام'**
  String get book;

  /// No description provided for @stepOf.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة {step} من {total}'**
  String stepOf(int step, int total);

  /// No description provided for @goBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get goBack;

  /// No description provided for @bagsTitle.
  ///
  /// In ar, this message translates to:
  /// **'كم كيساً لديك؟'**
  String get bagsTitle;

  /// No description provided for @bagsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'ضع ملابسك في أي كيس. نعدّ القطع بعد الاستلام.'**
  String get bagsSubtitle;

  /// No description provided for @bagsCaption.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{كيس} two{كيسان} few{أكياس} many{كيساً} other{كيس}}'**
  String bagsCaption(int count);

  /// No description provided for @oneLess.
  ///
  /// In ar, this message translates to:
  /// **'إنقاص {what}'**
  String oneLess(String what);

  /// No description provided for @oneMore.
  ///
  /// In ar, this message translates to:
  /// **'زيادة {what}'**
  String oneMore(String what);

  /// No description provided for @bagsWord.
  ///
  /// In ar, this message translates to:
  /// **'الأكياس'**
  String get bagsWord;

  /// No description provided for @washing.
  ///
  /// In ar, this message translates to:
  /// **'الغسيل'**
  String get washing;

  /// No description provided for @separateWhites.
  ///
  /// In ar, this message translates to:
  /// **'فصل الأبيض'**
  String get separateWhites;

  /// No description provided for @lightStarch.
  ///
  /// In ar, this message translates to:
  /// **'نشا خفيف'**
  String get lightStarch;

  /// No description provided for @estimateTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقدير السعر (اختياري)'**
  String get estimateTitle;

  /// No description provided for @estimateHint.
  ///
  /// In ar, this message translates to:
  /// **'أضف عدد القطع تقريباً'**
  String get estimateHint;

  /// No description provided for @estimatedAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ التقديري'**
  String get estimatedAmount;

  /// No description provided for @addressTitle.
  ///
  /// In ar, this message translates to:
  /// **'عنوان الاستلام'**
  String get addressTitle;

  /// No description provided for @noAddress.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد عنوان محفوظ بعد.'**
  String get noAddress;

  /// No description provided for @driverNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة للسائق'**
  String get driverNote;

  /// No description provided for @useAddress.
  ///
  /// In ar, this message translates to:
  /// **'اعتماد هذا العنوان'**
  String get useAddress;

  /// No description provided for @reviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'راجع طلبك'**
  String get reviewTitle;

  /// No description provided for @change.
  ///
  /// In ar, this message translates to:
  /// **'تغيير'**
  String get change;

  /// No description provided for @payOnReturn.
  ///
  /// In ar, this message translates to:
  /// **'الدفع عند الإرجاع'**
  String get payOnReturn;

  /// No description provided for @payCash.
  ///
  /// In ar, this message translates to:
  /// **'نقداً'**
  String get payCash;

  /// No description provided for @payBankily.
  ///
  /// In ar, this message translates to:
  /// **'عبر بنكيلي'**
  String get payBankily;

  /// No description provided for @payTitle.
  ///
  /// In ar, this message translates to:
  /// **'كيف تدفع عند إرجاع ملابسك؟'**
  String get payTitle;

  /// No description provided for @finalAfterCount.
  ///
  /// In ar, this message translates to:
  /// **'يُحدَّد المبلغ النهائي بعد عدّ القطع.'**
  String get finalAfterCount;

  /// No description provided for @confirmOrder.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الطلب'**
  String get confirmOrder;

  /// No description provided for @bookedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم حجز الاستلام'**
  String get bookedTitle;

  /// No description provided for @orderNumber.
  ///
  /// In ar, this message translates to:
  /// **'طلب رقم {code}'**
  String orderNumber(String code);

  /// No description provided for @pickupWord.
  ///
  /// In ar, this message translates to:
  /// **'الاستلام'**
  String get pickupWord;

  /// No description provided for @returnWord.
  ///
  /// In ar, this message translates to:
  /// **'الإرجاع'**
  String get returnWord;

  /// No description provided for @bookedHint.
  ///
  /// In ar, this message translates to:
  /// **'ضع الأكياس قرب الباب. رمز الاستلام في صفحة طلبك: أعطه للسائق عند تسليم الأكياس.'**
  String get bookedHint;

  /// No description provided for @followOrder.
  ///
  /// In ar, this message translates to:
  /// **'متابعة الطلب'**
  String get followOrder;

  /// No description provided for @backHome.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى الرئيسية'**
  String get backHome;

  /// No description provided for @error_slot_full.
  ///
  /// In ar, this message translates to:
  /// **'اكتمل العدد هذا المساء قبل وصول طلبك. خياراتك محفوظة.'**
  String get error_slot_full;

  /// No description provided for @error_slot_closed.
  ///
  /// In ar, this message translates to:
  /// **'أُغلق الطلب لهذا المساء. خياراتك محفوظة.'**
  String get error_slot_closed;

  /// No description provided for @error_zone_closed.
  ///
  /// In ar, this message translates to:
  /// **'لا نخدم هذا الحي بعد. اختر عنواناً آخر.'**
  String get error_zone_closed;

  /// No description provided for @error_below_minimum.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ أقل من الحد الأدنى للطلب.'**
  String get error_below_minimum;

  /// No description provided for @error_too_many_open_orders.
  ///
  /// In ar, this message translates to:
  /// **'لديك ثلاثة طلبات جارية. انتظر انتهاء أحدها.'**
  String get error_too_many_open_orders;

  /// No description provided for @error_booking_closed.
  ///
  /// In ar, this message translates to:
  /// **'الحجز متوقف الآن. حاول لاحقاً.'**
  String get error_booking_closed;

  /// No description provided for @myAddresses.
  ///
  /// In ar, this message translates to:
  /// **'عناويني'**
  String get myAddresses;

  /// No description provided for @addAddress.
  ///
  /// In ar, this message translates to:
  /// **'إضافة عنوان جديد'**
  String get addAddress;

  /// No description provided for @defaultAddress.
  ///
  /// In ar, this message translates to:
  /// **'الافتراضي'**
  String get defaultAddress;

  /// No description provided for @newAddress.
  ///
  /// In ar, this message translates to:
  /// **'عنوان جديد'**
  String get newAddress;

  /// No description provided for @editAddress.
  ///
  /// In ar, this message translates to:
  /// **'تعديل العنوان'**
  String get editAddress;

  /// No description provided for @addressSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'املأ هذا وأنت أمام الباب'**
  String get addressSubtitle;

  /// No description provided for @saveAddress.
  ///
  /// In ar, this message translates to:
  /// **'حفظ العنوان'**
  String get saveAddress;

  /// No description provided for @removeAddress.
  ///
  /// In ar, this message translates to:
  /// **'حذف العنوان'**
  String get removeAddress;

  /// No description provided for @keepAddress.
  ///
  /// In ar, this message translates to:
  /// **'الاحتفاظ به'**
  String get keepAddress;

  /// No description provided for @removeAddressTitle.
  ///
  /// In ar, this message translates to:
  /// **'هل تحذف «{label}»؟'**
  String removeAddressTitle(String label);

  /// No description provided for @addressHome.
  ///
  /// In ar, this message translates to:
  /// **'المنزل'**
  String get addressHome;

  /// No description provided for @addressWork.
  ///
  /// In ar, this message translates to:
  /// **'المكتب'**
  String get addressWork;

  /// No description provided for @addressOther.
  ///
  /// In ar, this message translates to:
  /// **'آخر'**
  String get addressOther;

  /// No description provided for @addressLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم العنوان'**
  String get addressLabel;

  /// No description provided for @addressLabelRequired.
  ///
  /// In ar, this message translates to:
  /// **'أعطِ العنوان اسماً'**
  String get addressLabelRequired;

  /// No description provided for @addressLine.
  ///
  /// In ar, this message translates to:
  /// **'الشارع والبيت'**
  String get addressLine;

  /// No description provided for @addressLineRequired.
  ///
  /// In ar, this message translates to:
  /// **'صف مكان البيت'**
  String get addressLineRequired;

  /// No description provided for @pinTitle.
  ///
  /// In ar, this message translates to:
  /// **'الموقع على الخريطة'**
  String get pinTitle;

  /// No description provided for @pinHint.
  ///
  /// In ar, this message translates to:
  /// **'يصل السائق إلى هذه النقطة.'**
  String get pinHint;

  /// No description provided for @pinRequired.
  ///
  /// In ar, this message translates to:
  /// **'حدد موقعك أولاً'**
  String get pinRequired;

  /// No description provided for @pinSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديد الموقع'**
  String get pinSaved;

  /// No description provided for @pinPrecise.
  ///
  /// In ar, this message translates to:
  /// **'بدقة {meters} م'**
  String pinPrecise(int meters);

  /// No description provided for @pinRough.
  ///
  /// In ar, this message translates to:
  /// **'الدقة ضعيفة ({meters} م). اخرج إلى الباب وأعد المحاولة.'**
  String pinRough(int meters);

  /// No description provided for @checkOnMap.
  ///
  /// In ar, this message translates to:
  /// **'تحقق على الخريطة'**
  String get checkOnMap;

  /// No description provided for @useMyPosition.
  ///
  /// In ar, this message translates to:
  /// **'استعمال موقعي الحالي'**
  String get useMyPosition;

  /// No description provided for @usePositionAgain.
  ///
  /// In ar, this message translates to:
  /// **'تحديد الموقع من جديد'**
  String get usePositionAgain;

  /// No description provided for @locating.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تحديد الموقع…'**
  String get locating;

  /// No description provided for @locationOff.
  ///
  /// In ar, this message translates to:
  /// **'خدمة الموقع مطفأة في هاتفك.'**
  String get locationOff;

  /// No description provided for @locationDenied.
  ///
  /// In ar, this message translates to:
  /// **'نحتاج إلى إذن الموقع لوضع العنوان.'**
  String get locationDenied;

  /// No description provided for @locationBlocked.
  ///
  /// In ar, this message translates to:
  /// **'إذن الموقع مرفوض. اسمح به من إعدادات الهاتف.'**
  String get locationBlocked;

  /// No description provided for @locationNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لم نجد موقعك. اخرج إلى الباب وأعد المحاولة.'**
  String get locationNotFound;

  /// No description provided for @openSettings.
  ///
  /// In ar, this message translates to:
  /// **'فتح الإعدادات'**
  String get openSettings;

  /// No description provided for @makeDefault.
  ///
  /// In ar, this message translates to:
  /// **'جعله العنوان الافتراضي'**
  String get makeDefault;

  /// No description provided for @error_location_outside_zone.
  ///
  /// In ar, this message translates to:
  /// **'هذا الموقع خارج الحي المختار، أو في حي لا نخدمه بعد.'**
  String get error_location_outside_zone;

  /// No description provided for @error_address_in_use.
  ///
  /// In ar, this message translates to:
  /// **'طلب جارٍ يستعمل هذا العنوان. احذفه بعد انتهائه.'**
  String get error_address_in_use;

  /// No description provided for @welcomeTitle.
  ///
  /// In ar, this message translates to:
  /// **'غسيلك،'**
  String get welcomeTitle;

  /// No description provided for @welcomePromise.
  ///
  /// In ar, this message translates to:
  /// **'دون عناء.'**
  String get welcomePromise;

  /// No description provided for @welcomeBody.
  ///
  /// In ar, this message translates to:
  /// **'نأخذ كيس ملابسك من باب بيتك، ونعيده نظيفاً في اليوم التالي.'**
  String get welcomeBody;

  /// No description provided for @start.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الآن'**
  String get start;

  /// No description provided for @haveAccount.
  ///
  /// In ar, this message translates to:
  /// **'لدي حساب'**
  String get haveAccount;

  /// No description provided for @welcomeBack.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً بعودتك'**
  String get welcomeBack;

  /// No description provided for @signInBody.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول برقم هاتفك.'**
  String get signInBody;

  /// No description provided for @sendCode.
  ///
  /// In ar, this message translates to:
  /// **'أرسل لي الرمز'**
  String get sendCode;

  /// No description provided for @newToThiyabi.
  ///
  /// In ar, this message translates to:
  /// **'جديد على ثيابي؟'**
  String get newToThiyabi;

  /// No description provided for @signUpBody.
  ///
  /// In ar, this message translates to:
  /// **'ثلاث معلومات ويصبح طلبك الأول جاهزاً.'**
  String get signUpBody;

  /// No description provided for @createMyAccount.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء الحساب'**
  String get createMyAccount;

  /// No description provided for @chooseDistrict.
  ///
  /// In ar, this message translates to:
  /// **'اختر الحي'**
  String get chooseDistrict;

  /// No description provided for @payWithBankily.
  ///
  /// In ar, this message translates to:
  /// **'الدفع عبر بنكيلي'**
  String get payWithBankily;

  /// No description provided for @payNow.
  ///
  /// In ar, this message translates to:
  /// **'ادفع'**
  String get payNow;

  /// No description provided for @payAmount.
  ///
  /// In ar, this message translates to:
  /// **'ادفع {amount}'**
  String payAmount(String amount);

  /// No description provided for @toPay.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المطلوب'**
  String get toPay;

  /// No description provided for @payHow.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ رمز دفع في تطبيق بنكيلي، ثم اكتبه هنا مع رقمك في بنكيلي.'**
  String get payHow;

  /// No description provided for @bankilyPhone.
  ///
  /// In ar, this message translates to:
  /// **'رقمك في بنكيلي'**
  String get bankilyPhone;

  /// No description provided for @bankilyCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز الدفع'**
  String get bankilyCode;

  /// No description provided for @bankilyCodeWrong.
  ///
  /// In ar, this message translates to:
  /// **'من 4 إلى 8 أرقام'**
  String get bankilyCodeWrong;

  /// No description provided for @bankilyCodeSafe.
  ///
  /// In ar, this message translates to:
  /// **'يُستعمل الرمز مرة واحدة ولا نحتفظ به.'**
  String get bankilyCodeSafe;

  /// No description provided for @waitingTitle.
  ///
  /// In ar, this message translates to:
  /// **'ننتظر رد بنكيلي'**
  String get waitingTitle;

  /// No description provided for @waitingBody.
  ///
  /// In ar, this message translates to:
  /// **'قد يستغرق ذلك 20 ثانية. لا تغلق الصفحة.'**
  String get waitingBody;

  /// No description provided for @unclearTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما زلنا نتحقق'**
  String get unclearTitle;

  /// No description provided for @unclearBody.
  ///
  /// In ar, this message translates to:
  /// **'لم يؤكد بنكيلي بعد. لا تدفع مرة أخرى: نتابع نحن، ويمكنك إغلاق الصفحة.'**
  String get unclearBody;

  /// No description provided for @paidTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم الدفع'**
  String get paidTitle;

  /// No description provided for @paidBody.
  ///
  /// In ar, this message translates to:
  /// **'شكرًا. لا شيء تدفعه للسائق.'**
  String get paidBody;

  /// No description provided for @seeOrder.
  ///
  /// In ar, this message translates to:
  /// **'عرض الطلب'**
  String get seeOrder;

  /// No description provided for @payment_paid.
  ///
  /// In ar, this message translates to:
  /// **'مدفوع'**
  String get payment_paid;

  /// No description provided for @payment_pending.
  ///
  /// In ar, this message translates to:
  /// **'نتحقق من الدفع. لا تدفع مرة أخرى.'**
  String get payment_pending;

  /// No description provided for @payment_refunded.
  ///
  /// In ar, this message translates to:
  /// **'تم استرداد المبلغ'**
  String get payment_refunded;

  /// No description provided for @payment_part_refunded.
  ///
  /// In ar, this message translates to:
  /// **'استُرد جزء من المبلغ'**
  String get payment_part_refunded;

  /// No description provided for @error_payment_refused.
  ///
  /// In ar, this message translates to:
  /// **'رفض بنكيلي الدفع. تحقق من الرقم والرمز والرصيد. لم يُسحب أي مبلغ.'**
  String get error_payment_refused;

  /// No description provided for @error_bankily_unavailable.
  ///
  /// In ar, this message translates to:
  /// **'بنكيلي لا يجيب الآن. لم يُسحب أي مبلغ. يمكنك الدفع عند التسليم.'**
  String get error_bankily_unavailable;

  /// No description provided for @error_already_paid.
  ///
  /// In ar, this message translates to:
  /// **'هذا الطلب مدفوع.'**
  String get error_already_paid;

  /// No description provided for @error_payment_pending.
  ///
  /// In ar, this message translates to:
  /// **'هناك دفعة قيد التحقق. لا تدفع مرة أخرى.'**
  String get error_payment_pending;

  /// No description provided for @error_not_final_price.
  ///
  /// In ar, this message translates to:
  /// **'السعر ليس نهائيًا بعد. حاول بعد قليل.'**
  String get error_not_final_price;

  /// No description provided for @help.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج مساعدة؟'**
  String get help;

  /// No description provided for @helpHint.
  ///
  /// In ar, this message translates to:
  /// **'راسلنا على واتساب، {hours}'**
  String helpHint(String hours);

  /// No description provided for @helpAbout.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً، بخصوص الطلب {code}:'**
  String helpAbout(String code);

  /// No description provided for @midnight.
  ///
  /// In ar, this message translates to:
  /// **'منتصف الليل'**
  String get midnight;

  /// No description provided for @arrivalBetween.
  ///
  /// In ar, this message translates to:
  /// **'يصل السائق بين {start} و{end}'**
  String arrivalBetween(String start, String end);

  /// No description provided for @fullTitle.
  ///
  /// In ar, this message translates to:
  /// **'اكتمل العدد هذا المساء'**
  String get fullTitle;

  /// No description provided for @closedTitle.
  ///
  /// In ar, this message translates to:
  /// **'نحن مغلقون الآن'**
  String get closedTitle;

  /// No description provided for @opensAgain.
  ///
  /// In ar, this message translates to:
  /// **'نفتح من جديد {day} عند {hour}.'**
  String opensAgain(String day, String hour);

  /// No description provided for @closedForNow.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن الطلب في الوقت الحالي.'**
  String get closedForNow;

  /// No description provided for @orderBefore.
  ///
  /// In ar, this message translates to:
  /// **'اطلب {day} قبل {hour}.'**
  String orderBefore(String day, String hour);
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
