// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class LRu extends L {
  LRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Нарды';

  @override
  String get playComputer => 'Играть с компьютером';

  @override
  String get twoPlayers => 'Вдвоём';

  @override
  String get dailyChallenge => 'Игра дня';

  @override
  String get dailyBody => 'Одна партия в день. Кости у всех одинаковые.';

  @override
  String get dailyDone => 'Сегодня сыграно. Завтра будут новые кости.';

  @override
  String streakDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n дня подряд',
      many: '$n дней подряд',
      few: '$n дня подряд',
      one: '$n день подряд',
    );
    return '$_temp0';
  }

  @override
  String get continueGame => 'Продолжить игру';

  @override
  String get newGame => 'Новая игра';

  @override
  String get classic => 'Короткие нарды';

  @override
  String get nardy => 'Длинные нарды';

  @override
  String get classicHint =>
      'Бейте, запирайте и ведите шашки домой. В матчах есть куб удвоения.';

  @override
  String get nardyHint =>
      'Все ходят в одну сторону. Бить нельзя, с головы — одна шашка за ход.';

  @override
  String get levelBeginner => 'Новичок';

  @override
  String get levelEasy => 'Лёгкий';

  @override
  String get levelMedium => 'Средний';

  @override
  String get levelHard => 'Сильный';

  @override
  String get levelExpert => 'Эксперт';

  @override
  String get game => 'Игра';

  @override
  String get opponent => 'Соперник';

  @override
  String get matchLength => 'Длина матча';

  @override
  String matchPoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n очка',
      many: '$n очков',
      few: '$n очка',
      one: '$n очко',
    );
    return '$_temp0';
  }

  @override
  String get start => 'Начать игру';

  @override
  String get you => 'Вы';

  @override
  String get computer => 'Компьютер';

  @override
  String get light => 'Светлые';

  @override
  String get dark => 'Тёмные';

  @override
  String get roll => 'Бросить';

  @override
  String get doubleIt => 'Удвоить';

  @override
  String get undo => 'Назад';

  @override
  String get done => 'Готово';

  @override
  String get hint => 'Подсказка';

  @override
  String get autoFinish => 'Доиграть за меня';

  @override
  String get thinking => 'Думает';

  @override
  String noMoves(String name) {
    return '$name: хода нет';
  }

  @override
  String startsFirst(String name) {
    return '$name: первый ход';
  }

  @override
  String doubleOffer(String name, int n) {
    return '$name: удвоить до $n?';
  }

  @override
  String doubleOfferBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n очка',
      many: '$n очков',
      few: '$n очка',
      one: '$n очко',
    );
    return 'Примите и играйте на удвоенные очки или сдайтесь и отдайте $_temp0.';
  }

  @override
  String get take => 'Принять';

  @override
  String get drop => 'Сдаться';

  @override
  String get doubleTaken => 'Удвоение принято';

  @override
  String get youWin => 'Вы победили';

  @override
  String get youLose => 'Победил компьютер';

  @override
  String sideWins(String name) {
    return '$name: победа';
  }

  @override
  String get winGammon => 'Марс';

  @override
  String get winBackgammon => 'Кокс';

  @override
  String get winMars => 'Марс';

  @override
  String get nextGame => 'Следующая партия';

  @override
  String get rematch => 'Сыграть ещё';

  @override
  String get home => 'На главную';

  @override
  String get accuracy => 'Точность ходов';

  @override
  String get diceLuck => 'Удача в костях';

  @override
  String get rating => 'Рейтинг';

  @override
  String get resign => 'Сдаться';

  @override
  String get resignBody => 'Эта партия будет проиграна.';

  @override
  String get cancel => 'Отмена';

  @override
  String get crawford => 'Партия Кроуфорда: без удвоений';

  @override
  String matchTo(int n) {
    return 'Матч до $n';
  }

  @override
  String pips(int n) {
    return 'Пипсы $n';
  }

  @override
  String get boards => 'Доски';

  @override
  String get boardWalnut => 'Орех';

  @override
  String get boardEmerald => 'Изумруд';

  @override
  String get boardCarpet => 'Ковёр';

  @override
  String get boardTuff => 'Туф';

  @override
  String get boardMidnight => 'Полночь';

  @override
  String unlockWins(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Откроется ещё через $n победы',
      many: 'Откроется ещё через $n побед',
      few: 'Откроется ещё через $n победы',
      one: 'Откроется ещё через $n победу',
    );
    return '$_temp0';
  }

  @override
  String get inUse => 'Выбрана';

  @override
  String get useBoard => 'Выбрать доску';

  @override
  String get premium => 'Премиум';

  @override
  String get premiumTitle => 'Играйте без ограничений';

  @override
  String get premiumNoAds => 'Никакой рекламы';

  @override
  String get premiumBoards => 'Все доски сразу';

  @override
  String get premiumHints => 'Подсказки без ограничений';

  @override
  String get premiumOnce => 'Один платёж. Без подписки.';

  @override
  String buyFor(String price) {
    return 'Купить Премиум за $price';
  }

  @override
  String get restore => 'Восстановить покупку';

  @override
  String get nothingToRestore => 'В этом аккаунте Google покупка не найдена.';

  @override
  String get storeUnavailable =>
      'Google Play сейчас недоступен. Проверьте интернет и попробуйте ещё раз.';

  @override
  String get premiumActive => 'Премиум включён. Спасибо!';

  @override
  String get hintsGone => 'Подсказки на сегодня закончились';

  @override
  String get hintsGoneBody => 'Завтра будут 3 новые.';

  @override
  String get watchAd => '3 подсказки за рекламу';

  @override
  String get adUnavailable => 'Сейчас рекламы нет. Попробуйте через минуту.';

  @override
  String get statistics => 'Статистика';

  @override
  String get bestRating => 'Лучший рейтинг';

  @override
  String get winStreak => 'Побед подряд';

  @override
  String get bestStreak => 'Лучшая серия';

  @override
  String get bestDaily => 'Лучшая серия дней';

  @override
  String get matches => 'Матчи с компьютером';

  @override
  String wonOf(int won, int lost) {
    return 'побед: $won, поражений: $lost';
  }

  @override
  String get diceChart => 'Как часто выпадало каждое число';

  @override
  String get diceExpected =>
      'Линия — 16,7%: к этой доле со временем приходят честные кости.';

  @override
  String diceRolls(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n броска',
      many: '$n бросков',
      few: '$n броска',
      one: '$n бросок',
    );
    return '$_temp0';
  }

  @override
  String diceDoubles(String share) {
    return 'дублей: $share';
  }

  @override
  String get noStats =>
      'Сыграйте партию с компьютером, и здесь появится статистика.';

  @override
  String get resetStats => 'Сбросить статистику';

  @override
  String get resetBody =>
      'Рейтинг, результаты и подсчёт костей будут стёрты. Открытые доски останутся.';

  @override
  String get reset => 'Сбросить';

  @override
  String get fairDice => 'Честные кости';

  @override
  String get fairIntro =>
      'Все броски этой партии определены до первого хода. Компьютер видит только те кости, что уже на столе.';

  @override
  String get fairCommit => 'Отпечаток (SHA-256 ключа)';

  @override
  String get fairKey => 'Ключ';

  @override
  String get fairKeyHidden => 'Откроется в конце партии';

  @override
  String get fairHow =>
      'Проверка: SHA-256 ключа должен совпасть с отпечатком. Бросок n берётся из SHA-256 строки «ключ:n»: возьмите первые два байта меньше 252, разделите каждый на 6 и прибавьте к остатку 1.';

  @override
  String get copy => 'Копировать';

  @override
  String get copied => 'Скопировано';

  @override
  String get checkDice => 'Проверить кости';

  @override
  String get howToPlay => 'Правила';

  @override
  String get settings => 'Настройки';

  @override
  String get language => 'Язык';

  @override
  String get systemLanguage => 'Как в телефоне';

  @override
  String get sound => 'Звук';

  @override
  String get haptics => 'Вибрация';

  @override
  String get speed => 'Скорость игры';

  @override
  String get speedSlow => 'Медленно';

  @override
  String get speedNormal => 'Обычно';

  @override
  String get speedFast => 'Быстро';

  @override
  String get oneTap => 'Ход одним касанием';

  @override
  String get oneTapBody =>
      'Коснитесь шашки, чтобы сыграть первую кость. Коснитесь костей, чтобы поменять их местами. Перетаскивать можно всегда.';

  @override
  String get autoRoll => 'Бросать автоматически';

  @override
  String get autoForced => 'Делать вынужденные ходы автоматически';

  @override
  String get autoConfirm => 'Завершать ход автоматически';

  @override
  String get showPips => 'Показывать пипсы';

  @override
  String get adPrivacy => 'Настройки рекламы и данных';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String get fontLicences => 'Лицензии';

  @override
  String get menu => 'Меню';

  @override
  String get close => 'Закрыть';

  @override
  String get rulesGoalTitle => 'Цель';

  @override
  String get rulesClassicGoal =>
      'Приведите все 15 шашек в дом — правую нижнюю четверть — и выбросьте их. Побеждает тот, кто закончит первым.';

  @override
  String get rulesMoveTitle => 'Ходы';

  @override
  String get rulesClassicMove =>
      'Каждая кость двигает одну шашку. Дубль играется четыре раза. Нельзя вставать на пункт, где стоят две и более чужие шашки. Если можно сыграть обе кости, играйте обе; если только одну — то большую.';

  @override
  String get rulesHitTitle => 'Взятие';

  @override
  String get rulesClassicHit =>
      'Встав на одиночную чужую шашку, вы отправляете её на бар. Пока она не войдёт в ваш дом, её хозяин не может ходить другими.';

  @override
  String get rulesOffTitle => 'Выбрасывание';

  @override
  String get rulesOff =>
      'Когда все шашки дома, кость снимает шашку с пункта с этим номером. Если этот пункт и все дальние пусты, снимайте с самого дальнего занятого.';

  @override
  String get rulesScoreTitle => 'Счёт';

  @override
  String get rulesClassicScore =>
      'Победа — 1 очко. Марс — 2: соперник не выбросил ни одной шашки. Кокс — 3: у него к тому же есть шашка на баре или в вашем доме. Перед броском можно предложить удвоить ставку.';

  @override
  String get rulesNardyGoal =>
      'Все 15 шашек стоят на одном пункте — голове. Проведите их по кругу в свой дом и выбросьте первыми.';

  @override
  String get rulesNardyMove =>
      'Обе стороны ходят против часовой стрелки. За ход с головы можно снять одну шашку; в самый первый ход — две, если выпало 3-3, 4-4 или 6-6.';

  @override
  String get rulesBlockTitle => 'Заграждение';

  @override
  String get rulesNardyBlock =>
      'Бить нельзя: пункт держит даже одна шашка. Нельзя строить стену из шести пунктов подряд, если впереди неё нет ни одной шашки соперника.';

  @override
  String get rulesNardyScore =>
      'Победа — 1 очко, марс — 2, если соперник не выбросил ни одной шашки. Куба удвоения нет.';
}
