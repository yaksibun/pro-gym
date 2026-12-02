import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ru.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ru'),
    Locale('uz'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In uz, this message translates to:
  /// **'Pro Gym'**
  String get appTitle;

  /// No description provided for @languageName.
  ///
  /// In uz, this message translates to:
  /// **'Oʻzbekcha'**
  String get languageName;

  /// No description provided for @navCheckIn.
  ///
  /// In uz, this message translates to:
  /// **'Check-in'**
  String get navCheckIn;

  /// No description provided for @navDashboard.
  ///
  /// In uz, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navMembers.
  ///
  /// In uz, this message translates to:
  /// **'Aʼzolar'**
  String get navMembers;

  /// No description provided for @navSchedule.
  ///
  /// In uz, this message translates to:
  /// **'Sozlamalar'**
  String get navSchedule;

  /// No description provided for @navScheduleShort.
  ///
  /// In uz, this message translates to:
  /// **'Sozlamalar'**
  String get navScheduleShort;

  /// No description provided for @navAdmins.
  ///
  /// In uz, this message translates to:
  /// **'Adminlar'**
  String get navAdmins;

  /// No description provided for @roleSuperAdmin.
  ///
  /// In uz, this message translates to:
  /// **'Super admin'**
  String get roleSuperAdmin;

  /// No description provided for @ownerName.
  ///
  /// In uz, this message translates to:
  /// **'Zal egasi'**
  String get ownerName;

  /// No description provided for @comingSoonTitle.
  ///
  /// In uz, this message translates to:
  /// **'Bu boʻlim tez orada'**
  String get comingSoonTitle;

  /// No description provided for @comingSoonBody.
  ///
  /// In uz, this message translates to:
  /// **'Maketdagi koʻrinishda keyingi bosqichda yoziladi.'**
  String get comingSoonBody;

  /// No description provided for @close.
  ///
  /// In uz, this message translates to:
  /// **'Yopish'**
  String get close;

  /// No description provided for @later.
  ///
  /// In uz, this message translates to:
  /// **'Keyinroq'**
  String get later;

  /// No description provided for @back.
  ///
  /// In uz, this message translates to:
  /// **'Orqaga'**
  String get back;

  /// No description provided for @retry.
  ///
  /// In uz, this message translates to:
  /// **'Qayta urinish'**
  String get retry;

  /// No description provided for @optional.
  ///
  /// In uz, this message translates to:
  /// **'(ixtiyoriy)'**
  String get optional;

  /// No description provided for @guest.
  ///
  /// In uz, this message translates to:
  /// **'Mehmon'**
  String get guest;

  /// No description provided for @errorGeneric.
  ///
  /// In uz, this message translates to:
  /// **'Nimadir xato ketdi. Qayta urinib koʻring.'**
  String get errorGeneric;

  /// No description provided for @money.
  ///
  /// In uz, this message translates to:
  /// **'{amount} soʻm'**
  String money(String amount);

  /// No description provided for @daysLeft.
  ///
  /// In uz, this message translates to:
  /// **'{count, plural, other{{count} kun qoldi}}'**
  String daysLeft(int count);

  /// No description provided for @daysCount.
  ///
  /// In uz, this message translates to:
  /// **'{count, plural, other{{count} kun}}'**
  String daysCount(int count);

  /// No description provided for @gymOpenUntil.
  ///
  /// In uz, this message translates to:
  /// **'Ochiq · {hours}'**
  String gymOpenUntil(String hours);

  /// No description provided for @gymClosedNow.
  ///
  /// In uz, this message translates to:
  /// **'Hozir yopiq'**
  String get gymClosedNow;

  /// No description provided for @scanTitle.
  ///
  /// In uz, this message translates to:
  /// **'QR skanerlash'**
  String get scanTitle;

  /// No description provided for @cameraActive.
  ///
  /// In uz, this message translates to:
  /// **'Kamera faol'**
  String get cameraActive;

  /// No description provided for @scanHint.
  ///
  /// In uz, this message translates to:
  /// **'Aʼzo QR kodini kameraga koʻrsating, kirish oʻzi yoziladi'**
  String get scanHint;

  /// No description provided for @cameraUnavailable.
  ///
  /// In uz, this message translates to:
  /// **'Kamera ishlamayapti. Ruxsat berilganini tekshiring yoki qidiruvdan foydalaning.'**
  String get cameraUnavailable;

  /// No description provided for @switchCamera.
  ///
  /// In uz, this message translates to:
  /// **'Kamerani almashtirish (old / orqa)'**
  String get switchCamera;

  /// No description provided for @searchLabel.
  ///
  /// In uz, this message translates to:
  /// **'Ism yoki telefon raqam boʻyicha qidirish'**
  String get searchLabel;

  /// No description provided for @searchHint.
  ///
  /// In uz, this message translates to:
  /// **'Jasur yoki 90 123'**
  String get searchHint;

  /// No description provided for @clearSearch.
  ///
  /// In uz, this message translates to:
  /// **'Qidiruvni tozalash'**
  String get clearSearch;

  /// No description provided for @searchTooShort.
  ///
  /// In uz, this message translates to:
  /// **'Kamida 2 ta harf yoki raqam yozing.'**
  String get searchTooShort;

  /// No description provided for @searchNoResults.
  ///
  /// In uz, this message translates to:
  /// **'Hech kim topilmadi. Ismni yoki raqamni tekshiring.'**
  String get searchNoResults;

  /// No description provided for @actionArrived.
  ///
  /// In uz, this message translates to:
  /// **'Keldi'**
  String get actionArrived;

  /// No description provided for @actionView.
  ///
  /// In uz, this message translates to:
  /// **'Koʻrish'**
  String get actionView;

  /// No description provided for @actionPay.
  ///
  /// In uz, this message translates to:
  /// **'Toʻlov'**
  String get actionPay;

  /// No description provided for @sellDailyPass.
  ///
  /// In uz, this message translates to:
  /// **'Kunlik kirish sotish'**
  String get sellDailyPass;

  /// No description provided for @openKiosk.
  ///
  /// In uz, this message translates to:
  /// **'Kiosk rejimini yoqish'**
  String get openKiosk;

  /// No description provided for @todayTitle.
  ///
  /// In uz, this message translates to:
  /// **'Bugun kirganlar'**
  String get todayTitle;

  /// No description provided for @todayTotal.
  ///
  /// In uz, this message translates to:
  /// **'Jami'**
  String get todayTotal;

  /// No description provided for @kindVip.
  ///
  /// In uz, this message translates to:
  /// **'VIP'**
  String get kindVip;

  /// No description provided for @kindDaily.
  ///
  /// In uz, this message translates to:
  /// **'Kunlik'**
  String get kindDaily;

  /// No description provided for @todayEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Bugun hali hech kim kirmagan.'**
  String get todayEmpty;

  /// No description provided for @repeatEntry.
  ///
  /// In uz, this message translates to:
  /// **'qayta'**
  String get repeatEntry;

  /// No description provided for @methodQr.
  ///
  /// In uz, this message translates to:
  /// **'QR'**
  String get methodQr;

  /// No description provided for @methodSearch.
  ///
  /// In uz, this message translates to:
  /// **'Qidiruv'**
  String get methodSearch;

  /// No description provided for @methodKiosk.
  ///
  /// In uz, this message translates to:
  /// **'Kiosk'**
  String get methodKiosk;

  /// No description provided for @methodGymQr.
  ///
  /// In uz, this message translates to:
  /// **'Zal QR'**
  String get methodGymQr;

  /// No description provided for @chipVipExpired.
  ///
  /// In uz, this message translates to:
  /// **'VIP tugagan'**
  String get chipVipExpired;

  /// No description provided for @chipCheckedIn.
  ///
  /// In uz, this message translates to:
  /// **'Bugun kirgan'**
  String get chipCheckedIn;

  /// No description provided for @chipDaily.
  ///
  /// In uz, this message translates to:
  /// **'Kunlik'**
  String get chipDaily;

  /// No description provided for @chipClosed.
  ///
  /// In uz, this message translates to:
  /// **'Zal yopiq'**
  String get chipClosed;

  /// No description provided for @chipDayNotAllowed.
  ///
  /// In uz, this message translates to:
  /// **'Bugun mumkin emas'**
  String get chipDayNotAllowed;

  /// No description provided for @resultVipActive.
  ///
  /// In uz, this message translates to:
  /// **'VIP faol'**
  String get resultVipActive;

  /// No description provided for @resultVipExpiring.
  ///
  /// In uz, this message translates to:
  /// **'VIP tugayapti'**
  String get resultVipExpiring;

  /// No description provided for @resultVipExpired.
  ///
  /// In uz, this message translates to:
  /// **'Obuna tugagan'**
  String get resultVipExpired;

  /// No description provided for @resultAlreadyIn.
  ///
  /// In uz, this message translates to:
  /// **'Takroriy kirish'**
  String get resultAlreadyIn;

  /// No description provided for @resultDaily.
  ///
  /// In uz, this message translates to:
  /// **'Kunlik kirish'**
  String get resultDaily;

  /// No description provided for @resultClosed.
  ///
  /// In uz, this message translates to:
  /// **'Zal yopiq'**
  String get resultClosed;

  /// No description provided for @resultDayNotAllowed.
  ///
  /// In uz, this message translates to:
  /// **'Ruxsat yoʻq'**
  String get resultDayNotAllowed;

  /// No description provided for @resultUnknown.
  ///
  /// In uz, this message translates to:
  /// **'Topilmadi'**
  String get resultUnknown;

  /// No description provided for @resultAdmitted.
  ///
  /// In uz, this message translates to:
  /// **'Kiritildi'**
  String get resultAdmitted;

  /// No description provided for @titleEntryRecorded.
  ///
  /// In uz, this message translates to:
  /// **'Kirish yozildi · {time}'**
  String titleEntryRecorded(String time);

  /// No description provided for @titleExpiringRecorded.
  ///
  /// In uz, this message translates to:
  /// **'{count, plural, other{{count} kun qoldi · kirish yozildi}}'**
  String titleExpiringRecorded(int count);

  /// No description provided for @titleNotRecorded.
  ///
  /// In uz, this message translates to:
  /// **'Kirish yozilmadi'**
  String get titleNotRecorded;

  /// No description provided for @titleAlreadyIn.
  ///
  /// In uz, this message translates to:
  /// **'Bugun {time} da kirgan'**
  String titleAlreadyIn(String time);

  /// No description provided for @titleTakePayment.
  ///
  /// In uz, this message translates to:
  /// **'Toʻlovni qabul qiling'**
  String get titleTakePayment;

  /// No description provided for @titleClosed.
  ///
  /// In uz, this message translates to:
  /// **'Hozir ish vaqti emas'**
  String get titleClosed;

  /// No description provided for @titleDayNotAllowed.
  ///
  /// In uz, this message translates to:
  /// **'Bu tarif bugun amal qilmaydi'**
  String get titleDayNotAllowed;

  /// No description provided for @titleUnknownQr.
  ///
  /// In uz, this message translates to:
  /// **'QR kod tanilmadi'**
  String get titleUnknownQr;

  /// No description provided for @fieldPlan.
  ///
  /// In uz, this message translates to:
  /// **'Tarif'**
  String get fieldPlan;

  /// No description provided for @fieldPeriod.
  ///
  /// In uz, this message translates to:
  /// **'Muddat'**
  String get fieldPeriod;

  /// No description provided for @fieldLeft.
  ///
  /// In uz, this message translates to:
  /// **'Qolgan'**
  String get fieldLeft;

  /// No description provided for @fieldMethod.
  ///
  /// In uz, this message translates to:
  /// **'Usul'**
  String get fieldMethod;

  /// No description provided for @fieldEnded.
  ///
  /// In uz, this message translates to:
  /// **'Tugagan'**
  String get fieldEnded;

  /// No description provided for @fieldFirstVisit.
  ///
  /// In uz, this message translates to:
  /// **'Bugungi kirish'**
  String get fieldFirstVisit;

  /// No description provided for @planVipMonth.
  ///
  /// In uz, this message translates to:
  /// **'VIP · 1 oy'**
  String get planVipMonth;

  /// No description provided for @planDaily.
  ///
  /// In uz, this message translates to:
  /// **'Kunlik'**
  String get planDaily;

  /// No description provided for @daysUsed.
  ///
  /// In uz, this message translates to:
  /// **'{total} kundan {used} kuni oʻtdi'**
  String daysUsed(int total, int used);

  /// No description provided for @autoCloseHint.
  ///
  /// In uz, this message translates to:
  /// **'Oyna bir necha soniyada oʻzi yopiladi'**
  String get autoCloseHint;

  /// No description provided for @expiringHint.
  ///
  /// In uz, this message translates to:
  /// **'Mijozga uzaytirishni taklif qiling'**
  String get expiringHint;

  /// No description provided for @expiredChoose.
  ///
  /// In uz, this message translates to:
  /// **'Kiritish uchun toʻlov turini tanlang:'**
  String get expiredChoose;

  /// No description provided for @alreadyInBody.
  ///
  /// In uz, this message translates to:
  /// **'VIP kuniga 1 marta hisoblanadi. Mijoz chiqib qaytgan boʻlsa, qayta kiritishingiz mumkin, bu yangi kirish sifatida sanalmaydi.'**
  String get alreadyInBody;

  /// No description provided for @closedBodyHours.
  ///
  /// In uz, this message translates to:
  /// **'Bugungi ish vaqti: {hours}.'**
  String closedBodyHours(String hours);

  /// No description provided for @closedBodyDayOff.
  ///
  /// In uz, this message translates to:
  /// **'Bugun dam olish kuni.'**
  String get closedBodyDayOff;

  /// No description provided for @closedVipHint.
  ///
  /// In uz, this message translates to:
  /// **'VIP aʼzoni ish vaqtidan tashqari kiritish mumkin.'**
  String get closedVipHint;

  /// No description provided for @dayNotAllowedBody.
  ///
  /// In uz, this message translates to:
  /// **'Aʼzoning tarifi bu hafta kuniga tegishli emas.'**
  String get dayNotAllowedBody;

  /// No description provided for @unknownQrBody.
  ///
  /// In uz, this message translates to:
  /// **'QR eskirgan yoki yaroqsiz boʻlishi mumkin. Aʼzoni ism yoki telefon raqami orqali qidiring.'**
  String get unknownQrBody;

  /// No description provided for @entryCancelled.
  ///
  /// In uz, this message translates to:
  /// **'Kirish bekor qilindi'**
  String get entryCancelled;

  /// No description provided for @actionRenewVip.
  ///
  /// In uz, this message translates to:
  /// **'VIP uzaytirish · {price}'**
  String actionRenewVip(String price);

  /// No description provided for @actionDailyToday.
  ///
  /// In uz, this message translates to:
  /// **'Bugun kunlik · {price}'**
  String actionDailyToday(String price);

  /// No description provided for @actionEnterAnyway.
  ///
  /// In uz, this message translates to:
  /// **'Baribir kiritish'**
  String get actionEnterAnyway;

  /// No description provided for @actionCancelEntry.
  ///
  /// In uz, this message translates to:
  /// **'Kirishni bekor qilish'**
  String get actionCancelEntry;

  /// No description provided for @actionSearchInstead.
  ///
  /// In uz, this message translates to:
  /// **'Qidiruv orqali topish'**
  String get actionSearchInstead;

  /// No description provided for @paymentMethod.
  ///
  /// In uz, this message translates to:
  /// **'Toʻlov usuli'**
  String get paymentMethod;

  /// No description provided for @payCash.
  ///
  /// In uz, this message translates to:
  /// **'Naqd'**
  String get payCash;

  /// No description provided for @payCard.
  ///
  /// In uz, this message translates to:
  /// **'Karta'**
  String get payCard;

  /// No description provided for @payClick.
  ///
  /// In uz, this message translates to:
  /// **'Click'**
  String get payClick;

  /// No description provided for @payPayme.
  ///
  /// In uz, this message translates to:
  /// **'Payme'**
  String get payPayme;

  /// No description provided for @fieldName.
  ///
  /// In uz, this message translates to:
  /// **'Ism'**
  String get fieldName;

  /// No description provided for @fieldPhone.
  ///
  /// In uz, this message translates to:
  /// **'Telefon'**
  String get fieldPhone;

  /// No description provided for @saveMember.
  ///
  /// In uz, this message translates to:
  /// **'Keyingi safar tez topish uchun saqlash'**
  String get saveMember;

  /// No description provided for @total.
  ///
  /// In uz, this message translates to:
  /// **'Jami'**
  String get total;

  /// No description provided for @confirmDaily.
  ///
  /// In uz, this message translates to:
  /// **'Toʻlov olindi · Kiritish'**
  String get confirmDaily;

  /// No description provided for @confirmRenew.
  ///
  /// In uz, this message translates to:
  /// **'Toʻlov olindi · Uzaytirish'**
  String get confirmRenew;

  /// No description provided for @renewTitle.
  ///
  /// In uz, this message translates to:
  /// **'Obuna sotish'**
  String get renewTitle;

  /// No description provided for @validationNameRequired.
  ///
  /// In uz, this message translates to:
  /// **'Saqlash uchun ismni kiriting'**
  String get validationNameRequired;

  /// No description provided for @validationPhoneInvalid.
  ///
  /// In uz, this message translates to:
  /// **'Telefon raqam notoʻgʻri'**
  String get validationPhoneInvalid;

  /// No description provided for @kioskMode.
  ///
  /// In uz, this message translates to:
  /// **'Kiosk rejimi'**
  String get kioskMode;

  /// No description provided for @kioskWelcome.
  ///
  /// In uz, this message translates to:
  /// **'Xush kelibsiz!'**
  String get kioskWelcome;

  /// No description provided for @kioskPrompt.
  ///
  /// In uz, this message translates to:
  /// **'Aʼzo raqamingizni kiriting'**
  String get kioskPrompt;

  /// No description provided for @kioskIdleHint.
  ///
  /// In uz, this message translates to:
  /// **'Raqamingiz QR kartangizda va Telegram botda yozilgan.'**
  String get kioskIdleHint;

  /// No description provided for @kioskItsMe.
  ///
  /// In uz, this message translates to:
  /// **'Bu men — kirish'**
  String get kioskItsMe;

  /// No description provided for @kioskNotMe.
  ///
  /// In uz, this message translates to:
  /// **'Men emas'**
  String get kioskNotMe;

  /// No description provided for @kioskChooseName.
  ///
  /// In uz, this message translates to:
  /// **'Bu raqam bilan bir nechta aʼzo bor. Ismingizni tanlang:'**
  String get kioskChooseName;

  /// No description provided for @kioskNotFound.
  ///
  /// In uz, this message translates to:
  /// **'Bu raqam bilan aʼzo topilmadi'**
  String get kioskNotFound;

  /// No description provided for @kioskAskAdmin.
  ///
  /// In uz, this message translates to:
  /// **'Iltimos, administratorga murojaat qiling.'**
  String get kioskAskAdmin;

  /// No description provided for @kioskRetry.
  ///
  /// In uz, this message translates to:
  /// **'Qaytadan kiritish'**
  String get kioskRetry;

  /// No description provided for @kioskEntryRecorded.
  ///
  /// In uz, this message translates to:
  /// **'Kirish yozildi · {time}'**
  String kioskEntryRecorded(String time);

  /// No description provided for @kioskGoodWorkout.
  ///
  /// In uz, this message translates to:
  /// **'Yaxshi mashgʻulot, {name}!'**
  String kioskGoodWorkout(String name);

  /// No description provided for @kioskNext.
  ///
  /// In uz, this message translates to:
  /// **'Keyingi aʼzo'**
  String get kioskNext;

  /// No description provided for @kioskClear.
  ///
  /// In uz, this message translates to:
  /// **'Tozalash'**
  String get kioskClear;

  /// No description provided for @kioskBackspace.
  ///
  /// In uz, this message translates to:
  /// **'Oxirgi raqamni oʻchirish'**
  String get kioskBackspace;

  /// No description provided for @kioskOrQr.
  ///
  /// In uz, this message translates to:
  /// **'yoki QR kodingizni planshet kamerasiga koʻrsating'**
  String get kioskOrQr;

  /// No description provided for @kioskExit.
  ///
  /// In uz, this message translates to:
  /// **'Admin rejimiga qaytish'**
  String get kioskExit;

  /// No description provided for @kioskPinTitle.
  ///
  /// In uz, this message translates to:
  /// **'Admin PIN kodi'**
  String get kioskPinTitle;

  /// No description provided for @kioskPinHint.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha PIN: 0000'**
  String get kioskPinHint;

  /// No description provided for @kioskPinWrong.
  ///
  /// In uz, this message translates to:
  /// **'PIN notoʻgʻri'**
  String get kioskPinWrong;

  /// No description provided for @kioskPinConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Chiqish'**
  String get kioskPinConfirm;

  /// No description provided for @kioskDeniedExpired.
  ///
  /// In uz, this message translates to:
  /// **'Obunangiz tugagan.'**
  String get kioskDeniedExpired;

  /// No description provided for @kioskDeniedAlreadyIn.
  ///
  /// In uz, this message translates to:
  /// **'Bugun allaqachon kirgansiz.'**
  String get kioskDeniedAlreadyIn;

  /// No description provided for @kioskDeniedDaily.
  ///
  /// In uz, this message translates to:
  /// **'Kunlik toʻlov kerak.'**
  String get kioskDeniedDaily;

  /// No description provided for @kioskDeniedClosed.
  ///
  /// In uz, this message translates to:
  /// **'Zal hozir yopiq.'**
  String get kioskDeniedClosed;

  /// No description provided for @kioskDeniedDay.
  ///
  /// In uz, this message translates to:
  /// **'Tarifingiz bugun amal qilmaydi.'**
  String get kioskDeniedDay;

  /// No description provided for @kioskEnteredDigits.
  ///
  /// In uz, this message translates to:
  /// **'Kiritilgan raqamlar'**
  String get kioskEnteredDigits;

  /// No description provided for @kioskKeypad.
  ///
  /// In uz, this message translates to:
  /// **'Raqam klaviaturasi'**
  String get kioskKeypad;

  /// No description provided for @newMember.
  ///
  /// In uz, this message translates to:
  /// **'Yangi aʼzo'**
  String get newMember;

  /// No description provided for @newMemberTitle.
  ///
  /// In uz, this message translates to:
  /// **'Yangi aʼzo qoʻshish'**
  String get newMemberTitle;

  /// No description provided for @planDailyHint.
  ///
  /// In uz, this message translates to:
  /// **'Har kelganda {price}'**
  String planDailyHint(String price);

  /// No description provided for @planVipHint.
  ///
  /// In uz, this message translates to:
  /// **'{days} kun · {price}'**
  String planVipHint(int days, String price);

  /// No description provided for @memberSave.
  ///
  /// In uz, this message translates to:
  /// **'Saqlash'**
  String get memberSave;

  /// No description provided for @memberSaveAndPay.
  ///
  /// In uz, this message translates to:
  /// **'Toʻlov olindi · Saqlash'**
  String get memberSaveAndPay;

  /// No description provided for @memberAdded.
  ///
  /// In uz, this message translates to:
  /// **'Aʼzo qoʻshildi'**
  String get memberAdded;

  /// No description provided for @memberQrTitle.
  ///
  /// In uz, this message translates to:
  /// **'Aʼzo QR kodi'**
  String get memberQrTitle;

  /// No description provided for @memberQrHint.
  ///
  /// In uz, this message translates to:
  /// **'Bu QR kodni aʼzoga bering: telefoniga rasmga olsin yoki chop eting.'**
  String get memberQrHint;

  /// No description provided for @memberCode.
  ///
  /// In uz, this message translates to:
  /// **'ID: {code}'**
  String memberCode(String code);

  /// No description provided for @actionCheckInNow.
  ///
  /// In uz, this message translates to:
  /// **'Hozir kiritish'**
  String get actionCheckInNow;

  /// No description provided for @actionShowQr.
  ///
  /// In uz, this message translates to:
  /// **'QR kod'**
  String get actionShowQr;

  /// No description provided for @actionBuyVip.
  ///
  /// In uz, this message translates to:
  /// **'VIP sotish · {price}'**
  String actionBuyVip(String price);

  /// No description provided for @actionSendQr.
  ///
  /// In uz, this message translates to:
  /// **'QR ni yuborish'**
  String get actionSendQr;

  /// No description provided for @qrShareText.
  ///
  /// In uz, this message translates to:
  /// **'{name}, bu sizning Pro Gym QR kodingiz. Zalga kirishda koʻrsating.'**
  String qrShareText(String name);

  /// No description provided for @qrShareBotLine.
  ///
  /// In uz, this message translates to:
  /// **'QR kodni istalgan vaqtda olish va VIP eslatmalari uchun Telegram bot: {link}'**
  String qrShareBotLine(String link);

  /// No description provided for @qrShareFailed.
  ///
  /// In uz, this message translates to:
  /// **'Yuborib boʻlmadi. Qayta urinib koʻring.'**
  String get qrShareFailed;

  /// No description provided for @telegramBotHint.
  ///
  /// In uz, this message translates to:
  /// **'Yoki aʼzo Telegramda {bot} botiga telefon raqamini yuborsin: QR oʻzi keladi.'**
  String telegramBotHint(String bot);

  /// No description provided for @roleAdmin.
  ///
  /// In uz, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @signOut.
  ///
  /// In uz, this message translates to:
  /// **'Chiqish'**
  String get signOut;

  /// No description provided for @loginTitle.
  ///
  /// In uz, this message translates to:
  /// **'Kirish'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In uz, this message translates to:
  /// **'Admin akkauntingiz bilan kiring'**
  String get loginSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In uz, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In uz, this message translates to:
  /// **'Parol'**
  String get passwordLabel;

  /// No description provided for @showPassword.
  ///
  /// In uz, this message translates to:
  /// **'Parolni koʻrsatish'**
  String get showPassword;

  /// No description provided for @loginButton.
  ///
  /// In uz, this message translates to:
  /// **'Kirish'**
  String get loginButton;

  /// No description provided for @loginInvalid.
  ///
  /// In uz, this message translates to:
  /// **'Email yoki parol notoʻgʻri.'**
  String get loginInvalid;

  /// No description provided for @loginNotAdmin.
  ///
  /// In uz, this message translates to:
  /// **'Bu akkaunt admin emas. Super admin sizni adminlar roʻyxatiga qoʻshishi kerak.'**
  String get loginNotAdmin;

  /// No description provided for @loginSchemaMissing.
  ///
  /// In uz, this message translates to:
  /// **'Baza sozlanmagan: supabase/schema.sql ni SQL Editorda ishga tushiring.'**
  String get loginSchemaMissing;

  /// No description provided for @loginNetwork.
  ///
  /// In uz, this message translates to:
  /// **'Serverga ulanib boʻlmadi. Internetni tekshirib, qayta urinib koʻring.'**
  String get loginNetwork;

  /// No description provided for @settingsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Sozlamalar'**
  String get settingsTitle;

  /// No description provided for @settingsReadOnly.
  ///
  /// In uz, this message translates to:
  /// **'Sozlamalarni faqat ruxsati bor admin oʻzgartira oladi.'**
  String get settingsReadOnly;

  /// No description provided for @saveChanges.
  ///
  /// In uz, this message translates to:
  /// **'Saqlash'**
  String get saveChanges;

  /// No description provided for @savedToast.
  ///
  /// In uz, this message translates to:
  /// **'Saqlandi'**
  String get savedToast;

  /// No description provided for @sectionSchedule.
  ///
  /// In uz, this message translates to:
  /// **'Haftalik ish jadvali'**
  String get sectionSchedule;

  /// No description provided for @openDaysCount.
  ///
  /// In uz, this message translates to:
  /// **'Haftada {count} kun ochiq'**
  String openDaysCount(int count);

  /// No description provided for @dayOff.
  ///
  /// In uz, this message translates to:
  /// **'Dam olish kuni'**
  String get dayOff;

  /// No description provided for @opensAt.
  ///
  /// In uz, this message translates to:
  /// **'Ochilish'**
  String get opensAt;

  /// No description provided for @closesAt.
  ///
  /// In uz, this message translates to:
  /// **'Yopilish'**
  String get closesAt;

  /// No description provided for @scheduleHint.
  ///
  /// In uz, this message translates to:
  /// **'Yopiq vaqtda check-in qilinmaydi, kioskda “Zal yopiq” chiqadi.'**
  String get scheduleHint;

  /// No description provided for @sectionSpecialDays.
  ///
  /// In uz, this message translates to:
  /// **'Maxsus kunlar'**
  String get sectionSpecialDays;

  /// No description provided for @specialDaysHint.
  ///
  /// In uz, this message translates to:
  /// **'Bayram yoki qisqa kunlar. Haftalik jadvaldan ustun turadi.'**
  String get specialDaysHint;

  /// No description provided for @noSpecialDays.
  ///
  /// In uz, this message translates to:
  /// **'Maxsus kunlar yoʻq.'**
  String get noSpecialDays;

  /// No description provided for @addDay.
  ///
  /// In uz, this message translates to:
  /// **'Kun qoʻshish'**
  String get addDay;

  /// No description provided for @dateLabel.
  ///
  /// In uz, this message translates to:
  /// **'Sana'**
  String get dateLabel;

  /// No description provided for @noteLabel.
  ///
  /// In uz, this message translates to:
  /// **'Izoh'**
  String get noteLabel;

  /// No description provided for @specialClosed.
  ///
  /// In uz, this message translates to:
  /// **'Yopiq'**
  String get specialClosed;

  /// No description provided for @specialShort.
  ///
  /// In uz, this message translates to:
  /// **'Qisqa kun'**
  String get specialShort;

  /// No description provided for @specialClosedAllDay.
  ///
  /// In uz, this message translates to:
  /// **'Kun boʻyi yopiq'**
  String get specialClosedAllDay;

  /// No description provided for @removeDay.
  ///
  /// In uz, this message translates to:
  /// **'Oʻchirish'**
  String get removeDay;

  /// No description provided for @cancel.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish'**
  String get cancel;

  /// No description provided for @add.
  ///
  /// In uz, this message translates to:
  /// **'Qoʻshish'**
  String get add;

  /// No description provided for @sectionPlans.
  ///
  /// In uz, this message translates to:
  /// **'Tariflar'**
  String get sectionPlans;

  /// No description provided for @planDailyTitle.
  ///
  /// In uz, this message translates to:
  /// **'Bir martalik kirish'**
  String get planDailyTitle;

  /// No description provided for @planVipTitle.
  ///
  /// In uz, this message translates to:
  /// **'1 oylik obuna'**
  String get planVipTitle;

  /// No description provided for @priceLabel.
  ///
  /// In uz, this message translates to:
  /// **'Narx'**
  String get priceLabel;

  /// No description provided for @durationLabel.
  ///
  /// In uz, this message translates to:
  /// **'Muddat'**
  String get durationLabel;

  /// No description provided for @daysUnit.
  ///
  /// In uz, this message translates to:
  /// **'kun'**
  String get daysUnit;

  /// No description provided for @visitsPerDayLabel.
  ///
  /// In uz, this message translates to:
  /// **'Kuniga kirish'**
  String get visitsPerDayLabel;

  /// No description provided for @visitsOnce.
  ///
  /// In uz, this message translates to:
  /// **'1 marta'**
  String get visitsOnce;

  /// No description provided for @visitsUnlimited.
  ///
  /// In uz, this message translates to:
  /// **'Cheksiz'**
  String get visitsUnlimited;

  /// No description provided for @allowedDaysLabel.
  ///
  /// In uz, this message translates to:
  /// **'Qaysi kunlari kelishi mumkin'**
  String get allowedDaysLabel;

  /// No description provided for @sectionAccount.
  ///
  /// In uz, this message translates to:
  /// **'Hisob'**
  String get sectionAccount;

  /// No description provided for @languageLabel.
  ///
  /// In uz, this message translates to:
  /// **'Til'**
  String get languageLabel;

  /// No description provided for @validationHoursInvalid.
  ///
  /// In uz, this message translates to:
  /// **'Yopilish vaqti ochilishdan keyin boʻlishi kerak.'**
  String get validationHoursInvalid;

  /// No description provided for @validationPriceInvalid.
  ///
  /// In uz, this message translates to:
  /// **'Narxni toʻgʻri kiriting.'**
  String get validationPriceInvalid;

  /// No description provided for @validationDurationInvalid.
  ///
  /// In uz, this message translates to:
  /// **'Muddatni kiriting (kamida 1 kun).'**
  String get validationDurationInvalid;

  /// No description provided for @validationWeekdaysEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Kamida bitta kunni tanlang.'**
  String get validationWeekdaysEmpty;

  /// No description provided for @offlineBanner.
  ///
  /// In uz, this message translates to:
  /// **'Demo rejimi: Supabase kalitlarisiz ishga tushdi, maʼlumotlar saqlanmaydi. Ilovani “make run” bilan oching.'**
  String get offlineBanner;

  /// No description provided for @membersCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta aʼzo'**
  String membersCount(int count);

  /// No description provided for @filterAll.
  ///
  /// In uz, this message translates to:
  /// **'Hammasi'**
  String get filterAll;

  /// No description provided for @filterVipActive.
  ///
  /// In uz, this message translates to:
  /// **'VIP faol'**
  String get filterVipActive;

  /// No description provided for @filterExpiring.
  ///
  /// In uz, this message translates to:
  /// **'Tugayapti'**
  String get filterExpiring;

  /// No description provided for @filterExpired.
  ///
  /// In uz, this message translates to:
  /// **'Tugagan'**
  String get filterExpired;

  /// No description provided for @filterDaily.
  ///
  /// In uz, this message translates to:
  /// **'Kunlik'**
  String get filterDaily;

  /// No description provided for @membersSearchHint.
  ///
  /// In uz, this message translates to:
  /// **'Ism yoki telefon'**
  String get membersSearchHint;

  /// No description provided for @membersEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Hali aʼzo yoʻq. Birinchisini qoʻshing.'**
  String get membersEmpty;

  /// No description provided for @membersNoMatch.
  ///
  /// In uz, this message translates to:
  /// **'Bu filtr boʻyicha hech kim topilmadi.'**
  String get membersNoMatch;

  /// No description provided for @colMember.
  ///
  /// In uz, this message translates to:
  /// **'Aʼzo'**
  String get colMember;

  /// No description provided for @colPlan.
  ///
  /// In uz, this message translates to:
  /// **'Tarif'**
  String get colPlan;

  /// No description provided for @colStatus.
  ///
  /// In uz, this message translates to:
  /// **'Holat'**
  String get colStatus;

  /// No description provided for @colEnds.
  ///
  /// In uz, this message translates to:
  /// **'Tugash sanasi'**
  String get colEnds;

  /// No description provided for @colLastVisit.
  ///
  /// In uz, this message translates to:
  /// **'Oxirgi kirish'**
  String get colLastVisit;

  /// No description provided for @neverVisited.
  ///
  /// In uz, this message translates to:
  /// **'Hali kelmagan'**
  String get neverVisited;

  /// No description provided for @todayAt.
  ///
  /// In uz, this message translates to:
  /// **'Bugun, {time}'**
  String todayAt(String time);

  /// No description provided for @yesterdayAt.
  ///
  /// In uz, this message translates to:
  /// **'Kecha, {time}'**
  String yesterdayAt(String time);

  /// No description provided for @statusActive.
  ///
  /// In uz, this message translates to:
  /// **'Faol'**
  String get statusActive;

  /// No description provided for @statusExpired.
  ///
  /// In uz, this message translates to:
  /// **'Tugagan'**
  String get statusExpired;

  /// No description provided for @statusDaily.
  ///
  /// In uz, this message translates to:
  /// **'Kunlik'**
  String get statusDaily;

  /// No description provided for @selectMemberHint.
  ///
  /// In uz, this message translates to:
  /// **'Aʼzoni tanlang'**
  String get selectMemberHint;

  /// No description provided for @sectionSubscription.
  ///
  /// In uz, this message translates to:
  /// **'Obuna'**
  String get sectionSubscription;

  /// No description provided for @sectionVisits.
  ///
  /// In uz, this message translates to:
  /// **'Kirishlar tarixi'**
  String get sectionVisits;

  /// No description provided for @sectionPayments.
  ///
  /// In uz, this message translates to:
  /// **'Toʻlovlar'**
  String get sectionPayments;

  /// No description provided for @noVisits.
  ///
  /// In uz, this message translates to:
  /// **'Hali kirish yoʻq.'**
  String get noVisits;

  /// No description provided for @noPayments.
  ///
  /// In uz, this message translates to:
  /// **'Toʻlovlar yoʻq.'**
  String get noPayments;

  /// No description provided for @noVipYet.
  ///
  /// In uz, this message translates to:
  /// **'VIP olinmagan. Har kelganda kunlik toʻlaydi.'**
  String get noVipYet;

  /// No description provided for @actionSellVip.
  ///
  /// In uz, this message translates to:
  /// **'VIP sotish'**
  String get actionSellVip;

  /// No description provided for @actionExtendVip.
  ///
  /// In uz, this message translates to:
  /// **'VIP uzaytirish'**
  String get actionExtendVip;

  /// No description provided for @actionCheckIn.
  ///
  /// In uz, this message translates to:
  /// **'Kirish yozish'**
  String get actionCheckIn;

  /// No description provided for @actionEdit.
  ///
  /// In uz, this message translates to:
  /// **'Tahrirlash'**
  String get actionEdit;

  /// No description provided for @editMemberTitle.
  ///
  /// In uz, this message translates to:
  /// **'Aʼzoni tahrirlash'**
  String get editMemberTitle;

  /// No description provided for @telegramLinked.
  ///
  /// In uz, this message translates to:
  /// **'Telegram ulangan'**
  String get telegramLinked;

  /// No description provided for @telegramNotLinked.
  ///
  /// In uz, this message translates to:
  /// **'Telegram ulanmagan'**
  String get telegramNotLinked;

  /// No description provided for @purposeDailyPass.
  ///
  /// In uz, this message translates to:
  /// **'Kunlik kirish'**
  String get purposeDailyPass;

  /// No description provided for @purposeVipNew.
  ///
  /// In uz, this message translates to:
  /// **'VIP · yangi'**
  String get purposeVipNew;

  /// No description provided for @purposeVipRenewal.
  ///
  /// In uz, this message translates to:
  /// **'VIP · uzaytirish'**
  String get purposeVipRenewal;

  /// No description provided for @vipSold.
  ///
  /// In uz, this message translates to:
  /// **'VIP sotildi: {date} gacha'**
  String vipSold(String date);

  /// No description provided for @memberUpdated.
  ///
  /// In uz, this message translates to:
  /// **'Saqlandi'**
  String get memberUpdated;

  /// No description provided for @permCheckIn.
  ///
  /// In uz, this message translates to:
  /// **'Check-in qilish (QR va qidiruv)'**
  String get permCheckIn;

  /// No description provided for @permKiosk.
  ///
  /// In uz, this message translates to:
  /// **'Kiosk rejimi'**
  String get permKiosk;

  /// No description provided for @permDailyPass.
  ///
  /// In uz, this message translates to:
  /// **'Kunlik toʻlov qabul qilish'**
  String get permDailyPass;

  /// No description provided for @permMembersEdit.
  ///
  /// In uz, this message translates to:
  /// **'Aʼzo qoʻshish va tahrirlash'**
  String get permMembersEdit;

  /// No description provided for @permVipSell.
  ///
  /// In uz, this message translates to:
  /// **'VIP sotish va uzaytirish'**
  String get permVipSell;

  /// No description provided for @permPaymentCancel.
  ///
  /// In uz, this message translates to:
  /// **'Toʻlovni bekor qilish'**
  String get permPaymentCancel;

  /// No description provided for @permReportsView.
  ///
  /// In uz, this message translates to:
  /// **'Dashboard va daromadni koʻrish'**
  String get permReportsView;

  /// No description provided for @permSettingsEdit.
  ///
  /// In uz, this message translates to:
  /// **'Ish jadvali va tariflarni oʻzgartirish'**
  String get permSettingsEdit;

  /// No description provided for @adminsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Adminlar va ruxsatlar'**
  String get adminsTitle;

  /// No description provided for @addAdmin.
  ///
  /// In uz, this message translates to:
  /// **'Admin qoʻshish'**
  String get addAdmin;

  /// No description provided for @adminAllPermissions.
  ///
  /// In uz, this message translates to:
  /// **'Barcha ruxsatlar · oʻchirib boʻlmaydi'**
  String get adminAllPermissions;

  /// No description provided for @adminYou.
  ///
  /// In uz, this message translates to:
  /// **'Siz'**
  String get adminYou;

  /// No description provided for @setPassword.
  ///
  /// In uz, this message translates to:
  /// **'Parolni almashtirish'**
  String get setPassword;

  /// No description provided for @deleteAdmin.
  ///
  /// In uz, this message translates to:
  /// **'Adminni oʻchirish'**
  String get deleteAdmin;

  /// No description provided for @deleteAdminConfirm.
  ///
  /// In uz, this message translates to:
  /// **'{name} endi ilovaga kira olmaydi. Oʻchirilsinmi?'**
  String deleteAdminConfirm(String name);

  /// No description provided for @delete.
  ///
  /// In uz, this message translates to:
  /// **'Oʻchirish'**
  String get delete;

  /// No description provided for @newPasswordLabel.
  ///
  /// In uz, this message translates to:
  /// **'Parol (kamida 6 belgi)'**
  String get newPasswordLabel;

  /// No description provided for @passwordChanged.
  ///
  /// In uz, this message translates to:
  /// **'Parol almashtirildi'**
  String get passwordChanged;

  /// No description provided for @adminCreated.
  ///
  /// In uz, this message translates to:
  /// **'Admin qoʻshildi. Unga email va parolni bering.'**
  String get adminCreated;

  /// No description provided for @permissionsLabel.
  ///
  /// In uz, this message translates to:
  /// **'Ruxsatlar'**
  String get permissionsLabel;

  /// No description provided for @generatePassword.
  ///
  /// In uz, this message translates to:
  /// **'Parol yaratish'**
  String get generatePassword;

  /// No description provided for @validationEmailInvalid.
  ///
  /// In uz, this message translates to:
  /// **'Email notoʻgʻri.'**
  String get validationEmailInvalid;

  /// No description provided for @validationPasswordShort.
  ///
  /// In uz, this message translates to:
  /// **'Parol kamida 6 belgidan iborat boʻlsin.'**
  String get validationPasswordShort;

  /// No description provided for @validationEmailTaken.
  ///
  /// In uz, this message translates to:
  /// **'Bu email allaqachon band.'**
  String get validationEmailTaken;

  /// No description provided for @adminsHint.
  ///
  /// In uz, this message translates to:
  /// **'Har bir admin faqat yoqilgan ishni qila oladi. Oʻzgarish darhol saqlanadi.'**
  String get adminsHint;

  /// No description provided for @dashboardTitle.
  ///
  /// In uz, this message translates to:
  /// **'Bugungi holat'**
  String get dashboardTitle;

  /// No description provided for @kpiVisitsToday.
  ///
  /// In uz, this message translates to:
  /// **'Bugun kirganlar'**
  String get kpiVisitsToday;

  /// No description provided for @kpiVisitsBreakdown.
  ///
  /// In uz, this message translates to:
  /// **'Obuna {vip} · Kunlik {daily}'**
  String kpiVisitsBreakdown(int vip, int daily);

  /// No description provided for @kpiActiveVip.
  ///
  /// In uz, this message translates to:
  /// **'Faol VIP aʼzolar'**
  String get kpiActiveVip;

  /// No description provided for @kpiMembersTotal.
  ///
  /// In uz, this message translates to:
  /// **'Jami aʼzolar: {count}'**
  String kpiMembersTotal(int count);

  /// No description provided for @kpiExpiring.
  ///
  /// In uz, this message translates to:
  /// **'3 kun ichida tugaydi'**
  String get kpiExpiring;

  /// No description provided for @kpiExpiringHint.
  ///
  /// In uz, this message translates to:
  /// **'Uzaytirishni taklif qiling'**
  String get kpiExpiringHint;

  /// No description provided for @kpiRevenueToday.
  ///
  /// In uz, this message translates to:
  /// **'Bugungi tushum'**
  String get kpiRevenueToday;

  /// No description provided for @kpiRevenueBreakdown.
  ///
  /// In uz, this message translates to:
  /// **'Kunlik {daily} · VIP {vip}'**
  String kpiRevenueBreakdown(String daily, String vip);

  /// No description provided for @chartTitle.
  ///
  /// In uz, this message translates to:
  /// **'Kirishlar · oxirgi 7 kun'**
  String get chartTitle;

  /// No description provided for @chartTodayPartial.
  ///
  /// In uz, this message translates to:
  /// **'Bugungi ustun ochroq: kun hali tugamagan.'**
  String get chartTodayPartial;

  /// No description provided for @chartClosed.
  ///
  /// In uz, this message translates to:
  /// **'dam'**
  String get chartClosed;

  /// No description provided for @expiringTitle.
  ///
  /// In uz, this message translates to:
  /// **'Tugayotgan obunalar'**
  String get expiringTitle;

  /// No description provided for @expiringEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Yaqin 3 kunda tugaydigan obuna yoʻq.'**
  String get expiringEmpty;

  /// No description provided for @paymentsTodayTitle.
  ///
  /// In uz, this message translates to:
  /// **'Bugungi toʻlovlar'**
  String get paymentsTodayTitle;

  /// No description provided for @paymentsCount.
  ///
  /// In uz, this message translates to:
  /// **'Jami · {count} ta toʻlov'**
  String paymentsCount(int count);

  /// No description provided for @refresh.
  ///
  /// In uz, this message translates to:
  /// **'Yangilash'**
  String get refresh;

  /// No description provided for @planMonthly.
  ///
  /// In uz, this message translates to:
  /// **'Oylik'**
  String get planMonthly;

  /// No description provided for @kindMonthly.
  ///
  /// In uz, this message translates to:
  /// **'Oylik'**
  String get kindMonthly;

  /// No description provided for @kindTrial.
  ///
  /// In uz, this message translates to:
  /// **'Bepul'**
  String get kindTrial;

  /// No description provided for @kindSubscription.
  ///
  /// In uz, this message translates to:
  /// **'Obuna'**
  String get kindSubscription;

  /// No description provided for @planMonthlyTitle.
  ///
  /// In uz, this message translates to:
  /// **'1 oy, kirishlar soni bilan'**
  String get planMonthlyTitle;

  /// No description provided for @planMonthlyHint.
  ///
  /// In uz, this message translates to:
  /// **'{count} marta · {price}'**
  String planMonthlyHint(int count, String price);

  /// No description provided for @genderLabel.
  ///
  /// In uz, this message translates to:
  /// **'Jinsi · narx shunga qarab qoʻyiladi'**
  String get genderLabel;

  /// No description provided for @genderMale.
  ///
  /// In uz, this message translates to:
  /// **'Erkak'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In uz, this message translates to:
  /// **'Ayol'**
  String get genderFemale;

  /// No description provided for @pricesMale.
  ///
  /// In uz, this message translates to:
  /// **'Erkaklar'**
  String get pricesMale;

  /// No description provided for @pricesFemale.
  ///
  /// In uz, this message translates to:
  /// **'Ayollar'**
  String get pricesFemale;

  /// No description provided for @visitsPerPeriodLabel.
  ///
  /// In uz, this message translates to:
  /// **'Kirishlar soni (muddat ichida)'**
  String get visitsPerPeriodLabel;

  /// No description provided for @visitsUnit.
  ///
  /// In uz, this message translates to:
  /// **'marta'**
  String get visitsUnit;

  /// No description provided for @visitsPerPeriodHint.
  ///
  /// In uz, this message translates to:
  /// **'Kun ora kelish ≈ 13 marta. Tugasa, muddat oxirini kutmay yana toʻlaydi.'**
  String get visitsPerPeriodHint;

  /// No description provided for @firstVisitFreeTitle.
  ///
  /// In uz, this message translates to:
  /// **'Birinchi kirish bepul'**
  String get firstVisitFreeTitle;

  /// No description provided for @firstVisitFreeBody.
  ///
  /// In uz, this message translates to:
  /// **'Yangi aʼzo bir marta tekin kiradi. Har bir aʼzoga (ID boʻyicha) faqat bir marta.'**
  String get firstVisitFreeBody;

  /// No description provided for @planTrial.
  ///
  /// In uz, this message translates to:
  /// **'Birinchi kirish'**
  String get planTrial;

  /// No description provided for @planTrialHint.
  ///
  /// In uz, this message translates to:
  /// **'Bepul, bir marta'**
  String get planTrialHint;

  /// No description provided for @free.
  ///
  /// In uz, this message translates to:
  /// **'Bepul'**
  String get free;

  /// No description provided for @actionFreeEntry.
  ///
  /// In uz, this message translates to:
  /// **'Bepul kiritish'**
  String get actionFreeEntry;

  /// No description provided for @resultTrial.
  ///
  /// In uz, this message translates to:
  /// **'Birinchi kirish · bepul'**
  String get resultTrial;

  /// No description provided for @firstVisitFreeNote.
  ///
  /// In uz, this message translates to:
  /// **'Tarifi yoʻq va zalga hali kelmagan. Birinchi kirish tekin, faqat bir marta.'**
  String get firstVisitFreeNote;

  /// No description provided for @resultVisitsUsedUp.
  ///
  /// In uz, this message translates to:
  /// **'Kirishlar tugadi'**
  String get resultVisitsUsedUp;

  /// No description provided for @titleVisitsUsedUp.
  ///
  /// In uz, this message translates to:
  /// **'{limit} / {limit} · kirish yozilmadi'**
  String titleVisitsUsedUp(int limit);

  /// No description provided for @visitsUsedUpBody.
  ///
  /// In uz, this message translates to:
  /// **'{limit} ta kirishning hammasi ishlatildi ({until} gacha edi). Davom etish uchun yana toʻlaydi.'**
  String visitsUsedUpBody(int limit, String until);

  /// No description provided for @actionRenewPlan.
  ///
  /// In uz, this message translates to:
  /// **'{plan} uzaytirish · {price}'**
  String actionRenewPlan(String plan, String price);

  /// No description provided for @actionSellPlan.
  ///
  /// In uz, this message translates to:
  /// **'{plan} sotish · {price}'**
  String actionSellPlan(String plan, String price);

  /// No description provided for @sellPlanTitle.
  ///
  /// In uz, this message translates to:
  /// **'{plan} · {days} kun'**
  String sellPlanTitle(String plan, int days);

  /// No description provided for @fieldVisits.
  ///
  /// In uz, this message translates to:
  /// **'Kirishlar'**
  String get fieldVisits;

  /// No description provided for @visitsProgress.
  ///
  /// In uz, this message translates to:
  /// **'{used} / {limit} · {left} ta qoldi'**
  String visitsProgress(int used, int limit, int left);

  /// No description provided for @resultPlanActive.
  ///
  /// In uz, this message translates to:
  /// **'{plan} faol'**
  String resultPlanActive(String plan);

  /// No description provided for @resultPlanExpiring.
  ///
  /// In uz, this message translates to:
  /// **'{plan} tugayapti'**
  String resultPlanExpiring(String plan);

  /// No description provided for @resultPlanExpired.
  ///
  /// In uz, this message translates to:
  /// **'{plan} tugagan'**
  String resultPlanExpired(String plan);

  /// No description provided for @titleVisitsLeftRecorded.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta kirish qoldi · kirish yozildi'**
  String titleVisitsLeftRecorded(int count);

  /// No description provided for @chipVisitsUsedUp.
  ///
  /// In uz, this message translates to:
  /// **'Kirishlar tugagan'**
  String get chipVisitsUsedUp;

  /// No description provided for @chipPlanLeft.
  ///
  /// In uz, this message translates to:
  /// **'{plan} · {left}'**
  String chipPlanLeft(String plan, String left);

  /// No description provided for @visitsLeftShort.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta kirish'**
  String visitsLeftShort(int count);

  /// No description provided for @kioskDeniedVisitsUsedUp.
  ///
  /// In uz, this message translates to:
  /// **'Oylik kirishlaringiz tugadi.'**
  String get kioskDeniedVisitsUsedUp;

  /// No description provided for @memberNumber.
  ///
  /// In uz, this message translates to:
  /// **'№ {number}'**
  String memberNumber(int number);

  /// No description provided for @memberNumberLabel.
  ///
  /// In uz, this message translates to:
  /// **'Aʼzo raqami'**
  String get memberNumberLabel;

  /// No description provided for @validationGenderRequired.
  ///
  /// In uz, this message translates to:
  /// **'Jinsini tanlang'**
  String get validationGenderRequired;

  /// No description provided for @validationVisitsInvalid.
  ///
  /// In uz, this message translates to:
  /// **'Kirishlar soni kamida 1 boʻlsin'**
  String get validationVisitsInvalid;

  /// No description provided for @errorFirstVisitUsed.
  ///
  /// In uz, this message translates to:
  /// **'Bepul birinchi kirish bu aʼzo uchun ishlatilgan'**
  String get errorFirstVisitUsed;

  /// No description provided for @pricesSuperOnly.
  ///
  /// In uz, this message translates to:
  /// **'Narxlarni faqat super admin oʻzgartira oladi'**
  String get pricesSuperOnly;

  /// No description provided for @purposeMonthlyNew.
  ///
  /// In uz, this message translates to:
  /// **'Oylik · yangi'**
  String get purposeMonthlyNew;

  /// No description provided for @purposeMonthlyRenewal.
  ///
  /// In uz, this message translates to:
  /// **'Oylik · uzaytirish'**
  String get purposeMonthlyRenewal;

  /// No description provided for @payAndEnter.
  ///
  /// In uz, this message translates to:
  /// **'Toʻlash va kiritish'**
  String get payAndEnter;

  /// No description provided for @entryRecordedShort.
  ///
  /// In uz, this message translates to:
  /// **'Kirish yozildi'**
  String get entryRecordedShort;

  /// No description provided for @planNone.
  ///
  /// In uz, this message translates to:
  /// **'Tarifsiz · har kelganda toʻlaydi'**
  String get planNone;

  /// No description provided for @validationMemberExists.
  ///
  /// In uz, this message translates to:
  /// **'Bu raqam bilan aʼzo bor: {name} (№ {number})'**
  String validationMemberExists(String name, int number);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ru':
      return AppLocalizationsRu();
    case 'uz':
      return AppLocalizationsUz();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
