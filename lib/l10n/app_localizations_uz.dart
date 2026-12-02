// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class AppLocalizationsUz extends AppLocalizations {
  AppLocalizationsUz([String locale = 'uz']) : super(locale);

  @override
  String get appTitle => 'Pro Gym';

  @override
  String get languageName => 'Oʻzbekcha';

  @override
  String get navCheckIn => 'Check-in';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navMembers => 'Aʼzolar';

  @override
  String get navSchedule => 'Sozlamalar';

  @override
  String get navScheduleShort => 'Sozlamalar';

  @override
  String get navAdmins => 'Adminlar';

  @override
  String get roleSuperAdmin => 'Super admin';

  @override
  String get ownerName => 'Zal egasi';

  @override
  String get comingSoonTitle => 'Bu boʻlim tez orada';

  @override
  String get comingSoonBody =>
      'Maketdagi koʻrinishda keyingi bosqichda yoziladi.';

  @override
  String get close => 'Yopish';

  @override
  String get later => 'Keyinroq';

  @override
  String get back => 'Orqaga';

  @override
  String get retry => 'Qayta urinish';

  @override
  String get optional => '(ixtiyoriy)';

  @override
  String get guest => 'Mehmon';

  @override
  String get errorGeneric => 'Nimadir xato ketdi. Qayta urinib koʻring.';

  @override
  String money(String amount) {
    return '$amount soʻm';
  }

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kun qoldi',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kun',
    );
    return '$_temp0';
  }

  @override
  String gymOpenUntil(String hours) {
    return 'Ochiq · $hours';
  }

  @override
  String get gymClosedNow => 'Hozir yopiq';

  @override
  String get scanTitle => 'QR skanerlash';

  @override
  String get cameraActive => 'Kamera faol';

  @override
  String get scanHint =>
      'Aʼzo QR kodini kameraga koʻrsating, kirish oʻzi yoziladi';

  @override
  String get cameraUnavailable =>
      'Kamera ishlamayapti. Ruxsat berilganini tekshiring yoki qidiruvdan foydalaning.';

  @override
  String get switchCamera => 'Kamerani almashtirish (old / orqa)';

  @override
  String get searchLabel => 'Ism yoki telefon raqam boʻyicha qidirish';

  @override
  String get searchHint => 'Jasur yoki 90 123';

  @override
  String get clearSearch => 'Qidiruvni tozalash';

  @override
  String get searchTooShort => 'Kamida 2 ta harf yoki raqam yozing.';

  @override
  String get searchNoResults =>
      'Hech kim topilmadi. Ismni yoki raqamni tekshiring.';

  @override
  String get actionArrived => 'Keldi';

  @override
  String get actionView => 'Koʻrish';

  @override
  String get actionPay => 'Toʻlov';

  @override
  String get sellDailyPass => 'Kunlik kirish sotish';

  @override
  String get openKiosk => 'Kiosk rejimini yoqish';

  @override
  String get todayTitle => 'Bugun kirganlar';

  @override
  String get todayTotal => 'Jami';

  @override
  String get kindVip => 'VIP';

  @override
  String get kindDaily => 'Kunlik';

  @override
  String get todayEmpty => 'Bugun hali hech kim kirmagan.';

  @override
  String get repeatEntry => 'qayta';

  @override
  String get methodQr => 'QR';

  @override
  String get methodSearch => 'Qidiruv';

  @override
  String get methodKiosk => 'Kiosk';

  @override
  String get methodGymQr => 'Zal QR';

  @override
  String get chipVipExpired => 'VIP tugagan';

  @override
  String get chipCheckedIn => 'Bugun kirgan';

  @override
  String get chipDaily => 'Kunlik';

  @override
  String get chipClosed => 'Zal yopiq';

  @override
  String get chipDayNotAllowed => 'Bugun mumkin emas';

  @override
  String get resultVipActive => 'VIP faol';

  @override
  String get resultVipExpiring => 'VIP tugayapti';

  @override
  String get resultVipExpired => 'Obuna tugagan';

  @override
  String get resultAlreadyIn => 'Takroriy kirish';

  @override
  String get resultDaily => 'Kunlik kirish';

  @override
  String get resultClosed => 'Zal yopiq';

  @override
  String get resultDayNotAllowed => 'Ruxsat yoʻq';

  @override
  String get resultUnknown => 'Topilmadi';

  @override
  String get resultAdmitted => 'Kiritildi';

  @override
  String titleEntryRecorded(String time) {
    return 'Kirish yozildi · $time';
  }

  @override
  String titleExpiringRecorded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kun qoldi · kirish yozildi',
    );
    return '$_temp0';
  }

  @override
  String get titleNotRecorded => 'Kirish yozilmadi';

  @override
  String titleAlreadyIn(String time) {
    return 'Bugun $time da kirgan';
  }

  @override
  String get titleTakePayment => 'Toʻlovni qabul qiling';

  @override
  String get titleClosed => 'Hozir ish vaqti emas';

  @override
  String get titleDayNotAllowed => 'Bu tarif bugun amal qilmaydi';

  @override
  String get titleUnknownQr => 'QR kod tanilmadi';

  @override
  String get fieldPlan => 'Tarif';

  @override
  String get fieldPeriod => 'Muddat';

  @override
  String get fieldLeft => 'Qolgan';

  @override
  String get fieldMethod => 'Usul';

  @override
  String get fieldEnded => 'Tugagan';

  @override
  String get fieldFirstVisit => 'Bugungi kirish';

  @override
  String get planVipMonth => 'VIP · 1 oy';

  @override
  String get planDaily => 'Kunlik';

  @override
  String daysUsed(int total, int used) {
    return '$total kundan $used kuni oʻtdi';
  }

  @override
  String get autoCloseHint => 'Oyna bir necha soniyada oʻzi yopiladi';

  @override
  String get expiringHint => 'Mijozga uzaytirishni taklif qiling';

  @override
  String get expiredChoose => 'Kiritish uchun toʻlov turini tanlang:';

  @override
  String get alreadyInBody =>
      'VIP kuniga 1 marta hisoblanadi. Mijoz chiqib qaytgan boʻlsa, qayta kiritishingiz mumkin, bu yangi kirish sifatida sanalmaydi.';

  @override
  String closedBodyHours(String hours) {
    return 'Bugungi ish vaqti: $hours.';
  }

  @override
  String get closedBodyDayOff => 'Bugun dam olish kuni.';

  @override
  String get closedVipHint =>
      'VIP aʼzoni ish vaqtidan tashqari kiritish mumkin.';

  @override
  String get dayNotAllowedBody =>
      'Aʼzoning tarifi bu hafta kuniga tegishli emas.';

  @override
  String get unknownQrBody =>
      'QR eskirgan yoki yaroqsiz boʻlishi mumkin. Aʼzoni ism yoki telefon raqami orqali qidiring.';

  @override
  String get entryCancelled => 'Kirish bekor qilindi';

  @override
  String actionRenewVip(String price) {
    return 'VIP uzaytirish · $price';
  }

  @override
  String actionDailyToday(String price) {
    return 'Bugun kunlik · $price';
  }

  @override
  String get actionEnterAnyway => 'Baribir kiritish';

  @override
  String get actionCancelEntry => 'Kirishni bekor qilish';

  @override
  String get actionSearchInstead => 'Qidiruv orqali topish';

  @override
  String get paymentMethod => 'Toʻlov usuli';

  @override
  String get payCash => 'Naqd';

  @override
  String get payCard => 'Karta';

  @override
  String get payClick => 'Click';

  @override
  String get payPayme => 'Payme';

  @override
  String get fieldName => 'Ism';

  @override
  String get fieldPhone => 'Telefon';

  @override
  String get saveMember => 'Keyingi safar tez topish uchun saqlash';

  @override
  String get total => 'Jami';

  @override
  String get confirmDaily => 'Toʻlov olindi · Kiritish';

  @override
  String get confirmRenew => 'Toʻlov olindi · Uzaytirish';

  @override
  String get renewTitle => 'Obuna sotish';

  @override
  String get validationNameRequired => 'Saqlash uchun ismni kiriting';

  @override
  String get validationPhoneInvalid => 'Telefon raqam notoʻgʻri';

  @override
  String get kioskMode => 'Kiosk rejimi';

  @override
  String get kioskWelcome => 'Xush kelibsiz!';

  @override
  String get kioskPrompt => 'Aʼzo raqamingizni kiriting';

  @override
  String get kioskIdleHint =>
      'Raqamingiz QR kartangizda va Telegram botda yozilgan.';

  @override
  String get kioskItsMe => 'Bu men — kirish';

  @override
  String get kioskNotMe => 'Men emas';

  @override
  String get kioskChooseName =>
      'Bu raqam bilan bir nechta aʼzo bor. Ismingizni tanlang:';

  @override
  String get kioskNotFound => 'Bu raqam bilan aʼzo topilmadi';

  @override
  String get kioskAskAdmin => 'Iltimos, administratorga murojaat qiling.';

  @override
  String get kioskRetry => 'Qaytadan kiritish';

  @override
  String kioskEntryRecorded(String time) {
    return 'Kirish yozildi · $time';
  }

  @override
  String kioskGoodWorkout(String name) {
    return 'Yaxshi mashgʻulot, $name!';
  }

  @override
  String get kioskNext => 'Keyingi aʼzo';

  @override
  String get kioskClear => 'Tozalash';

  @override
  String get kioskBackspace => 'Oxirgi raqamni oʻchirish';

  @override
  String get kioskOrQr => 'yoki QR kodingizni planshet kamerasiga koʻrsating';

  @override
  String get kioskExit => 'Admin rejimiga qaytish';

  @override
  String get kioskPinTitle => 'Admin PIN kodi';

  @override
  String get kioskPinHint => 'Hozircha PIN: 0000';

  @override
  String get kioskPinWrong => 'PIN notoʻgʻri';

  @override
  String get kioskPinConfirm => 'Chiqish';

  @override
  String get kioskDeniedExpired => 'Obunangiz tugagan.';

  @override
  String get kioskDeniedAlreadyIn => 'Bugun allaqachon kirgansiz.';

  @override
  String get kioskDeniedDaily => 'Kunlik toʻlov kerak.';

  @override
  String get kioskDeniedClosed => 'Zal hozir yopiq.';

  @override
  String get kioskDeniedDay => 'Tarifingiz bugun amal qilmaydi.';

  @override
  String get kioskEnteredDigits => 'Kiritilgan raqamlar';

  @override
  String get kioskKeypad => 'Raqam klaviaturasi';

  @override
  String get newMember => 'Yangi aʼzo';

  @override
  String get newMemberTitle => 'Yangi aʼzo qoʻshish';

  @override
  String planDailyHint(String price) {
    return 'Har kelganda $price';
  }

  @override
  String planVipHint(int days, String price) {
    return '$days kun · $price';
  }

  @override
  String get memberSave => 'Saqlash';

  @override
  String get memberSaveAndPay => 'Toʻlov olindi · Saqlash';

  @override
  String get memberAdded => 'Aʼzo qoʻshildi';

  @override
  String get memberQrTitle => 'Aʼzo QR kodi';

  @override
  String get memberQrHint =>
      'Bu QR kodni aʼzoga bering: telefoniga rasmga olsin yoki chop eting.';

  @override
  String memberCode(String code) {
    return 'ID: $code';
  }

  @override
  String get actionCheckInNow => 'Hozir kiritish';

  @override
  String get actionShowQr => 'QR kod';

  @override
  String actionBuyVip(String price) {
    return 'VIP sotish · $price';
  }

  @override
  String get actionSendQr => 'QR ni yuborish';

  @override
  String qrShareText(String name) {
    return '$name, bu sizning Pro Gym QR kodingiz. Zalga kirishda koʻrsating.';
  }

  @override
  String qrShareBotLine(String link) {
    return 'QR kodni istalgan vaqtda olish va VIP eslatmalari uchun Telegram bot: $link';
  }

  @override
  String get qrShareFailed => 'Yuborib boʻlmadi. Qayta urinib koʻring.';

  @override
  String telegramBotHint(String bot) {
    return 'Yoki aʼzo Telegramda $bot botiga telefon raqamini yuborsin: QR oʻzi keladi.';
  }

  @override
  String get roleAdmin => 'Admin';

  @override
  String get signOut => 'Chiqish';

  @override
  String get loginTitle => 'Kirish';

  @override
  String get loginSubtitle => 'Admin akkauntingiz bilan kiring';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Parol';

  @override
  String get showPassword => 'Parolni koʻrsatish';

  @override
  String get loginButton => 'Kirish';

  @override
  String get loginInvalid => 'Email yoki parol notoʻgʻri.';

  @override
  String get loginNotAdmin =>
      'Bu akkaunt admin emas. Super admin sizni adminlar roʻyxatiga qoʻshishi kerak.';

  @override
  String get loginSchemaMissing =>
      'Baza sozlanmagan: supabase/schema.sql ni SQL Editorda ishga tushiring.';

  @override
  String get loginNetwork =>
      'Serverga ulanib boʻlmadi. Internetni tekshirib, qayta urinib koʻring.';

  @override
  String get settingsTitle => 'Sozlamalar';

  @override
  String get settingsReadOnly =>
      'Sozlamalarni faqat ruxsati bor admin oʻzgartira oladi.';

  @override
  String get saveChanges => 'Saqlash';

  @override
  String get savedToast => 'Saqlandi';

  @override
  String get sectionSchedule => 'Haftalik ish jadvali';

  @override
  String openDaysCount(int count) {
    return 'Haftada $count kun ochiq';
  }

  @override
  String get dayOff => 'Dam olish kuni';

  @override
  String get opensAt => 'Ochilish';

  @override
  String get closesAt => 'Yopilish';

  @override
  String get scheduleHint =>
      'Yopiq vaqtda check-in qilinmaydi, kioskda “Zal yopiq” chiqadi.';

  @override
  String get sectionSpecialDays => 'Maxsus kunlar';

  @override
  String get specialDaysHint =>
      'Bayram yoki qisqa kunlar. Haftalik jadvaldan ustun turadi.';

  @override
  String get noSpecialDays => 'Maxsus kunlar yoʻq.';

  @override
  String get addDay => 'Kun qoʻshish';

  @override
  String get dateLabel => 'Sana';

  @override
  String get noteLabel => 'Izoh';

  @override
  String get specialClosed => 'Yopiq';

  @override
  String get specialShort => 'Qisqa kun';

  @override
  String get specialClosedAllDay => 'Kun boʻyi yopiq';

  @override
  String get removeDay => 'Oʻchirish';

  @override
  String get cancel => 'Bekor qilish';

  @override
  String get add => 'Qoʻshish';

  @override
  String get sectionPlans => 'Tariflar';

  @override
  String get planDailyTitle => 'Bir martalik kirish';

  @override
  String get planVipTitle => '1 oylik obuna';

  @override
  String get priceLabel => 'Narx';

  @override
  String get durationLabel => 'Muddat';

  @override
  String get daysUnit => 'kun';

  @override
  String get visitsPerDayLabel => 'Kuniga kirish';

  @override
  String get visitsOnce => '1 marta';

  @override
  String get visitsUnlimited => 'Cheksiz';

  @override
  String get allowedDaysLabel => 'Qaysi kunlari kelishi mumkin';

  @override
  String get sectionAccount => 'Hisob';

  @override
  String get languageLabel => 'Til';

  @override
  String get validationHoursInvalid =>
      'Yopilish vaqti ochilishdan keyin boʻlishi kerak.';

  @override
  String get validationPriceInvalid => 'Narxni toʻgʻri kiriting.';

  @override
  String get validationDurationInvalid => 'Muddatni kiriting (kamida 1 kun).';

  @override
  String get validationWeekdaysEmpty => 'Kamida bitta kunni tanlang.';

  @override
  String get offlineBanner =>
      'Demo rejimi: Supabase kalitlarisiz ishga tushdi, maʼlumotlar saqlanmaydi. Ilovani “make run” bilan oching.';

  @override
  String membersCount(int count) {
    return '$count ta aʼzo';
  }

  @override
  String get filterAll => 'Hammasi';

  @override
  String get filterVipActive => 'VIP faol';

  @override
  String get filterExpiring => 'Tugayapti';

  @override
  String get filterExpired => 'Tugagan';

  @override
  String get filterDaily => 'Kunlik';

  @override
  String get membersSearchHint => 'Ism yoki telefon';

  @override
  String get membersEmpty => 'Hali aʼzo yoʻq. Birinchisini qoʻshing.';

  @override
  String get membersNoMatch => 'Bu filtr boʻyicha hech kim topilmadi.';

  @override
  String get colMember => 'Aʼzo';

  @override
  String get colPlan => 'Tarif';

  @override
  String get colStatus => 'Holat';

  @override
  String get colEnds => 'Tugash sanasi';

  @override
  String get colLastVisit => 'Oxirgi kirish';

  @override
  String get neverVisited => 'Hali kelmagan';

  @override
  String todayAt(String time) {
    return 'Bugun, $time';
  }

  @override
  String yesterdayAt(String time) {
    return 'Kecha, $time';
  }

  @override
  String get statusActive => 'Faol';

  @override
  String get statusExpired => 'Tugagan';

  @override
  String get statusDaily => 'Kunlik';

  @override
  String get selectMemberHint => 'Aʼzoni tanlang';

  @override
  String get sectionSubscription => 'Obuna';

  @override
  String get sectionVisits => 'Kirishlar tarixi';

  @override
  String get sectionPayments => 'Toʻlovlar';

  @override
  String get noVisits => 'Hali kirish yoʻq.';

  @override
  String get noPayments => 'Toʻlovlar yoʻq.';

  @override
  String get noVipYet => 'VIP olinmagan. Har kelganda kunlik toʻlaydi.';

  @override
  String get actionSellVip => 'VIP sotish';

  @override
  String get actionExtendVip => 'VIP uzaytirish';

  @override
  String get actionCheckIn => 'Kirish yozish';

  @override
  String get actionEdit => 'Tahrirlash';

  @override
  String get editMemberTitle => 'Aʼzoni tahrirlash';

  @override
  String get telegramLinked => 'Telegram ulangan';

  @override
  String get telegramNotLinked => 'Telegram ulanmagan';

  @override
  String get purposeDailyPass => 'Kunlik kirish';

  @override
  String get purposeVipNew => 'VIP · yangi';

  @override
  String get purposeVipRenewal => 'VIP · uzaytirish';

  @override
  String vipSold(String date) {
    return 'VIP sotildi: $date gacha';
  }

  @override
  String get memberUpdated => 'Saqlandi';

  @override
  String get permCheckIn => 'Check-in qilish (QR va qidiruv)';

  @override
  String get permKiosk => 'Kiosk rejimi';

  @override
  String get permDailyPass => 'Kunlik toʻlov qabul qilish';

  @override
  String get permMembersEdit => 'Aʼzo qoʻshish va tahrirlash';

  @override
  String get permVipSell => 'VIP sotish va uzaytirish';

  @override
  String get permPaymentCancel => 'Toʻlovni bekor qilish';

  @override
  String get permReportsView => 'Dashboard va daromadni koʻrish';

  @override
  String get permSettingsEdit => 'Ish jadvali va tariflarni oʻzgartirish';

  @override
  String get adminsTitle => 'Adminlar va ruxsatlar';

  @override
  String get addAdmin => 'Admin qoʻshish';

  @override
  String get adminAllPermissions => 'Barcha ruxsatlar · oʻchirib boʻlmaydi';

  @override
  String get adminYou => 'Siz';

  @override
  String get setPassword => 'Parolni almashtirish';

  @override
  String get deleteAdmin => 'Adminni oʻchirish';

  @override
  String deleteAdminConfirm(String name) {
    return '$name endi ilovaga kira olmaydi. Oʻchirilsinmi?';
  }

  @override
  String get delete => 'Oʻchirish';

  @override
  String get newPasswordLabel => 'Parol (kamida 6 belgi)';

  @override
  String get passwordChanged => 'Parol almashtirildi';

  @override
  String get adminCreated => 'Admin qoʻshildi. Unga email va parolni bering.';

  @override
  String get permissionsLabel => 'Ruxsatlar';

  @override
  String get generatePassword => 'Parol yaratish';

  @override
  String get validationEmailInvalid => 'Email notoʻgʻri.';

  @override
  String get validationPasswordShort =>
      'Parol kamida 6 belgidan iborat boʻlsin.';

  @override
  String get validationEmailTaken => 'Bu email allaqachon band.';

  @override
  String get adminsHint =>
      'Har bir admin faqat yoqilgan ishni qila oladi. Oʻzgarish darhol saqlanadi.';

  @override
  String get dashboardTitle => 'Bugungi holat';

  @override
  String get kpiVisitsToday => 'Bugun kirganlar';

  @override
  String kpiVisitsBreakdown(int vip, int daily) {
    return 'Obuna $vip · Kunlik $daily';
  }

  @override
  String get kpiActiveVip => 'Faol VIP aʼzolar';

  @override
  String kpiMembersTotal(int count) {
    return 'Jami aʼzolar: $count';
  }

  @override
  String get kpiExpiring => '3 kun ichida tugaydi';

  @override
  String get kpiExpiringHint => 'Uzaytirishni taklif qiling';

  @override
  String get kpiRevenueToday => 'Bugungi tushum';

  @override
  String kpiRevenueBreakdown(String daily, String vip) {
    return 'Kunlik $daily · VIP $vip';
  }

  @override
  String get chartTitle => 'Kirishlar · oxirgi 7 kun';

  @override
  String get chartTodayPartial => 'Bugungi ustun ochroq: kun hali tugamagan.';

  @override
  String get chartClosed => 'dam';

  @override
  String get expiringTitle => 'Tugayotgan obunalar';

  @override
  String get expiringEmpty => 'Yaqin 3 kunda tugaydigan obuna yoʻq.';

  @override
  String get paymentsTodayTitle => 'Bugungi toʻlovlar';

  @override
  String paymentsCount(int count) {
    return 'Jami · $count ta toʻlov';
  }

  @override
  String get refresh => 'Yangilash';

  @override
  String get planMonthly => 'Oylik';

  @override
  String get kindMonthly => 'Oylik';

  @override
  String get kindTrial => 'Bepul';

  @override
  String get kindSubscription => 'Obuna';

  @override
  String get planMonthlyTitle => '1 oy, kirishlar soni bilan';

  @override
  String planMonthlyHint(int count, String price) {
    return '$count marta · $price';
  }

  @override
  String get genderLabel => 'Jinsi · narx shunga qarab qoʻyiladi';

  @override
  String get genderMale => 'Erkak';

  @override
  String get genderFemale => 'Ayol';

  @override
  String get pricesMale => 'Erkaklar';

  @override
  String get pricesFemale => 'Ayollar';

  @override
  String get visitsPerPeriodLabel => 'Kirishlar soni (muddat ichida)';

  @override
  String get visitsUnit => 'marta';

  @override
  String get visitsPerPeriodHint =>
      'Kun ora kelish ≈ 13 marta. Tugasa, muddat oxirini kutmay yana toʻlaydi.';

  @override
  String get firstVisitFreeTitle => 'Birinchi kirish bepul';

  @override
  String get firstVisitFreeBody =>
      'Yangi aʼzo bir marta tekin kiradi. Har bir aʼzoga (ID boʻyicha) faqat bir marta.';

  @override
  String get planTrial => 'Birinchi kirish';

  @override
  String get planTrialHint => 'Bepul, bir marta';

  @override
  String get free => 'Bepul';

  @override
  String get actionFreeEntry => 'Bepul kiritish';

  @override
  String get resultTrial => 'Birinchi kirish · bepul';

  @override
  String get firstVisitFreeNote =>
      'Tarifi yoʻq va zalga hali kelmagan. Birinchi kirish tekin, faqat bir marta.';

  @override
  String get resultVisitsUsedUp => 'Kirishlar tugadi';

  @override
  String titleVisitsUsedUp(int limit) {
    return '$limit / $limit · kirish yozilmadi';
  }

  @override
  String visitsUsedUpBody(int limit, String until) {
    return '$limit ta kirishning hammasi ishlatildi ($until gacha edi). Davom etish uchun yana toʻlaydi.';
  }

  @override
  String actionRenewPlan(String plan, String price) {
    return '$plan uzaytirish · $price';
  }

  @override
  String actionSellPlan(String plan, String price) {
    return '$plan sotish · $price';
  }

  @override
  String sellPlanTitle(String plan, int days) {
    return '$plan · $days kun';
  }

  @override
  String get fieldVisits => 'Kirishlar';

  @override
  String visitsProgress(int used, int limit, int left) {
    return '$used / $limit · $left ta qoldi';
  }

  @override
  String resultPlanActive(String plan) {
    return '$plan faol';
  }

  @override
  String resultPlanExpiring(String plan) {
    return '$plan tugayapti';
  }

  @override
  String resultPlanExpired(String plan) {
    return '$plan tugagan';
  }

  @override
  String titleVisitsLeftRecorded(int count) {
    return '$count ta kirish qoldi · kirish yozildi';
  }

  @override
  String get chipVisitsUsedUp => 'Kirishlar tugagan';

  @override
  String chipPlanLeft(String plan, String left) {
    return '$plan · $left';
  }

  @override
  String visitsLeftShort(int count) {
    return '$count ta kirish';
  }

  @override
  String get kioskDeniedVisitsUsedUp => 'Oylik kirishlaringiz tugadi.';

  @override
  String memberNumber(int number) {
    return '№ $number';
  }

  @override
  String get memberNumberLabel => 'Aʼzo raqami';

  @override
  String get validationGenderRequired => 'Jinsini tanlang';

  @override
  String get validationVisitsInvalid => 'Kirishlar soni kamida 1 boʻlsin';

  @override
  String get errorFirstVisitUsed =>
      'Bepul birinchi kirish bu aʼzo uchun ishlatilgan';

  @override
  String get pricesSuperOnly => 'Narxlarni faqat super admin oʻzgartira oladi';

  @override
  String get purposeMonthlyNew => 'Oylik · yangi';

  @override
  String get purposeMonthlyRenewal => 'Oylik · uzaytirish';

  @override
  String get payAndEnter => 'Toʻlash va kiritish';

  @override
  String get entryRecordedShort => 'Kirish yozildi';

  @override
  String get planNone => 'Tarifsiz · har kelganda toʻlaydi';

  @override
  String validationMemberExists(String name, int number) {
    return 'Bu raqam bilan aʼzo bor: $name (№ $number)';
  }
}
