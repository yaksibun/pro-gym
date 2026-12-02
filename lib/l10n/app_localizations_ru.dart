// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Pro Gym';

  @override
  String get languageName => 'Русский';

  @override
  String get navCheckIn => 'Check-in';

  @override
  String get navDashboard => 'Дашборд';

  @override
  String get navMembers => 'Клиенты';

  @override
  String get navSchedule => 'Настройки';

  @override
  String get navScheduleShort => 'Настройки';

  @override
  String get navAdmins => 'Админы';

  @override
  String get roleSuperAdmin => 'Супер-админ';

  @override
  String get ownerName => 'Владелец зала';

  @override
  String get comingSoonTitle => 'Раздел скоро появится';

  @override
  String get comingSoonBody =>
      'Будет сделан на следующем этапе по утверждённому макету.';

  @override
  String get close => 'Закрыть';

  @override
  String get later => 'Позже';

  @override
  String get back => 'Назад';

  @override
  String get retry => 'Повторить';

  @override
  String get optional => '(необязательно)';

  @override
  String get guest => 'Гость';

  @override
  String get errorGeneric => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String money(String amount) {
    return '$amount сум';
  }

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'осталось $count дня',
      many: 'осталось $count дней',
      few: 'осталось $count дня',
      one: 'остался $count день',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String gymOpenUntil(String hours) {
    return 'Открыто · $hours';
  }

  @override
  String get gymClosedNow => 'Сейчас закрыто';

  @override
  String get scanTitle => 'Сканирование QR';

  @override
  String get cameraActive => 'Камера включена';

  @override
  String get scanHint => 'Покажите QR-код клиента камере — вход запишется сам';

  @override
  String get cameraUnavailable =>
      'Камера не работает. Проверьте разрешение или воспользуйтесь поиском.';

  @override
  String get switchCamera => 'Сменить камеру (передняя / задняя)';

  @override
  String get searchLabel => 'Поиск по имени или номеру телефона';

  @override
  String get searchHint => 'Жасур или 90 123';

  @override
  String get clearSearch => 'Очистить поиск';

  @override
  String get searchTooShort => 'Введите минимум 2 буквы или цифры.';

  @override
  String get searchNoResults => 'Никого не нашли. Проверьте имя или номер.';

  @override
  String get actionArrived => 'Пришёл';

  @override
  String get actionView => 'Открыть';

  @override
  String get actionPay => 'Оплата';

  @override
  String get sellDailyPass => 'Продать разовый вход';

  @override
  String get openKiosk => 'Включить режим киоска';

  @override
  String get todayTitle => 'Сегодня пришли';

  @override
  String get todayTotal => 'Всего';

  @override
  String get kindVip => 'VIP';

  @override
  String get kindDaily => 'Разовый';

  @override
  String get todayEmpty => 'Сегодня ещё никто не приходил.';

  @override
  String get repeatEntry => 'повторно';

  @override
  String get methodQr => 'QR';

  @override
  String get methodSearch => 'Поиск';

  @override
  String get methodKiosk => 'Киоск';

  @override
  String get methodGymQr => 'QR зала';

  @override
  String get chipVipExpired => 'VIP истёк';

  @override
  String get chipCheckedIn => 'Уже пришёл';

  @override
  String get chipDaily => 'Разовый';

  @override
  String get chipClosed => 'Зал закрыт';

  @override
  String get chipDayNotAllowed => 'Сегодня нельзя';

  @override
  String get resultVipActive => 'VIP активен';

  @override
  String get resultVipExpiring => 'VIP заканчивается';

  @override
  String get resultVipExpired => 'Абонемент истёк';

  @override
  String get resultAlreadyIn => 'Повторный вход';

  @override
  String get resultDaily => 'Разовый вход';

  @override
  String get resultClosed => 'Зал закрыт';

  @override
  String get resultDayNotAllowed => 'Нет доступа';

  @override
  String get resultUnknown => 'Не найдено';

  @override
  String get resultAdmitted => 'Пропущен';

  @override
  String titleEntryRecorded(String time) {
    return 'Вход записан · $time';
  }

  @override
  String titleExpiringRecorded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Осталось $count дня · вход записан',
      many: 'Осталось $count дней · вход записан',
      few: 'Осталось $count дня · вход записан',
      one: 'Остался $count день · вход записан',
    );
    return '$_temp0';
  }

  @override
  String get titleNotRecorded => 'Вход не записан';

  @override
  String titleAlreadyIn(String time) {
    return 'Сегодня пришёл в $time';
  }

  @override
  String get titleTakePayment => 'Примите оплату';

  @override
  String get titleClosed => 'Сейчас нерабочее время';

  @override
  String get titleDayNotAllowed => 'Тариф не действует сегодня';

  @override
  String get titleUnknownQr => 'QR-код не распознан';

  @override
  String get fieldPlan => 'Тариф';

  @override
  String get fieldPeriod => 'Период';

  @override
  String get fieldLeft => 'Осталось';

  @override
  String get fieldMethod => 'Способ';

  @override
  String get fieldEnded => 'Закончился';

  @override
  String get fieldFirstVisit => 'Вход сегодня';

  @override
  String get planVipMonth => 'VIP · 1 месяц';

  @override
  String get planDaily => 'Разовый';

  @override
  String daysUsed(int total, int used) {
    return 'Прошло $used из $total дней';
  }

  @override
  String get autoCloseHint => 'Окно закроется само через несколько секунд';

  @override
  String get expiringHint => 'Предложите клиенту продлить';

  @override
  String get expiredChoose => 'Чтобы пропустить, выберите вид оплаты:';

  @override
  String get alreadyInBody =>
      'VIP — один вход в день. Если клиент выходил и вернулся, его можно пропустить: это не считается новым входом.';

  @override
  String closedBodyHours(String hours) {
    return 'Сегодня работаем: $hours.';
  }

  @override
  String get closedBodyDayOff => 'Сегодня выходной.';

  @override
  String get closedVipHint =>
      'VIP-клиента можно пропустить вне рабочего времени.';

  @override
  String get dayNotAllowedBody =>
      'Тариф клиента не действует в этот день недели.';

  @override
  String get unknownQrBody =>
      'QR-код устарел или недействителен. Найдите клиента по имени или номеру телефона.';

  @override
  String get entryCancelled => 'Вход отменён';

  @override
  String actionRenewVip(String price) {
    return 'Продлить VIP · $price';
  }

  @override
  String actionDailyToday(String price) {
    return 'Разовый на сегодня · $price';
  }

  @override
  String get actionEnterAnyway => 'Всё равно пропустить';

  @override
  String get actionCancelEntry => 'Отменить вход';

  @override
  String get actionSearchInstead => 'Найти через поиск';

  @override
  String get paymentMethod => 'Способ оплаты';

  @override
  String get payCash => 'Наличные';

  @override
  String get payCard => 'Карта';

  @override
  String get payClick => 'Click';

  @override
  String get payPayme => 'Payme';

  @override
  String get fieldName => 'Имя';

  @override
  String get fieldPhone => 'Телефон';

  @override
  String get saveMember => 'Сохранить, чтобы быстро найти в следующий раз';

  @override
  String get total => 'Итого';

  @override
  String get confirmDaily => 'Оплата получена · Пропустить';

  @override
  String get confirmRenew => 'Оплата получена · Продлить';

  @override
  String get renewTitle => 'Продажа абонемента';

  @override
  String get validationNameRequired => 'Чтобы сохранить, введите имя';

  @override
  String get validationPhoneInvalid => 'Неверный номер телефона';

  @override
  String get kioskMode => 'Режим киоска';

  @override
  String get kioskWelcome => 'Добро пожаловать!';

  @override
  String get kioskPrompt => 'Введите свой номер клиента';

  @override
  String get kioskIdleHint =>
      'Номер указан на вашей QR-карте и в Telegram-боте.';

  @override
  String get kioskItsMe => 'Это я — войти';

  @override
  String get kioskNotMe => 'Это не я';

  @override
  String get kioskChooseName =>
      'С этим номером несколько клиентов. Выберите своё имя:';

  @override
  String get kioskNotFound => 'Клиент с этим номером не найден';

  @override
  String get kioskAskAdmin => 'Пожалуйста, обратитесь к администратору.';

  @override
  String get kioskRetry => 'Ввести заново';

  @override
  String kioskEntryRecorded(String time) {
    return 'Вход записан · $time';
  }

  @override
  String kioskGoodWorkout(String name) {
    return 'Хорошей тренировки, $name!';
  }

  @override
  String get kioskNext => 'Следующий';

  @override
  String get kioskClear => 'Очистить';

  @override
  String get kioskBackspace => 'Стереть последнюю цифру';

  @override
  String get kioskOrQr => 'или покажите свой QR-код камере планшета';

  @override
  String get kioskExit => 'Вернуться в режим админа';

  @override
  String get kioskPinTitle => 'PIN-код админа';

  @override
  String get kioskPinHint => 'Пока PIN: 0000';

  @override
  String get kioskPinWrong => 'Неверный PIN';

  @override
  String get kioskPinConfirm => 'Выйти';

  @override
  String get kioskDeniedExpired => 'Ваш абонемент истёк.';

  @override
  String get kioskDeniedAlreadyIn => 'Вы сегодня уже входили.';

  @override
  String get kioskDeniedDaily => 'Нужна оплата разового входа.';

  @override
  String get kioskDeniedClosed => 'Зал сейчас закрыт.';

  @override
  String get kioskDeniedDay => 'Ваш тариф сегодня не действует.';

  @override
  String get kioskEnteredDigits => 'Введённые цифры';

  @override
  String get kioskKeypad => 'Цифровая клавиатура';

  @override
  String get newMember => 'Новый клиент';

  @override
  String get newMemberTitle => 'Добавить клиента';

  @override
  String planDailyHint(String price) {
    return '$price за визит';
  }

  @override
  String planVipHint(int days, String price) {
    return '$days дней · $price';
  }

  @override
  String get memberSave => 'Сохранить';

  @override
  String get memberSaveAndPay => 'Оплата получена · Сохранить';

  @override
  String get memberAdded => 'Клиент добавлен';

  @override
  String get memberQrTitle => 'QR-код клиента';

  @override
  String get memberQrHint =>
      'Отдайте этот QR клиенту: пусть сфотографирует на телефон или распечатайте.';

  @override
  String memberCode(String code) {
    return 'ID: $code';
  }

  @override
  String get actionCheckInNow => 'Пропустить сейчас';

  @override
  String get actionShowQr => 'QR-код';

  @override
  String actionBuyVip(String price) {
    return 'Продать VIP · $price';
  }

  @override
  String get actionSendQr => 'Отправить QR';

  @override
  String qrShareText(String name) {
    return '$name, это ваш QR-код Pro Gym. Покажите его при входе в зал.';
  }

  @override
  String qrShareBotLine(String link) {
    return 'Получать QR в любое время и напоминания о VIP — в Telegram-боте: $link';
  }

  @override
  String get qrShareFailed => 'Не удалось отправить. Попробуйте ещё раз.';

  @override
  String telegramBotHint(String bot) {
    return 'Или пусть клиент отправит номер телефона боту $bot в Telegram — QR придёт сам.';
  }

  @override
  String get roleAdmin => 'Админ';

  @override
  String get signOut => 'Выйти';

  @override
  String get loginTitle => 'Вход';

  @override
  String get loginSubtitle => 'Войдите с аккаунтом админа';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Пароль';

  @override
  String get showPassword => 'Показать пароль';

  @override
  String get loginButton => 'Войти';

  @override
  String get loginInvalid => 'Неверный email или пароль.';

  @override
  String get loginNotAdmin =>
      'Этот аккаунт не админ. Супер-админ должен добавить вас в список админов.';

  @override
  String get loginSchemaMissing =>
      'База не настроена: запустите supabase/schema.sql в SQL Editor.';

  @override
  String get loginNetwork =>
      'Не удалось подключиться к серверу. Проверьте интернет и попробуйте ещё раз.';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsReadOnly =>
      'Изменять настройки может только админ с этим правом.';

  @override
  String get saveChanges => 'Сохранить';

  @override
  String get savedToast => 'Сохранено';

  @override
  String get sectionSchedule => 'График работы';

  @override
  String openDaysCount(int count) {
    return 'Открыто дней в неделю: $count';
  }

  @override
  String get dayOff => 'Выходной';

  @override
  String get opensAt => 'Открытие';

  @override
  String get closesAt => 'Закрытие';

  @override
  String get scheduleHint =>
      'В нерабочее время check-in не проходит, в киоске — «Зал закрыт».';

  @override
  String get sectionSpecialDays => 'Особые дни';

  @override
  String get specialDaysHint =>
      'Праздники и сокращённые дни. Важнее недельного графика.';

  @override
  String get noSpecialDays => 'Особых дней нет.';

  @override
  String get addDay => 'Добавить день';

  @override
  String get dateLabel => 'Дата';

  @override
  String get noteLabel => 'Заметка';

  @override
  String get specialClosed => 'Закрыто';

  @override
  String get specialShort => 'Сокращённый';

  @override
  String get specialClosedAllDay => 'Закрыто весь день';

  @override
  String get removeDay => 'Удалить';

  @override
  String get cancel => 'Отмена';

  @override
  String get add => 'Добавить';

  @override
  String get sectionPlans => 'Тарифы';

  @override
  String get planDailyTitle => 'Разовый вход';

  @override
  String get planVipTitle => 'Абонемент на месяц';

  @override
  String get priceLabel => 'Цена';

  @override
  String get durationLabel => 'Срок';

  @override
  String get daysUnit => 'дн.';

  @override
  String get visitsPerDayLabel => 'Входов в день';

  @override
  String get visitsOnce => '1 раз';

  @override
  String get visitsUnlimited => 'Без ограничений';

  @override
  String get allowedDaysLabel => 'В какие дни можно приходить';

  @override
  String get sectionAccount => 'Аккаунт';

  @override
  String get languageLabel => 'Язык';

  @override
  String get validationHoursInvalid => 'Закрытие должно быть позже открытия.';

  @override
  String get validationPriceInvalid => 'Укажите корректную цену.';

  @override
  String get validationDurationInvalid => 'Укажите срок (минимум 1 день).';

  @override
  String get validationWeekdaysEmpty => 'Выберите хотя бы один день.';

  @override
  String get offlineBanner =>
      'Демо-режим: запущено без ключей Supabase, данные не сохраняются. Запускайте через «make run».';

  @override
  String membersCount(int count) {
    return 'Клиентов: $count';
  }

  @override
  String get filterAll => 'Все';

  @override
  String get filterVipActive => 'VIP активен';

  @override
  String get filterExpiring => 'Заканчивается';

  @override
  String get filterExpired => 'Истёк';

  @override
  String get filterDaily => 'Разовые';

  @override
  String get membersSearchHint => 'Имя или телефон';

  @override
  String get membersEmpty => 'Клиентов пока нет. Добавьте первого.';

  @override
  String get membersNoMatch => 'По этому фильтру никого нет.';

  @override
  String get colMember => 'Клиент';

  @override
  String get colPlan => 'Тариф';

  @override
  String get colStatus => 'Статус';

  @override
  String get colEnds => 'Окончание';

  @override
  String get colLastVisit => 'Последний вход';

  @override
  String get neverVisited => 'Ещё не приходил';

  @override
  String todayAt(String time) {
    return 'Сегодня, $time';
  }

  @override
  String yesterdayAt(String time) {
    return 'Вчера, $time';
  }

  @override
  String get statusActive => 'Активен';

  @override
  String get statusExpired => 'Истёк';

  @override
  String get statusDaily => 'Разовый';

  @override
  String get selectMemberHint => 'Выберите клиента';

  @override
  String get sectionSubscription => 'Абонемент';

  @override
  String get sectionVisits => 'История посещений';

  @override
  String get sectionPayments => 'Платежи';

  @override
  String get noVisits => 'Посещений пока нет.';

  @override
  String get noPayments => 'Платежей нет.';

  @override
  String get noVipYet => 'VIP не покупал. Платит за каждый визит.';

  @override
  String get actionSellVip => 'Продать VIP';

  @override
  String get actionExtendVip => 'Продлить VIP';

  @override
  String get actionCheckIn => 'Отметить вход';

  @override
  String get actionEdit => 'Изменить';

  @override
  String get editMemberTitle => 'Изменить клиента';

  @override
  String get telegramLinked => 'Telegram подключён';

  @override
  String get telegramNotLinked => 'Telegram не подключён';

  @override
  String get purposeDailyPass => 'Разовый вход';

  @override
  String get purposeVipNew => 'VIP · новый';

  @override
  String get purposeVipRenewal => 'VIP · продление';

  @override
  String vipSold(String date) {
    return 'VIP продан: до $date';
  }

  @override
  String get memberUpdated => 'Сохранено';

  @override
  String get permCheckIn => 'Check-in (QR и поиск)';

  @override
  String get permKiosk => 'Режим киоска';

  @override
  String get permDailyPass => 'Приём разовой оплаты';

  @override
  String get permMembersEdit => 'Добавление и изменение клиентов';

  @override
  String get permVipSell => 'Продажа и продление VIP';

  @override
  String get permPaymentCancel => 'Отмена платежа';

  @override
  String get permReportsView => 'Дашборд и выручка';

  @override
  String get permSettingsEdit => 'Изменение графика и тарифов';

  @override
  String get adminsTitle => 'Админы и права';

  @override
  String get addAdmin => 'Добавить админа';

  @override
  String get adminAllPermissions => 'Все права · нельзя удалить';

  @override
  String get adminYou => 'Вы';

  @override
  String get setPassword => 'Сменить пароль';

  @override
  String get deleteAdmin => 'Удалить админа';

  @override
  String deleteAdminConfirm(String name) {
    return '$name больше не сможет войти. Удалить?';
  }

  @override
  String get delete => 'Удалить';

  @override
  String get newPasswordLabel => 'Пароль (минимум 6 символов)';

  @override
  String get passwordChanged => 'Пароль изменён';

  @override
  String get adminCreated => 'Админ добавлен. Передайте ему email и пароль.';

  @override
  String get permissionsLabel => 'Права';

  @override
  String get generatePassword => 'Сгенерировать';

  @override
  String get validationEmailInvalid => 'Неверный email.';

  @override
  String get validationPasswordShort => 'Пароль — минимум 6 символов.';

  @override
  String get validationEmailTaken => 'Этот email уже занят.';

  @override
  String get adminsHint =>
      'Каждый админ может делать только то, что включено. Изменения сохраняются сразу.';

  @override
  String get dashboardTitle => 'Сегодня в зале';

  @override
  String get kpiVisitsToday => 'Пришли сегодня';

  @override
  String kpiVisitsBreakdown(int vip, int daily) {
    return 'Абонемент $vip · Разовых $daily';
  }

  @override
  String get kpiActiveVip => 'Активные VIP';

  @override
  String kpiMembersTotal(int count) {
    return 'Всего клиентов: $count';
  }

  @override
  String get kpiExpiring => 'Закончатся за 3 дня';

  @override
  String get kpiExpiringHint => 'Предложите продление';

  @override
  String get kpiRevenueToday => 'Выручка сегодня';

  @override
  String kpiRevenueBreakdown(String daily, String vip) {
    return 'Разовые $daily · VIP $vip';
  }

  @override
  String get chartTitle => 'Посещения · 7 дней';

  @override
  String get chartTodayPartial =>
      'Сегодняшний столбец светлее: день ещё не закончился.';

  @override
  String get chartClosed => 'вых.';

  @override
  String get expiringTitle => 'Заканчиваются абонементы';

  @override
  String get expiringEmpty => 'В ближайшие 3 дня ничего не заканчивается.';

  @override
  String get paymentsTodayTitle => 'Платежи сегодня';

  @override
  String paymentsCount(int count) {
    return 'Итого · платежей: $count';
  }

  @override
  String get refresh => 'Обновить';

  @override
  String get planMonthly => 'Месячный';

  @override
  String get kindMonthly => 'Месячный';

  @override
  String get kindTrial => 'Бесплатно';

  @override
  String get kindSubscription => 'Абонемент';

  @override
  String get planMonthlyTitle => '1 месяц, по числу посещений';

  @override
  String planMonthlyHint(int count, String price) {
    return '$count посещений · $price';
  }

  @override
  String get genderLabel => 'Пол · от него зависит цена';

  @override
  String get genderMale => 'Мужчина';

  @override
  String get genderFemale => 'Женщина';

  @override
  String get pricesMale => 'Мужчины';

  @override
  String get pricesFemale => 'Женщины';

  @override
  String get visitsPerPeriodLabel => 'Посещений за период';

  @override
  String get visitsUnit => 'раз';

  @override
  String get visitsPerPeriodHint =>
      'Через день ≈ 13 раз. Закончились — платит снова, не дожидаясь конца срока.';

  @override
  String get firstVisitFreeTitle => 'Первое посещение бесплатно';

  @override
  String get firstVisitFreeBody =>
      'Новый клиент один раз проходит бесплатно. Каждому клиенту (по ID) — только один раз.';

  @override
  String get planTrial => 'Первое посещение';

  @override
  String get planTrialHint => 'Бесплатно, один раз';

  @override
  String get free => 'Бесплатно';

  @override
  String get actionFreeEntry => 'Пропустить бесплатно';

  @override
  String get resultTrial => 'Первое посещение · бесплатно';

  @override
  String get firstVisitFreeNote =>
      'Без тарифа и ещё не приходил. Первое посещение бесплатно, один раз.';

  @override
  String get resultVisitsUsedUp => 'Посещения закончились';

  @override
  String titleVisitsUsedUp(int limit) {
    return '$limit / $limit · вход не записан';
  }

  @override
  String visitsUsedUpBody(int limit, String until) {
    return 'Все $limit посещений использованы (срок был до $until). Чтобы продолжить, нужно оплатить снова.';
  }

  @override
  String actionRenewPlan(String plan, String price) {
    return 'Продлить $plan · $price';
  }

  @override
  String actionSellPlan(String plan, String price) {
    return 'Продать $plan · $price';
  }

  @override
  String sellPlanTitle(String plan, int days) {
    return '$plan · $days дней';
  }

  @override
  String get fieldVisits => 'Посещения';

  @override
  String visitsProgress(int used, int limit, int left) {
    return '$used / $limit · осталось $left';
  }

  @override
  String resultPlanActive(String plan) {
    return '$plan активен';
  }

  @override
  String resultPlanExpiring(String plan) {
    return '$plan заканчивается';
  }

  @override
  String resultPlanExpired(String plan) {
    return '$plan закончился';
  }

  @override
  String titleVisitsLeftRecorded(int count) {
    return 'Осталось посещений: $count · вход записан';
  }

  @override
  String get chipVisitsUsedUp => 'Посещения закончились';

  @override
  String chipPlanLeft(String plan, String left) {
    return '$plan · $left';
  }

  @override
  String visitsLeftShort(int count) {
    return '$count посещ.';
  }

  @override
  String get kioskDeniedVisitsUsedUp => 'Ваши посещения закончились.';

  @override
  String memberNumber(int number) {
    return '№ $number';
  }

  @override
  String get memberNumberLabel => 'Номер клиента';

  @override
  String get validationGenderRequired => 'Выберите пол';

  @override
  String get validationVisitsInvalid => 'Число посещений — не меньше 1';

  @override
  String get errorFirstVisitUsed =>
      'Бесплатное первое посещение уже использовано';

  @override
  String get pricesSuperOnly => 'Цены меняет только супер-админ';

  @override
  String get purposeMonthlyNew => 'Месячный · новый';

  @override
  String get purposeMonthlyRenewal => 'Месячный · продление';

  @override
  String get payAndEnter => 'Оплатить и пропустить';

  @override
  String get entryRecordedShort => 'Вход записан';

  @override
  String get planNone => 'Без тарифа · платит за каждый визит';

  @override
  String validationMemberExists(String name, int number) {
    return 'С этим номером уже есть клиент: $name (№ $number)';
  }
}
