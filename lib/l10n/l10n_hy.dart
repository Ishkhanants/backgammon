// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Armenian (`hy`).
class LHy extends L {
  LHy([String locale = 'hy']) : super(locale);

  @override
  String get appTitle => 'Նարդի';

  @override
  String get playComputer => 'Խաղալ համակարգչի դեմ';

  @override
  String get twoPlayers => 'Երկու խաղացող';

  @override
  String get dailyChallenge => 'Օրվա խաղ';

  @override
  String get dailyBody => 'Օրը մեկ պարտիա։ Զառերը բոլորի համար նույնն են։';

  @override
  String get dailyDone => 'Այսօր խաղացել եք։ Վաղը նոր զառեր կլինեն։';

  @override
  String streakDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n օր անընդմեջ',
      one: '$n օր անընդմեջ',
    );
    return '$_temp0';
  }

  @override
  String get continueGame => 'Շարունակել խաղը';

  @override
  String get newGame => 'Նոր խաղ';

  @override
  String get classic => 'Կարճ նարդի';

  @override
  String get nardy => 'Երկար նարդի';

  @override
  String get classicHint =>
      'Խփեք, փակեք և քարերը տուն տարեք։ Մրցախաղում կա կրկնապատկման խորանարդ։';

  @override
  String get nardyHint =>
      'Բոլորը քայլում են նույն ուղղությամբ։ Խփել չի կարելի, գլխից՝ մեկ քար մեկ քայլում։';

  @override
  String get levelBeginner => 'Սկսնակ';

  @override
  String get levelEasy => 'Հեշտ';

  @override
  String get levelMedium => 'Միջին';

  @override
  String get levelHard => 'Ուժեղ';

  @override
  String get levelExpert => 'Վարպետ';

  @override
  String get game => 'Խաղ';

  @override
  String get opponent => 'Մրցակից';

  @override
  String get matchLength => 'Մրցախաղի երկարությունը';

  @override
  String matchPoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n միավոր',
      one: '$n միավոր',
    );
    return '$_temp0';
  }

  @override
  String get start => 'Սկսել խաղը';

  @override
  String get you => 'Դուք';

  @override
  String get computer => 'Համակարգիչ';

  @override
  String get light => 'Սպիտակներ';

  @override
  String get dark => 'Սևեր';

  @override
  String get roll => 'Գցել';

  @override
  String get doubleIt => 'Կրկնապատկել';

  @override
  String get undo => 'Հետ';

  @override
  String get done => 'Պատրաստ է';

  @override
  String get hint => 'Հուշում';

  @override
  String get autoFinish => 'Ավարտել իմ փոխարեն';

  @override
  String get thinking => 'Մտածում է';

  @override
  String noMoves(String name) {
    return '$name՝ քայլ չկա';
  }

  @override
  String startsFirst(String name) {
    return '$name՝ առաջին քայլը';
  }

  @override
  String doubleOffer(String name, int n) {
    return '$name՝ կրկնապատկե՞լ մինչև $n';
  }

  @override
  String doubleOfferBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n միավոր',
      one: '$n միավոր',
    );
    return 'Ընդունեք և խաղացեք կրկնակի միավորով կամ հանձնվեք և կորցրեք $_temp0։';
  }

  @override
  String get take => 'Ընդունել';

  @override
  String get drop => 'Հանձնվել';

  @override
  String get doubleTaken => 'Կրկնապատկումն ընդունված է';

  @override
  String get youWin => 'Դուք հաղթեցիք';

  @override
  String get youLose => 'Համակարգիչը հաղթեց';

  @override
  String sideWins(String name) {
    return '$name՝ հաղթանակ';
  }

  @override
  String get winGammon => 'Մարս';

  @override
  String get winBackgammon => 'Կոքս';

  @override
  String get winMars => 'Մարս';

  @override
  String get nextGame => 'Հաջորդ պարտիան';

  @override
  String get rematch => 'Խաղալ նորից';

  @override
  String get home => 'Գլխավոր էջ';

  @override
  String get accuracy => 'Քայլերի ճշգրտություն';

  @override
  String get diceLuck => 'Զառի բախտ';

  @override
  String get rating => 'Վարկանիշ';

  @override
  String get resign => 'Հանձնվել';

  @override
  String get resignBody => 'Այս պարտիան կպարտվեք։';

  @override
  String get cancel => 'Չեղարկել';

  @override
  String get crawford => 'Քրոուֆորդի պարտիա՝ առանց կրկնապատկման';

  @override
  String matchTo(int n) {
    return 'Մինչև $n միավոր';
  }

  @override
  String pips(int n) {
    return 'Պիպս $n';
  }

  @override
  String get boards => 'Տախտակներ';

  @override
  String get boardWalnut => 'Ընկուզենի';

  @override
  String get boardEmerald => 'Զմրուխտ';

  @override
  String get boardCarpet => 'Գորգ';

  @override
  String get boardTuff => 'Տուֆ';

  @override
  String get boardMidnight => 'Կեսգիշեր';

  @override
  String unlockWins(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Կբացվի ևս $n հաղթանակից հետո',
      one: 'Կբացվի ևս $n հաղթանակից հետո',
    );
    return '$_temp0';
  }

  @override
  String get inUse => 'Ընտրված է';

  @override
  String get useBoard => 'Ընտրել այս տախտակը';

  @override
  String get premium => 'Պրեմիում';

  @override
  String get premiumTitle => 'Խաղացեք առանց սահմանափակումների';

  @override
  String get premiumNoAds => 'Ոչ մի գովազդ';

  @override
  String get premiumBoards => 'Բոլոր տախտակները միանգամից';

  @override
  String get premiumHints => 'Անսահմանափակ հուշումներ';

  @override
  String get premiumOnce => 'Մեկ վճարում։ Առանց բաժանորդագրության։';

  @override
  String buyFor(String price) {
    return 'Գնել Պրեմիում՝ $price';
  }

  @override
  String get restore => 'Վերականգնել գնումը';

  @override
  String get nothingToRestore => 'Այս Google հաշվում գնում չի գտնվել։';

  @override
  String get storeUnavailable =>
      'Google Play-ն այժմ հասանելի չէ։ Ստուգեք կապը և փորձեք նորից։';

  @override
  String get premiumActive => 'Պրեմիումը միացված է։ Շնորհակալությո՛ւն։';

  @override
  String get hintsGone => 'Այսօրվա հուշումներն ավարտվել են';

  @override
  String get hintsGoneBody => 'Վաղը կստանաք 3 նոր հուշում։';

  @override
  String get watchAd => '3 հուշում՝ գովազդ դիտելով';

  @override
  String get adUnavailable => 'Այժմ գովազդ չկա։ Փորձեք մեկ րոպեից։';

  @override
  String get statistics => 'Վիճակագրություն';

  @override
  String get bestRating => 'Լավագույն վարկանիշ';

  @override
  String get winStreak => 'Հաղթանակների շարք';

  @override
  String get bestStreak => 'Լավագույն շարք';

  @override
  String get bestDaily => 'Օրերի լավագույն շարք';

  @override
  String get matches => 'Խաղեր համակարգչի դեմ';

  @override
  String wonOf(int won, int lost) {
    return 'հաղթանակ՝ $won, պարտություն՝ $lost';
  }

  @override
  String get diceChart => 'Որքան հաճախ է ընկել յուրաքանչյուր թիվը';

  @override
  String get diceExpected =>
      'Գիծը 16,7%-ն է․ ազնիվ զառերը ժամանակի ընթացքում հասնում են այդ մասնաբաժնին։';

  @override
  String diceRolls(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n նետում',
      one: '$n նետում',
    );
    return '$_temp0';
  }

  @override
  String diceDoubles(String share) {
    return 'կրկնակի՝ $share';
  }

  @override
  String get noStats =>
      'Ավարտեք մեկ խաղ համակարգչի դեմ, և վիճակագրությունը կհայտնվի այստեղ։';

  @override
  String get resetStats => 'Ջնջել վիճակագրությունը';

  @override
  String get resetBody =>
      'Վարկանիշը, արդյունքները և զառերի հաշվարկը կջնջվեն։ Բացված տախտակները կմնան։';

  @override
  String get reset => 'Ջնջել';

  @override
  String get fairDice => 'Ազնիվ զառեր';

  @override
  String get fairIntro =>
      'Այս պարտիայի բոլոր նետումները որոշված են առաջին քայլից առաջ։ Համակարգիչը տեսնում է միայն սեղանին արդեն ընկած զառերը։';

  @override
  String get fairCommit => 'Մատնահետք (բանալու SHA-256)';

  @override
  String get fairKey => 'Բանալի';

  @override
  String get fairKeyHidden => 'Կբացվի պարտիայի վերջում';

  @override
  String get fairHow =>
      'Ստուգում․ բանալու SHA-256-ը պետք է համընկնի մատնահետքի հետ։ n-րդ նետումը ստացվում է «բանալի:n» տողի SHA-256-ից․ վերցրեք 252-ից փոքր առաջին երկու բայթը, յուրաքանչյուրը բաժանեք 6-ի և մնացորդին գումարեք 1։';

  @override
  String get copy => 'Պատճենել';

  @override
  String get copied => 'Պատճենված է';

  @override
  String get checkDice => 'Ստուգել զառերը';

  @override
  String get howToPlay => 'Կանոններ';

  @override
  String get settings => 'Կարգավորումներ';

  @override
  String get language => 'Լեզու';

  @override
  String get systemLanguage => 'Ինչպես հեռախոսում';

  @override
  String get sound => 'Ձայն';

  @override
  String get haptics => 'Թրթռոց';

  @override
  String get speed => 'Խաղի արագություն';

  @override
  String get speedSlow => 'Դանդաղ';

  @override
  String get speedNormal => 'Սովորական';

  @override
  String get speedFast => 'Արագ';

  @override
  String get oneTap => 'Քայլ մեկ հպումով';

  @override
  String get oneTapBody =>
      'Հպեք քարին՝ առաջին զառը խաղալու համար։ Հպեք զառերին՝ դրանք տեղերով փոխելու համար։ Քաշել միշտ կարելի է։';

  @override
  String get autoRoll => 'Զառերը գցել ինքնաշխատ';

  @override
  String get autoForced => 'Պարտադիր քայլերն անել ինքնաշխատ';

  @override
  String get autoConfirm => 'Քայլն ավարտել ինքնաշխատ';

  @override
  String get showPips => 'Ցույց տալ պիպսերը';

  @override
  String get adPrivacy => 'Գովազդի գաղտնիության ընտրանքներ';

  @override
  String get privacyPolicy => 'Գաղտնիության քաղաքականություն';

  @override
  String get fontLicences => 'Լիցենզիաներ';

  @override
  String get menu => 'Ընտրացանկ';

  @override
  String get close => 'Փակել';

  @override
  String get rulesGoalTitle => 'Նպատակը';

  @override
  String get rulesClassicGoal =>
      'Բոլոր 15 քարերը տարեք տուն՝ ներքևի աջ քառորդ, ապա հանեք տախտակից։ Հաղթում է առաջինն ավարտողը։';

  @override
  String get rulesMoveTitle => 'Քայլերը';

  @override
  String get rulesClassicMove =>
      'Յուրաքանչյուր զառ շարժում է մեկ քար։ Կրկնակին խաղում են չորս անգամ։ Չի կարելի կանգնել այնտեղ, որտեղ մրցակիցն ունի երկու կամ ավելի քար։ Եթե հնարավոր է, խաղացեք երկու զառն էլ, իսկ եթե միայն մեկը՝ ապա մեծը։';

  @override
  String get rulesHitTitle => 'Խփելը';

  @override
  String get rulesClassicHit =>
      'Մրցակցի միայնակ քարի վրա կանգնելով՝ այն ուղարկում եք միջնագիծ։ Մինչև այն չմտնի ձեր տուն, տերը չի կարող ուրիշ քար շարժել։';

  @override
  String get rulesOffTitle => 'Քարերը հանելը';

  @override
  String get rulesOff =>
      'Երբ բոլոր քարերը տանն են, զառը հանում է նույն համարի կետի քարը։ Եթե այդ կետը և դրանից հեռուները դատարկ են, հանեք ամենահեռու զբաղված կետից։';

  @override
  String get rulesScoreTitle => 'Հաշիվը';

  @override
  String get rulesClassicScore =>
      'Հաղթանակը 1 միավոր է։ Մարսը 2 է, եթե պարտվողը ոչ մի քար չի հանել։ Կոքսը 3 է, եթե նա նաև քար ունի միջնագծում կամ ձեր տանը։ Զառ գցելուց առաջ կարող եք առաջարկել կրկնապատկել։';

  @override
  String get rulesNardyGoal =>
      'Բոլոր 15 քարերը սկսում են մեկ կետից՝ գլխից։ Պտտեցրեք դրանք տախտակով մինչև տուն և առաջինը հանեք։';

  @override
  String get rulesNardyMove =>
      'Երկու կողմն էլ քայլում է ժամսլաքին հակառակ։ Մեկ քայլում գլխից կարելի է վերցնել մեկ քար, իսկ առաջին քայլում՝ երկուսը, եթե ընկել է 3-3, 4-4 կամ 6-6։';

  @override
  String get rulesBlockTitle => 'Փակելը';

  @override
  String get rulesNardyBlock =>
      'Խփել չի կարելի․ կետը պահում է նույնիսկ մեկ քարը։ Չի կարելի իրար հետևից վեց կետ փակել, եթե մրցակցի գոնե մեկ քար արդեն չի անցել դրանք։';

  @override
  String get rulesNardyScore =>
      'Հաղթանակը 1 միավոր է, իսկ մարսը՝ 2, եթե պարտվողը ոչ մի քար չի հանել։ Կրկնապատկման խորանարդ չկա։';
}
