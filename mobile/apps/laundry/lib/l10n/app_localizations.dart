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

  /// No description provided for @error_offline.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت.'**
  String get error_offline;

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

  /// No description provided for @laundryNamed.
  ///
  /// In ar, this message translates to:
  /// **'مغسلة {name}'**
  String laundryNamed(String name);

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'ثيابي للمغاسل'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In ar, this message translates to:
  /// **'اغسل ما نرسله إليك، وأبلغنا عندما يجهز.'**
  String get tagline;

  /// No description provided for @accountsFromThiyabi.
  ///
  /// In ar, this message translates to:
  /// **'تنشئ إدارة ثيابي الحسابات بعد توقيع العقد.'**
  String get accountsFromThiyabi;

  /// No description provided for @updateBody.
  ///
  /// In ar, this message translates to:
  /// **'هذه النسخة قديمة. حدّثها لتتابع العمل.'**
  String get updateBody;

  /// No description provided for @tabJobs.
  ///
  /// In ar, this message translates to:
  /// **'الأعمال'**
  String get tabJobs;

  /// No description provided for @tabLaundry.
  ///
  /// In ar, this message translates to:
  /// **'المغسلة'**
  String get tabLaundry;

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

  /// No description provided for @yesterday.
  ///
  /// In ar, this message translates to:
  /// **'أمس'**
  String get yesterday;

  /// No description provided for @readyBefore.
  ///
  /// In ar, this message translates to:
  /// **'جاهز {day} قبل {hour}'**
  String readyBefore(String day, String hour);

  /// No description provided for @state_incoming.
  ///
  /// In ar, this message translates to:
  /// **'قادم'**
  String get state_incoming;

  /// No description provided for @state_to_count.
  ///
  /// In ar, this message translates to:
  /// **'جديد'**
  String get state_to_count;

  /// No description provided for @state_washing.
  ///
  /// In ar, this message translates to:
  /// **'قيد الغسيل'**
  String get state_washing;

  /// No description provided for @state_ready.
  ///
  /// In ar, this message translates to:
  /// **'جاهز'**
  String get state_ready;

  /// No description provided for @state_gone.
  ///
  /// In ar, this message translates to:
  /// **'غادر'**
  String get state_gone;

  /// No description provided for @state_hold.
  ///
  /// In ar, this message translates to:
  /// **'معلّق'**
  String get state_hold;

  /// No description provided for @sectionTodo.
  ///
  /// In ar, this message translates to:
  /// **'للعمل الآن'**
  String get sectionTodo;

  /// No description provided for @sectionReady.
  ///
  /// In ar, this message translates to:
  /// **'في انتظار السائق'**
  String get sectionReady;

  /// No description provided for @sectionComing.
  ///
  /// In ar, this message translates to:
  /// **'في الطريق إليك'**
  String get sectionComing;

  /// No description provided for @noJobs.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أعمال الآن. ستظهر هنا.'**
  String get noJobs;

  /// No description provided for @offlineJobs.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال. هذه آخر الأعمال المعروفة.'**
  String get offlineJobs;

  /// No description provided for @paused.
  ///
  /// In ar, this message translates to:
  /// **'أوقفت استقبال الطلبات الجديدة. يمكنك تشغيله من «المغسلة».'**
  String get paused;

  /// No description provided for @driverComes.
  ///
  /// In ar, this message translates to:
  /// **'السائق سيأتي لأخذه'**
  String get driverComes;

  /// No description provided for @notCollectedYet.
  ///
  /// In ar, this message translates to:
  /// **'السائق لم يأخذ الأكياس من الزبون بعد'**
  String get notCollectedYet;

  /// No description provided for @holdBody.
  ///
  /// In ar, this message translates to:
  /// **'نراجع مشكلة في هذا الطلب. لا تغسله قبل أن نتصل بك.'**
  String get holdBody;

  /// No description provided for @receive.
  ///
  /// In ar, this message translates to:
  /// **'استلمت الأكياس'**
  String get receive;

  /// No description provided for @receiveTitle.
  ///
  /// In ar, this message translates to:
  /// **'استلام الأكياس'**
  String get receiveTitle;

  /// No description provided for @receiveBody.
  ///
  /// In ar, this message translates to:
  /// **'ضع علامة على كل كيس وصل، مع رقم ختمه.'**
  String get receiveBody;

  /// No description provided for @tickAll.
  ///
  /// In ar, this message translates to:
  /// **'ضع علامة على كل الأكياس.'**
  String get tickAll;

  /// No description provided for @countTitle.
  ///
  /// In ar, this message translates to:
  /// **'عدّ القطع'**
  String get countTitle;

  /// No description provided for @countHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على الرقم لكتابته. يمكنك تصحيح العد خلال 15 دقيقة.'**
  String get countHint;

  /// No description provided for @correctHint.
  ///
  /// In ar, this message translates to:
  /// **'صحّح العدد ثم احفظ.'**
  String get correctHint;

  /// No description provided for @howMany.
  ///
  /// In ar, this message translates to:
  /// **'كم قطعة: {name}'**
  String howMany(String name);

  /// No description provided for @oneLess.
  ///
  /// In ar, this message translates to:
  /// **'إنقاص: {what}'**
  String oneLess(String what);

  /// No description provided for @oneMore.
  ///
  /// In ar, this message translates to:
  /// **'زيادة: {what}'**
  String oneMore(String what);

  /// No description provided for @separateWhites.
  ///
  /// In ar, this message translates to:
  /// **'البياض وحده'**
  String get separateWhites;

  /// No description provided for @lightStarch.
  ///
  /// In ar, this message translates to:
  /// **'نشا خفيف'**
  String get lightStarch;

  /// No description provided for @startWashing.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الغسيل'**
  String get startWashing;

  /// No description provided for @saveCount.
  ///
  /// In ar, this message translates to:
  /// **'احفظ التصحيح'**
  String get saveCount;

  /// No description provided for @fixCountUntil.
  ///
  /// In ar, this message translates to:
  /// **'تصحيح العد (حتى {hour})'**
  String fixCountUntil(String hour);

  /// No description provided for @washingDone.
  ///
  /// In ar, this message translates to:
  /// **'الغسيل جاهز'**
  String get washingDone;

  /// No description provided for @readyTitle.
  ///
  /// In ar, this message translates to:
  /// **'هل كل الملابس جاهزة؟'**
  String get readyTitle;

  /// No description provided for @readyBody.
  ///
  /// In ar, this message translates to:
  /// **'{pieces} مغسولة وفي أكياسها. سيأتي السائق لأخذها.'**
  String readyBody(String pieces);

  /// No description provided for @readyYes.
  ///
  /// In ar, this message translates to:
  /// **'نعم، جاهزة'**
  String get readyYes;

  /// No description provided for @notYet.
  ///
  /// In ar, this message translates to:
  /// **'ليس بعد'**
  String get notYet;

  /// No description provided for @sayCode.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ هذا الرمز للسائق'**
  String get sayCode;

  /// No description provided for @problem.
  ///
  /// In ar, this message translates to:
  /// **'مشكلة؟'**
  String get problem;

  /// No description provided for @problemCall.
  ///
  /// In ar, this message translates to:
  /// **'مشكلة؟ أبلغنا'**
  String get problemCall;

  /// No description provided for @callThiyabi.
  ///
  /// In ar, this message translates to:
  /// **'اتصل بالإدارة'**
  String get callThiyabi;

  /// No description provided for @issueTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما المشكلة؟'**
  String get issueTitle;

  /// No description provided for @issue_stain.
  ///
  /// In ar, this message translates to:
  /// **'بقعة قبل الغسيل'**
  String get issue_stain;

  /// No description provided for @issue_damaged.
  ///
  /// In ar, this message translates to:
  /// **'ملابس ممزقة أو تالفة'**
  String get issue_damaged;

  /// No description provided for @issue_wrong_bag.
  ///
  /// In ar, this message translates to:
  /// **'كيس ناقص أو ليس من هذا الطلب'**
  String get issue_wrong_bag;

  /// No description provided for @issue_missing_piece.
  ///
  /// In ar, this message translates to:
  /// **'قطعة ناقصة'**
  String get issue_missing_piece;

  /// No description provided for @issue_other.
  ///
  /// In ar, this message translates to:
  /// **'مشكلة أخرى'**
  String get issue_other;

  /// No description provided for @wrongBagHint.
  ///
  /// In ar, this message translates to:
  /// **'سيتوقف هذا الطلب حتى ترد الإدارة.'**
  String get wrongBagHint;

  /// No description provided for @note.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة (اختياري)'**
  String get note;

  /// No description provided for @photo.
  ///
  /// In ar, this message translates to:
  /// **'التقط صورة'**
  String get photo;

  /// No description provided for @photoTaken.
  ///
  /// In ar, this message translates to:
  /// **'الصورة جاهزة، التقط غيرها'**
  String get photoTaken;

  /// No description provided for @sendIssue.
  ///
  /// In ar, this message translates to:
  /// **'أرسل إلى الإدارة'**
  String get sendIssue;

  /// No description provided for @issueSent.
  ///
  /// In ar, this message translates to:
  /// **'وصلت المشكلة إلى الإدارة.'**
  String get issueSent;

  /// No description provided for @jobClosedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تغيّر هذا الطلب'**
  String get jobClosedTitle;

  /// No description provided for @jobClosedBody.
  ///
  /// In ar, this message translates to:
  /// **'أنجزه شخص آخر، أو غيّرته الإدارة.'**
  String get jobClosedBody;

  /// No description provided for @backToJobs.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى الأعمال'**
  String get backToJobs;

  /// No description provided for @load.
  ///
  /// In ar, this message translates to:
  /// **'حمل المغسلة'**
  String get load;

  /// No description provided for @loadOf.
  ///
  /// In ar, this message translates to:
  /// **'{load} قطعة في اليوم'**
  String loadOf(String load);

  /// No description provided for @newOrders.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات الجديدة'**
  String get newOrders;

  /// No description provided for @accept.
  ///
  /// In ar, this message translates to:
  /// **'أستقبلها'**
  String get accept;

  /// No description provided for @pause.
  ///
  /// In ar, this message translates to:
  /// **'متوقفة'**
  String get pause;

  /// No description provided for @pauseHint.
  ///
  /// In ar, this message translates to:
  /// **'عند التوقف تبقى الطلبات التي وصلتك.'**
  String get pauseHint;

  /// No description provided for @pausedByThiyabi.
  ///
  /// In ar, this message translates to:
  /// **'أوقفت الإدارة الطلبات الجديدة لمغسلتك. اتصل بنا.'**
  String get pausedByThiyabi;

  /// No description provided for @error_account_locked.
  ///
  /// In ar, this message translates to:
  /// **'الحساب مقفل. حاول بعد 15 دقيقة أو اتصل بالإدارة.'**
  String get error_account_locked;

  /// No description provided for @error_bags_mismatch.
  ///
  /// In ar, this message translates to:
  /// **'هذه ليست أكياس هذا الطلب.'**
  String get error_bags_mismatch;

  /// No description provided for @error_count_empty.
  ///
  /// In ar, this message translates to:
  /// **'عدّ قطعة واحدة على الأقل.'**
  String get error_count_empty;

  /// No description provided for @error_count_locked.
  ///
  /// In ar, this message translates to:
  /// **'انتهت 15 دقيقة. اتصل بالإدارة لتصحيح العد.'**
  String get error_count_locked;

  /// No description provided for @error_changed.
  ///
  /// In ar, this message translates to:
  /// **'تغيّر هذا الطلب، أو لم تصلنا بعد تحديثات السائق. حاول بعد قليل أو اتصل بالإدارة.'**
  String get error_changed;

  /// No description provided for @tabMoney.
  ///
  /// In ar, this message translates to:
  /// **'مستحقاتي'**
  String get tabMoney;

  /// No description provided for @moneySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'ما كسبته وما دُفع لك'**
  String get moneySubtitle;

  /// No description provided for @moneyWaiting.
  ///
  /// In ar, this message translates to:
  /// **'مبلغ في الانتظار'**
  String get moneyWaiting;

  /// No description provided for @nextPayout.
  ///
  /// In ar, this message translates to:
  /// **'الدفعة القادمة: {day}'**
  String nextPayout(String day);

  /// No description provided for @historyTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأعمال المنتهية'**
  String get historyTitle;

  /// No description provided for @historyHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن طلب أو اختر شهرًا'**
  String get historyHint;

  /// No description provided for @sinceLastPayout.
  ///
  /// In ar, this message translates to:
  /// **'لم تُدفع بعد'**
  String get sinceLastPayout;

  /// No description provided for @nothingWaiting.
  ///
  /// In ar, this message translates to:
  /// **'لا مبالغ في الانتظار. يظهر هنا كل طلب عندما يجهز.'**
  String get nothingWaiting;

  /// No description provided for @payouts.
  ///
  /// In ar, this message translates to:
  /// **'الدفعات'**
  String get payouts;

  /// No description provided for @noPayouts.
  ///
  /// In ar, this message translates to:
  /// **'لا دفعات حتى الآن. تُدفع المستحقات كل خميس.'**
  String get noPayouts;

  /// No description provided for @showMore.
  ///
  /// In ar, this message translates to:
  /// **'عرض المزيد'**
  String get showMore;

  /// No description provided for @orderCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{طلب واحد} two{طلبان} few{{count} طلبات} many{{count} طلبًا} other{{count} طلب}}'**
  String orderCount(int count);

  /// No description provided for @untilDay.
  ///
  /// In ar, this message translates to:
  /// **'حتى {day}'**
  String untilDay(String day);

  /// No description provided for @referenceOf.
  ///
  /// In ar, this message translates to:
  /// **'بنكيلي {reference}'**
  String referenceOf(String reference);

  /// No description provided for @payoutPaid.
  ///
  /// In ar, this message translates to:
  /// **'مدفوع'**
  String get payoutPaid;

  /// No description provided for @payoutPrepared.
  ///
  /// In ar, this message translates to:
  /// **'قيد التحضير'**
  String get payoutPrepared;

  /// No description provided for @paymentWaiting.
  ///
  /// In ar, this message translates to:
  /// **'في الانتظار'**
  String get paymentWaiting;

  /// No description provided for @payoutTitle.
  ///
  /// In ar, this message translates to:
  /// **'طلبات هذه الدفعة'**
  String get payoutTitle;

  /// No description provided for @findOrder.
  ///
  /// In ar, this message translates to:
  /// **'رقم الطلب'**
  String get findOrder;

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

  /// No description provided for @nothingFound.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طلب بهذا الرقم.'**
  String get nothingFound;

  /// No description provided for @nothingThatMonth.
  ///
  /// In ar, this message translates to:
  /// **'لا أعمال منتهية في هذا الشهر.'**
  String get nothingThatMonth;

  /// No description provided for @monthEarned.
  ///
  /// In ar, this message translates to:
  /// **'ما كسبته في هذا الشهر'**
  String get monthEarned;

  /// No description provided for @ordersWord.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات'**
  String get ordersWord;

  /// No description provided for @piecesWord.
  ///
  /// In ar, this message translates to:
  /// **'القطع'**
  String get piecesWord;

  /// No description provided for @jobAmount.
  ///
  /// In ar, this message translates to:
  /// **'قيمة هذا العمل'**
  String get jobAmount;

  /// No description provided for @washingNow.
  ///
  /// In ar, this message translates to:
  /// **'قيد الغسيل الآن'**
  String get washingNow;

  /// No description provided for @lastJobs.
  ///
  /// In ar, this message translates to:
  /// **'آخر الأعمال المنتهية'**
  String get lastJobs;

  /// No description provided for @pricePerPiece.
  ///
  /// In ar, this message translates to:
  /// **'ما تكسبه عن كل قطعة'**
  String get pricePerPiece;

  /// No description provided for @step_coming.
  ///
  /// In ar, this message translates to:
  /// **'الآن دور السائق: عليه أولاً أن يأخذ الأكياس من الزبون في تطبيقه. ستصلك قريباً.'**
  String get step_coming;

  /// No description provided for @step_receive.
  ///
  /// In ar, this message translates to:
  /// **'الأكياس في الطريق. أكّد استلامها عندما تصل.'**
  String get step_receive;

  /// No description provided for @step_count.
  ///
  /// In ar, this message translates to:
  /// **'الأكياس عندك. عدّ القطع، وبعدها يمكنك أن تقول إن الغسيل جاهز.'**
  String get step_count;

  /// No description provided for @step_wash.
  ///
  /// In ar, this message translates to:
  /// **'اغسل القطع ثم اضغط «الغسيل جاهز». سيظهر رمز السائق.'**
  String get step_wash;

  /// No description provided for @step_ready.
  ///
  /// In ar, this message translates to:
  /// **'انتهى العمل. اقرأ هذا الرمز للسائق عندما يأتي.'**
  String get step_ready;

  /// No description provided for @pageOfJob.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الطلب'**
  String get pageOfJob;

  /// No description provided for @path_taken.
  ///
  /// In ar, this message translates to:
  /// **'السائق يأخذ الأكياس من الزبون'**
  String get path_taken;

  /// No description provided for @path_received.
  ///
  /// In ar, this message translates to:
  /// **'تستلم الأكياس'**
  String get path_received;

  /// No description provided for @path_counted.
  ///
  /// In ar, this message translates to:
  /// **'تعدّ القطع وتعرف ما ستكسبه'**
  String get path_counted;

  /// No description provided for @path_washed.
  ///
  /// In ar, this message translates to:
  /// **'تغسل ثم تضغط «الغسيل جاهز»'**
  String get path_washed;

  /// No description provided for @path_code.
  ///
  /// In ar, this message translates to:
  /// **'تقرأ الرمز للسائق عندما يأتي'**
  String get path_code;

  /// No description provided for @pathTitle.
  ///
  /// In ar, this message translates to:
  /// **'خطوات هذا الطلب'**
  String get pathTitle;

  /// No description provided for @newJobs.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{طلب جديد} two{طلبان جديدان} few{{count} طلبات جديدة} many{{count} طلباً جديداً} other{{count} طلب جديد}}'**
  String newJobs(int count);

  /// No description provided for @bagsOnTheWay.
  ///
  /// In ar, this message translates to:
  /// **'{code}: السائق أخذ الأكياس وهو قادم'**
  String bagsOnTheWay(String code);

  /// No description provided for @sectionTonight.
  ///
  /// In ar, this message translates to:
  /// **'للإنهاء اليوم'**
  String get sectionTonight;

  /// No description provided for @tonightBefore.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يجهز قبل {hour}'**
  String tonightBefore(String hour);

  /// No description provided for @tonightDone.
  ///
  /// In ar, this message translates to:
  /// **'كل شيء جاهز لهذا المساء'**
  String get tonightDone;

  /// No description provided for @tonightNothing.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء للإنهاء اليوم'**
  String get tonightNothing;

  /// No description provided for @tonightReady.
  ///
  /// In ar, this message translates to:
  /// **'{ready} من {total} جاهز'**
  String tonightReady(String ready, String total);

  /// No description provided for @tonightLate.
  ///
  /// In ar, this message translates to:
  /// **'انتهى الوقت'**
  String get tonightLate;

  /// No description provided for @timeLeft.
  ///
  /// In ar, this message translates to:
  /// **'بقي {time}'**
  String timeLeft(String time);

  /// No description provided for @hoursLeft.
  ///
  /// In ar, this message translates to:
  /// **'{hours} س {minutes} د'**
  String hoursLeft(String hours, String minutes);

  /// No description provided for @minutesLeft.
  ///
  /// In ar, this message translates to:
  /// **'{minutes} د'**
  String minutesLeft(String minutes);

  /// No description provided for @visitAt.
  ///
  /// In ar, this message translates to:
  /// **'يمر السائق حوالي {hour}.'**
  String visitAt(String hour);

  /// No description provided for @visitTakes.
  ///
  /// In ar, this message translates to:
  /// **'يأخذ: {orders}'**
  String visitTakes(String orders);

  /// No description provided for @visitLeaves.
  ///
  /// In ar, this message translates to:
  /// **'يترك: {orders}'**
  String visitLeaves(String orders);

  /// No description provided for @oneCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز واحد للسائق، لكل هذه الطلبات'**
  String get oneCode;

  /// No description provided for @recounted.
  ///
  /// In ar, this message translates to:
  /// **'أعدت العدّ: {pieces}'**
  String recounted(String pieces);

  /// No description provided for @tickOrders.
  ///
  /// In ar, this message translates to:
  /// **'ضع علامة على كل أكياس الطلب لتأكيده.'**
  String get tickOrders;

  /// No description provided for @receiveAll.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, zero{استلم كل شيء: لا طلبات} one{استلم كل شيء: طلب واحد} two{استلم كل شيء: طلبان} few{استلم كل شيء: {count} طلبات} many{استلم كل شيء: {count} طلباً} other{استلم كل شيء: {count} طلب}}'**
  String receiveAll(int count);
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
