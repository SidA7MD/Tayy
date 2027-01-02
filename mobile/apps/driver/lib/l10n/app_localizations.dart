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

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'ثيابي للسائقين'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In ar, this message translates to:
  /// **'جولتك، عنواناً بعد عنوان.'**
  String get tagline;

  /// No description provided for @accountsFromThiyabi.
  ///
  /// In ar, this message translates to:
  /// **'تنشئ إدارة ثيابي حسابات السائقين.'**
  String get accountsFromThiyabi;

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

  /// No description provided for @pin.
  ///
  /// In ar, this message translates to:
  /// **'الرمز السري'**
  String get pin;

  /// No description provided for @pinWrong.
  ///
  /// In ar, this message translates to:
  /// **'ستة أرقام'**
  String get pinWrong;

  /// No description provided for @signIn.
  ///
  /// In ar, this message translates to:
  /// **'دخول'**
  String get signIn;

  /// No description provided for @newPinTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر رمزك السري'**
  String get newPinTitle;

  /// No description provided for @newPinBody.
  ///
  /// In ar, this message translates to:
  /// **'ستة أرقام تعرفها وحدك، بدل الرمز الذي استلمته.'**
  String get newPinBody;

  /// No description provided for @currentPin.
  ///
  /// In ar, this message translates to:
  /// **'الرمز الحالي'**
  String get currentPin;

  /// No description provided for @newPin.
  ///
  /// In ar, this message translates to:
  /// **'الرمز الجديد'**
  String get newPin;

  /// No description provided for @repeatPin.
  ///
  /// In ar, this message translates to:
  /// **'أعد كتابة الرمز الجديد'**
  String get repeatPin;

  /// No description provided for @pinDifferent.
  ///
  /// In ar, this message translates to:
  /// **'الرمزان مختلفان'**
  String get pinDifferent;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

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
  /// **'هذه النسخة قديمة. حدّثها لتكمل جولتك.'**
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

  /// No description provided for @round.
  ///
  /// In ar, this message translates to:
  /// **'الجولة'**
  String get round;

  /// No description provided for @remaining.
  ///
  /// In ar, this message translates to:
  /// **'متبقية'**
  String get remaining;

  /// No description provided for @done.
  ///
  /// In ar, this message translates to:
  /// **'منجزة'**
  String get done;

  /// No description provided for @cashHeld.
  ///
  /// In ar, this message translates to:
  /// **'النقد معك'**
  String get cashHeld;

  /// No description provided for @onDuty.
  ///
  /// In ar, this message translates to:
  /// **'في الخدمة'**
  String get onDuty;

  /// No description provided for @offDuty.
  ///
  /// In ar, this message translates to:
  /// **'خارج الخدمة'**
  String get offDuty;

  /// No description provided for @offlineRound.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال. جولتك محفوظة في الهاتف.'**
  String get offlineRound;

  /// No description provided for @stuckTitle.
  ///
  /// In ar, this message translates to:
  /// **'طلب يحتاج إلى الإدارة'**
  String get stuckTitle;

  /// No description provided for @callDispatch.
  ///
  /// In ar, this message translates to:
  /// **'اتصل بالإدارة'**
  String get callDispatch;

  /// No description provided for @settled.
  ///
  /// In ar, this message translates to:
  /// **'تم الحل، أزل الرسالة'**
  String get settled;

  /// No description provided for @kind_pickup.
  ///
  /// In ar, this message translates to:
  /// **'استلام'**
  String get kind_pickup;

  /// No description provided for @kind_dropoff.
  ///
  /// In ar, this message translates to:
  /// **'إيداع'**
  String get kind_dropoff;

  /// No description provided for @kind_collect.
  ///
  /// In ar, this message translates to:
  /// **'أخذ'**
  String get kind_collect;

  /// No description provided for @kind_delivery.
  ///
  /// In ar, this message translates to:
  /// **'توصيل'**
  String get kind_delivery;

  /// No description provided for @kind_other.
  ///
  /// In ar, this message translates to:
  /// **'مهمة'**
  String get kind_other;

  /// No description provided for @stop_failed.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم'**
  String get stop_failed;

  /// No description provided for @stopClosedTitle.
  ///
  /// In ar, this message translates to:
  /// **'انتهت هذه الخطوة'**
  String get stopClosedTitle;

  /// No description provided for @stopClosedBody.
  ///
  /// In ar, this message translates to:
  /// **'أُنجزت أو غيّرتها الإدارة.'**
  String get stopClosedBody;

  /// No description provided for @backToRound.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى الجولة'**
  String get backToRound;

  /// No description provided for @setOff.
  ///
  /// In ar, this message translates to:
  /// **'انطلق'**
  String get setOff;

  /// No description provided for @arrived.
  ///
  /// In ar, this message translates to:
  /// **'وصلت'**
  String get arrived;

  /// No description provided for @openInMaps.
  ///
  /// In ar, this message translates to:
  /// **'افتح في خرائط Google'**
  String get openInMaps;

  /// No description provided for @callCustomer.
  ///
  /// In ar, this message translates to:
  /// **'اتصال بالزبون'**
  String get callCustomer;

  /// No description provided for @callLaundry.
  ///
  /// In ar, this message translates to:
  /// **'اتصال بالمغسلة'**
  String get callLaundry;

  /// No description provided for @pickupFirst.
  ///
  /// In ar, this message translates to:
  /// **'استلم أكياس هذا الطلب من الزبون أولاً.'**
  String get pickupFirst;

  /// No description provided for @collectFirst.
  ///
  /// In ar, this message translates to:
  /// **'خذ أكياس هذا الطلب من المغسلة أولاً.'**
  String get collectFirst;

  /// No description provided for @sealTitle.
  ///
  /// In ar, this message translates to:
  /// **'رقّم واختم الأكياس'**
  String get sealTitle;

  /// No description provided for @sealBody.
  ///
  /// In ar, this message translates to:
  /// **'ضع ختماً على كل كيس ثم علّمه هنا'**
  String get sealBody;

  /// No description provided for @addBag.
  ///
  /// In ar, this message translates to:
  /// **'+ كيس آخر'**
  String get addBag;

  /// No description provided for @removeBag.
  ///
  /// In ar, this message translates to:
  /// **'إزالة الكيس'**
  String get removeBag;

  /// No description provided for @customerCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز الزبون'**
  String get customerCode;

  /// No description provided for @customerCodeWhy.
  ///
  /// In ar, this message translates to:
  /// **'يؤكد أن الأكياس أُخذت من صاحبها.'**
  String get customerCodeWhy;

  /// No description provided for @noCode.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد رمز؟'**
  String get noCode;

  /// No description provided for @noCodeWhy.
  ///
  /// In ar, this message translates to:
  /// **'لماذا لا يوجد رمز؟'**
  String get noCodeWhy;

  /// No description provided for @haveCode.
  ///
  /// In ar, this message translates to:
  /// **'لدي الرمز'**
  String get haveCode;

  /// No description provided for @noCode_no_phone.
  ///
  /// In ar, this message translates to:
  /// **'الهاتف ليس مع الزبون'**
  String get noCode_no_phone;

  /// No description provided for @noCode_refused.
  ///
  /// In ar, this message translates to:
  /// **'رفض إعطاء الرمز'**
  String get noCode_refused;

  /// No description provided for @noCode_other.
  ///
  /// In ar, this message translates to:
  /// **'سبب آخر'**
  String get noCode_other;

  /// No description provided for @confirmPickup.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الاستلام'**
  String get confirmPickup;

  /// No description provided for @customerProblem.
  ///
  /// In ar, this message translates to:
  /// **'مشكلة مع الزبون'**
  String get customerProblem;

  /// No description provided for @laundryProblem.
  ///
  /// In ar, this message translates to:
  /// **'مشكلة في المغسلة'**
  String get laundryProblem;

  /// No description provided for @laundryConfirms.
  ///
  /// In ar, this message translates to:
  /// **'تؤكد المغسلة الاستلام من تطبيقها.'**
  String get laundryConfirms;

  /// No description provided for @confirmDropoff.
  ///
  /// In ar, this message translates to:
  /// **'سلّمت الأكياس'**
  String get confirmDropoff;

  /// No description provided for @collectTitle.
  ///
  /// In ar, this message translates to:
  /// **'خذ الأكياس الجاهزة'**
  String get collectTitle;

  /// No description provided for @laundryCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز المغسلة'**
  String get laundryCode;

  /// No description provided for @wrongBag.
  ///
  /// In ar, this message translates to:
  /// **'الكيس غير مطابق'**
  String get wrongBag;

  /// No description provided for @confirmCollect.
  ///
  /// In ar, this message translates to:
  /// **'أخذت الأكياس'**
  String get confirmCollect;

  /// No description provided for @amountDue.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المطلوب'**
  String get amountDue;

  /// No description provided for @paid.
  ///
  /// In ar, this message translates to:
  /// **'مدفوع'**
  String get paid;

  /// No description provided for @cash.
  ///
  /// In ar, this message translates to:
  /// **'نقداً'**
  String get cash;

  /// No description provided for @bankily.
  ///
  /// In ar, this message translates to:
  /// **'بنكيلي'**
  String get bankily;

  /// No description provided for @bankilyReference.
  ///
  /// In ar, this message translates to:
  /// **'مرجع التحويل'**
  String get bankilyReference;

  /// No description provided for @bagsGiven.
  ///
  /// In ar, this message translates to:
  /// **'سلّمت الأكياس للزبون'**
  String get bagsGiven;

  /// No description provided for @confirmDelivery.
  ///
  /// In ar, this message translates to:
  /// **'تم التوصيل'**
  String get confirmDelivery;

  /// No description provided for @troubleTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما المشكلة؟'**
  String get troubleTitle;

  /// No description provided for @reason_no_answer.
  ///
  /// In ar, this message translates to:
  /// **'الزبون لا يجيب'**
  String get reason_no_answer;

  /// No description provided for @reason_absent.
  ///
  /// In ar, this message translates to:
  /// **'الزبون غير موجود'**
  String get reason_absent;

  /// No description provided for @reason_refused.
  ///
  /// In ar, this message translates to:
  /// **'الزبون يرفض'**
  String get reason_refused;

  /// No description provided for @reason_wrong_address.
  ///
  /// In ar, this message translates to:
  /// **'العنوان خاطئ'**
  String get reason_wrong_address;

  /// No description provided for @reason_bag_mismatch.
  ///
  /// In ar, this message translates to:
  /// **'كيس ناقص أو ليس لنا أو ختمه مكسور'**
  String get reason_bag_mismatch;

  /// No description provided for @reason_laundry_closed.
  ///
  /// In ar, this message translates to:
  /// **'المغسلة مغلقة'**
  String get reason_laundry_closed;

  /// No description provided for @reason_other.
  ///
  /// In ar, this message translates to:
  /// **'سبب آخر'**
  String get reason_other;

  /// No description provided for @whichOrder.
  ///
  /// In ar, this message translates to:
  /// **'أي طلب؟'**
  String get whichOrder;

  /// No description provided for @note.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة (اختياري)'**
  String get note;

  /// No description provided for @photo.
  ///
  /// In ar, this message translates to:
  /// **'التقط صورة (اختياري)'**
  String get photo;

  /// No description provided for @photoAsked.
  ///
  /// In ar, this message translates to:
  /// **'التقط صورة للكيس'**
  String get photoAsked;

  /// No description provided for @photoTaken.
  ///
  /// In ar, this message translates to:
  /// **'✓ الصورة جاهزة، التقط أخرى'**
  String get photoTaken;

  /// No description provided for @closeStop.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق المهمة'**
  String get closeStop;

  /// No description provided for @next_dispatch.
  ///
  /// In ar, this message translates to:
  /// **'تُغلق المهمة، وتقرر الإدارة ما بعدها. تابع جولتك.'**
  String get next_dispatch;

  /// No description provided for @next_delivery.
  ///
  /// In ar, this message translates to:
  /// **'أعد الأكياس إلى المكتب. ستحدد الإدارة موعداً جديداً.'**
  String get next_delivery;

  /// No description provided for @next_laundry_closed.
  ///
  /// In ar, this message translates to:
  /// **'احتفظ بالأكياس معك. ستختار الإدارة مغسلة أخرى.'**
  String get next_laundry_closed;

  /// No description provided for @next_bag_mismatch.
  ///
  /// In ar, this message translates to:
  /// **'يتوقف الطلب حتى تراجعه الإدارة. لا تأخذ الكيس المشكوك فيه.'**
  String get next_bag_mismatch;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get language;

  /// No description provided for @signOut.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get signOut;

  /// No description provided for @error_credentials_invalid.
  ///
  /// In ar, this message translates to:
  /// **'الرقم أو الرمز السري غير صحيح.'**
  String get error_credentials_invalid;

  /// No description provided for @error_current_pin_wrong.
  ///
  /// In ar, this message translates to:
  /// **'الرمز الحالي غير صحيح.'**
  String get error_current_pin_wrong;

  /// No description provided for @error_account_locked.
  ///
  /// In ar, this message translates to:
  /// **'الحساب مقفل. أعد المحاولة بعد 15 دقيقة أو اتصل بالإدارة.'**
  String get error_account_locked;

  /// No description provided for @error_pin_too_simple.
  ///
  /// In ar, this message translates to:
  /// **'هذا الرمز سهل التخمين. اختر غيره.'**
  String get error_pin_too_simple;

  /// No description provided for @error_rate_limited.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كثيرة. انتظر دقيقة.'**
  String get error_rate_limited;

  /// No description provided for @error_validation_failed.
  ///
  /// In ar, this message translates to:
  /// **'راجع ما كتبته.'**
  String get error_validation_failed;

  /// No description provided for @error_off_duty.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الخدمة أولاً: يجب أن يكون الضوء أخضر.'**
  String get error_off_duty;

  /// No description provided for @error_code_wrong.
  ///
  /// In ar, this message translates to:
  /// **'الرمز غير صحيح. اطلبه مرة أخرى.'**
  String get error_code_wrong;

  /// No description provided for @error_bags_mismatch.
  ///
  /// In ar, this message translates to:
  /// **'هذه ليست أكياس هذا الطلب.'**
  String get error_bags_mismatch;

  /// No description provided for @error_amount_mismatch.
  ///
  /// In ar, this message translates to:
  /// **'تغيّر المبلغ المطلوب. راجعه ثم أكّد.'**
  String get error_amount_mismatch;

  /// No description provided for @error_reference_used.
  ///
  /// In ar, this message translates to:
  /// **'استُعمل هذا المرجع لطلب آخر.'**
  String get error_reference_used;

  /// No description provided for @error_changed.
  ///
  /// In ar, this message translates to:
  /// **'تغيّر هذا الطلب. لا تكمل قبل الاتصال بالإدارة.'**
  String get error_changed;

  /// No description provided for @error_offline.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت.'**
  String get error_offline;

  /// No description provided for @beforeHour.
  ///
  /// In ar, this message translates to:
  /// **'قبل {hour}'**
  String beforeHour(String hour);

  /// No description provided for @hoursBetween.
  ///
  /// In ar, this message translates to:
  /// **'{from} – {to}'**
  String hoursBetween(String from, String to);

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

  /// No description provided for @dueAt.
  ///
  /// In ar, this message translates to:
  /// **'الموعد المطلوب: {day} قبل {hour}'**
  String dueAt(String day, String hour);

  /// No description provided for @stuckOrder.
  ///
  /// In ar, this message translates to:
  /// **'الطلب {code} متوقف'**
  String stuckOrder(String code);

  /// No description provided for @version.
  ///
  /// In ar, this message translates to:
  /// **'النسخة {number}'**
  String version(String number);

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

  /// No description provided for @leaveBags.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{تسليم كيس واحد} two{تسليم كيسين} few{تسليم {count} أكياس} many{تسليم {count} كيساً} other{تسليم {count} كيس}}'**
  String leaveBags(int count);

  /// No description provided for @unsent.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{إجراء واحد لم يُرسل بعد} two{إجراءان لم يُرسلا بعد} few{{count} إجراءات لم تُرسل بعد} many{{count} إجراءً لم يُرسل بعد} other{{count} إجراء لم يُرسل بعد}}'**
  String unsent(int count);

  /// No description provided for @signOutLater.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{انتظر إرسال إجراء واحد قبل الخروج.} two{انتظر إرسال إجراءين قبل الخروج.} few{انتظر إرسال {count} إجراءات قبل الخروج.} many{انتظر إرسال {count} إجراءً قبل الخروج.} other{انتظر إرسال {count} إجراء قبل الخروج.}}'**
  String signOutLater(int count);

  /// No description provided for @noAnswerRule.
  ///
  /// In ar, this message translates to:
  /// **'«الزبون لا يجيب» متاح بعد 10 دقائق من الوصول واتصالين. اتصالاتك: {calls}'**
  String noAnswerRule(int calls);

  /// No description provided for @tabRound.
  ///
  /// In ar, this message translates to:
  /// **'الجولة'**
  String get tabRound;

  /// No description provided for @tabProfile.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get tabProfile;

  /// No description provided for @thenTitle.
  ///
  /// In ar, this message translates to:
  /// **'بعد ذلك'**
  String get thenTitle;

  /// No description provided for @stepLeave.
  ///
  /// In ar, this message translates to:
  /// **'الانطلاق'**
  String get stepLeave;

  /// No description provided for @stepArrive.
  ///
  /// In ar, this message translates to:
  /// **'الوصول'**
  String get stepArrive;

  /// No description provided for @stepBags.
  ///
  /// In ar, this message translates to:
  /// **'الأكياس'**
  String get stepBags;

  /// No description provided for @tapLeave.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «انطلق» حين تبدأ الطريق.'**
  String get tapLeave;

  /// No description provided for @tapArrived.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «وصلت» حين تكون أمام الباب.'**
  String get tapArrived;

  /// No description provided for @askCode.
  ///
  /// In ar, this message translates to:
  /// **'اطلب الرمز من الزبون'**
  String get askCode;

  /// No description provided for @missingPickup.
  ///
  /// In ar, this message translates to:
  /// **'علّم كل الأكياس واكتب الرمز أولاً.'**
  String get missingPickup;

  /// No description provided for @takeMoney.
  ///
  /// In ar, this message translates to:
  /// **'خذ المبلغ من الزبون'**
  String get takeMoney;

  /// No description provided for @nothingToTake.
  ///
  /// In ar, this message translates to:
  /// **'لا تأخذ مالاً، الطلب مدفوع'**
  String get nothingToTake;

  /// No description provided for @giveBags.
  ///
  /// In ar, this message translates to:
  /// **'سلّم الأكياس'**
  String get giveBags;

  /// No description provided for @missingDelivery.
  ///
  /// In ar, this message translates to:
  /// **'علّم «سلّمت الأكياس للزبون» أولاً.'**
  String get missingDelivery;

  /// No description provided for @missingReference.
  ///
  /// In ar, this message translates to:
  /// **'اكتب مرجع التحويل أولاً.'**
  String get missingReference;

  /// No description provided for @tickLeft.
  ///
  /// In ar, this message translates to:
  /// **'علّم كل كيس تتركه في المغسلة'**
  String get tickLeft;

  /// No description provided for @missingDropoff.
  ///
  /// In ar, this message translates to:
  /// **'علّم كل أكياس الطلب أولاً.'**
  String get missingDropoff;

  /// No description provided for @tickTaken.
  ///
  /// In ar, this message translates to:
  /// **'علّم كل كيس تأخذه'**
  String get tickTaken;

  /// No description provided for @askLaundryCode.
  ///
  /// In ar, this message translates to:
  /// **'اطلب الرمز من المغسلة: رمز واحد للكل'**
  String get askLaundryCode;

  /// No description provided for @missingCollect.
  ///
  /// In ar, this message translates to:
  /// **'علّم الأكياس واكتب رمز المغسلة أولاً.'**
  String get missingCollect;

  /// No description provided for @vehicle.
  ///
  /// In ar, this message translates to:
  /// **'المركبة'**
  String get vehicle;

  /// No description provided for @duty.
  ///
  /// In ar, this message translates to:
  /// **'الخدمة'**
  String get duty;

  /// No description provided for @laundryNamed.
  ///
  /// In ar, this message translates to:
  /// **'مغسلة {name}'**
  String laundryNamed(String name);

  /// No description provided for @task_pickup.
  ///
  /// In ar, this message translates to:
  /// **'خذ الأكياس من {name}'**
  String task_pickup(String name);

  /// No description provided for @task_dropoff.
  ///
  /// In ar, this message translates to:
  /// **'اترك الأكياس في {name}'**
  String task_dropoff(String name);

  /// No description provided for @task_collect.
  ///
  /// In ar, this message translates to:
  /// **'خذ الأكياس النظيفة من {name}'**
  String task_collect(String name);

  /// No description provided for @task_delivery.
  ///
  /// In ar, this message translates to:
  /// **'أوصل الأكياس إلى {name}'**
  String task_delivery(String name);

  /// No description provided for @cashOf.
  ///
  /// In ar, this message translates to:
  /// **'{held} من أصل {limit}'**
  String cashOf(String held, String limit);

  /// No description provided for @continueMission.
  ///
  /// In ar, this message translates to:
  /// **'تابع المهمة'**
  String get continueMission;

  /// No description provided for @goOnDuty.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الخدمة'**
  String get goOnDuty;

  /// No description provided for @lightOff.
  ///
  /// In ar, this message translates to:
  /// **'أنت خارج الخدمة'**
  String get lightOff;

  /// No description provided for @lightOffBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «ابدأ الخدمة»: يضيء الضوء الأخضر وتبدأ مهامك.'**
  String get lightOffBody;

  /// No description provided for @goToCustomer.
  ///
  /// In ar, this message translates to:
  /// **'اذهب إلى {name}'**
  String goToCustomer(String name);

  /// No description provided for @goToLaundry.
  ///
  /// In ar, this message translates to:
  /// **'اذهب إلى {name}'**
  String goToLaundry(String name);

  /// No description provided for @tabCash.
  ///
  /// In ar, this message translates to:
  /// **'النقد'**
  String get tabCash;

  /// No description provided for @cashSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'سلّمه للمكتب كل مساء'**
  String get cashSubtitle;

  /// No description provided for @cashToHandOver.
  ///
  /// In ar, this message translates to:
  /// **'النقد معي'**
  String get cashToHandOver;

  /// No description provided for @noCash.
  ///
  /// In ar, this message translates to:
  /// **'لا نقد معك الآن.'**
  String get noCash;

  /// No description provided for @paymentCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{دفعة واحدة} two{دفعتان} few{{count} دفعات} many{{count} دفعة} other{{count} دفعة}}'**
  String paymentCount(int count);

  /// No description provided for @sendFirst.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{إجراء واحد لم يُرسل بعد. انتظر الشبكة ثم سلّم النقد.} two{إجراءان لم يُرسلا بعد. انتظر الشبكة ثم سلّم النقد.} few{{count} إجراءات لم تُرسل بعد. انتظر الشبكة ثم سلّم النقد.} many{{count} إجراءً لم يُرسل بعد. انتظر الشبكة ثم سلّم النقد.} other{{count} إجراء لم يُرسل بعد. انتظر الشبكة ثم سلّم النقد.}}'**
  String sendFirst(int count);

  /// No description provided for @officeCounts.
  ///
  /// In ar, this message translates to:
  /// **'المكتب يعدّ ما سلّمته'**
  String get officeCounts;

  /// No description provided for @nextHandover.
  ///
  /// In ar, this message translates to:
  /// **'النقد الجديد يُسلَّم بعد أن ينتهي المكتب من العد.'**
  String get nextHandover;

  /// No description provided for @cashLines.
  ///
  /// In ar, this message translates to:
  /// **'من أين جاء'**
  String get cashLines;

  /// No description provided for @pastHandovers.
  ///
  /// In ar, this message translates to:
  /// **'ما سلّمته سابقًا'**
  String get pastHandovers;

  /// No description provided for @noHandovers.
  ///
  /// In ar, this message translates to:
  /// **'لم تسلّم أي نقد بعد.'**
  String get noHandovers;

  /// No description provided for @handOver.
  ///
  /// In ar, this message translates to:
  /// **'تسليم النقد'**
  String get handOver;

  /// No description provided for @handOverBody.
  ///
  /// In ar, this message translates to:
  /// **'عُدّ النقد أولًا ثم اكتب المبلغ.'**
  String get handOverBody;

  /// No description provided for @youCounted.
  ///
  /// In ar, this message translates to:
  /// **'كم عددت؟ (أوقية)'**
  String get youCounted;

  /// No description provided for @handOverConfirm.
  ///
  /// In ar, this message translates to:
  /// **'سلّمت النقد للمكتب'**
  String get handOverConfirm;

  /// No description provided for @handedOver.
  ///
  /// In ar, this message translates to:
  /// **'تم إبلاغ المكتب.'**
  String get handedOver;

  /// No description provided for @cashMissing.
  ///
  /// In ar, this message translates to:
  /// **'ينقص {amount}. عُدّ مرة أخرى.'**
  String cashMissing(String amount);

  /// No description provided for @cashExtra.
  ///
  /// In ar, this message translates to:
  /// **'زيادة {amount}.'**
  String cashExtra(String amount);

  /// No description provided for @waitingOffice.
  ///
  /// In ar, this message translates to:
  /// **'قيد العد'**
  String get waitingOffice;

  /// No description provided for @exact.
  ///
  /// In ar, this message translates to:
  /// **'مطابق'**
  String get exact;

  /// No description provided for @short.
  ///
  /// In ar, this message translates to:
  /// **'ناقص'**
  String get short;

  /// No description provided for @over.
  ///
  /// In ar, this message translates to:
  /// **'زائد'**
  String get over;

  /// No description provided for @myDays.
  ///
  /// In ar, this message translates to:
  /// **'أيامي السابقة'**
  String get myDays;

  /// No description provided for @myDaysHint.
  ///
  /// In ar, this message translates to:
  /// **'المهام والنقد، شهرًا بشهر'**
  String get myDaysHint;

  /// No description provided for @noDays.
  ///
  /// In ar, this message translates to:
  /// **'لا مهام منتهية في هذا الشهر.'**
  String get noDays;

  /// No description provided for @cashTaken.
  ///
  /// In ar, this message translates to:
  /// **'النقد الذي استلمته'**
  String get cashTaken;

  /// No description provided for @missionsWord.
  ///
  /// In ar, this message translates to:
  /// **'المهام'**
  String get missionsWord;

  /// No description provided for @daysWord.
  ///
  /// In ar, this message translates to:
  /// **'الأيام'**
  String get daysWord;

  /// No description provided for @missionCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{مهمة واحدة} two{مهمتان} few{{count} مهام} many{{count} مهمة} other{{count} مهمة}}'**
  String missionCount(int count);

  /// No description provided for @monthBefore.
  ///
  /// In ar, this message translates to:
  /// **'الشهر السابق'**
  String get monthBefore;

  /// No description provided for @monthAfter.
  ///
  /// In ar, this message translates to:
  /// **'الشهر التالي'**
  String get monthAfter;

  /// No description provided for @dayAndTime.
  ///
  /// In ar, this message translates to:
  /// **'{day} · {time}'**
  String dayAndTime(String day, String time);

  /// No description provided for @error_handover_open.
  ///
  /// In ar, this message translates to:
  /// **'المكتب لم يعدّ التسليم السابق بعد.'**
  String get error_handover_open;

  /// No description provided for @error_nothing_to_hand_over.
  ///
  /// In ar, this message translates to:
  /// **'لا نقد معك لتسليمه.'**
  String get error_nothing_to_hand_over;

  /// No description provided for @wasMissing.
  ///
  /// In ar, this message translates to:
  /// **'نقص {amount}'**
  String wasMissing(String amount);

  /// No description provided for @wasExtra.
  ///
  /// In ar, this message translates to:
  /// **'زيادة {amount}'**
  String wasExtra(String amount);

  /// No description provided for @comingTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأيام القادمة'**
  String get comingTitle;

  /// No description provided for @comingHint.
  ///
  /// In ar, this message translates to:
  /// **'هذه المهام لك. اضغط على مهمة لتراها أو لتبدأها قبل موعدها.'**
  String get comingHint;

  /// No description provided for @doItToday.
  ///
  /// In ar, this message translates to:
  /// **'ابدأها اليوم'**
  String get doItToday;

  /// No description provided for @earlyHint.
  ///
  /// In ar, this message translates to:
  /// **'الغسيل جاهز. اتصل بالزبون أولاً ليكون في البيت.'**
  String get earlyHint;

  /// No description provided for @newMissions.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{مهمة جديدة} two{مهمتان جديدتان} few{{count} مهام جديدة} many{{count} مهمة جديدة} other{{count} مهمة جديدة}}'**
  String newMissions(int count);

  /// No description provided for @openMission.
  ///
  /// In ar, this message translates to:
  /// **'افتح المهمة'**
  String get openMission;

  /// No description provided for @earlyPickupHint.
  ///
  /// In ar, this message translates to:
  /// **'اختار الزبون هذا الموعد. للذهاب قبله، اتصل به أولاً.'**
  String get earlyPickupHint;

  /// No description provided for @earlyTitle.
  ///
  /// In ar, this message translates to:
  /// **'هل وافق الزبون على اليوم؟'**
  String get earlyTitle;

  /// No description provided for @earlyBody.
  ///
  /// In ar, this message translates to:
  /// **'اتصل به قبل أن تنطلق. ستنتقل المهمة إلى جولة اليوم.'**
  String get earlyBody;

  /// No description provided for @earlyYes.
  ///
  /// In ar, this message translates to:
  /// **'نعم، أنطلق الآن'**
  String get earlyYes;

  /// No description provided for @earlyNo.
  ///
  /// In ar, this message translates to:
  /// **'ليس اليوم'**
  String get earlyNo;

  /// No description provided for @midnight.
  ///
  /// In ar, this message translates to:
  /// **'منتصف الليل'**
  String get midnight;

  /// No description provided for @around.
  ///
  /// In ar, this message translates to:
  /// **'حوالي {hour}'**
  String around(String hour);

  /// No description provided for @part_collect.
  ///
  /// In ar, this message translates to:
  /// **'الاستلام من الزبائن'**
  String get part_collect;

  /// No description provided for @part_deliver.
  ///
  /// In ar, this message translates to:
  /// **'التسليم للزبائن'**
  String get part_deliver;

  /// No description provided for @task_visit.
  ///
  /// In ar, this message translates to:
  /// **'مرّ على {name}'**
  String task_visit(String name);

  /// No description provided for @orderCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, zero{لا طلبات} one{طلب واحد} two{طلبان} few{{count} طلبات} many{{count} طلباً} other{{count} طلب}}'**
  String orderCount(int count);

  /// No description provided for @toLeave.
  ///
  /// In ar, this message translates to:
  /// **'للترك: {load}'**
  String toLeave(String load);

  /// No description provided for @toTake.
  ///
  /// In ar, this message translates to:
  /// **'للأخذ: {load}'**
  String toTake(String load);

  /// No description provided for @notReady.
  ///
  /// In ar, this message translates to:
  /// **'غير جاهز بعد: {codes}'**
  String notReady(String codes);

  /// No description provided for @notReadyBody.
  ///
  /// In ar, this message translates to:
  /// **'اطلبها من المغسلة قبل أن تذهب. تظهر هنا بعد أن تضغط المغسلة «الغسيل جاهز».'**
  String get notReadyBody;

  /// No description provided for @allDone.
  ///
  /// In ar, this message translates to:
  /// **'أنهيت كل مهامك'**
  String get allDone;

  /// No description provided for @nothingYet.
  ///
  /// In ar, this message translates to:
  /// **'لا مهام لك الآن'**
  String get nothingYet;

  /// No description provided for @noWaiting.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر المهام الجديدة هنا وحدها.'**
  String get noWaiting;

  /// No description provided for @newOrders.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{طلب جديد واحد في الانتظار.} two{طلبان جديدان في الانتظار.} few{{count} طلبات جديدة في الانتظار.} many{{count} طلباً جديداً في الانتظار.} other{{count} طلب جديد في الانتظار.}}'**
  String newOrders(int count);

  /// No description provided for @comeAt.
  ///
  /// In ar, this message translates to:
  /// **'تصل إلى هنا عند {hour}.'**
  String comeAt(String hour);

  /// No description provided for @comeWhenSent.
  ///
  /// In ar, this message translates to:
  /// **'تظهر هنا حين ترسلها لك الإدارة.'**
  String get comeWhenSent;

  /// No description provided for @cashToGive.
  ///
  /// In ar, this message translates to:
  /// **'سلّم النقد إلى المكتب'**
  String get cashToGive;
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
