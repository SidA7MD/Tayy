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
