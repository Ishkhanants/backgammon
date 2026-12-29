// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class LTr extends L {
  LTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Tavla';

  @override
  String get playComputer => 'Bilgisayara karşı oyna';

  @override
  String get twoPlayers => 'İki oyuncu';

  @override
  String get dailyChallenge => 'Günün oyunu';

  @override
  String get dailyBody => 'Günde bir oyun. Zarlar herkes için aynı.';

  @override
  String get dailyDone => 'Bugün oynandı. Yarın yeni zarlar var.';

  @override
  String streakDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Üst üste $n gün',
      one: 'Üst üste $n gün',
    );
    return '$_temp0';
  }

  @override
  String get continueGame => 'Oyuna devam et';

  @override
  String get newGame => 'Yeni oyun';

  @override
  String get classic => 'Tavla';

  @override
  String get nardy => 'Uzun Nardi';

  @override
  String get classicHint =>
      'Kır, kapı al, pullarını eve taşı. Maçlarda katlama zarı var.';

  @override
  String get nardyHint =>
      'Herkes aynı yöne oynar. Kırmak yok, baştan her elde tek pul çıkar.';

  @override
  String get levelBeginner => 'Acemi';

  @override
  String get levelEasy => 'Kolay';

  @override
  String get levelMedium => 'Orta';

  @override
  String get levelHard => 'Zor';

  @override
  String get levelExpert => 'Uzman';

  @override
  String get game => 'Oyun';

  @override
  String get opponent => 'Rakip';

  @override
  String get matchLength => 'Maç uzunluğu';

  @override
  String matchPoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sayı',
      one: '$n sayı',
    );
    return '$_temp0';
  }

  @override
  String get start => 'Oyunu başlat';

  @override
  String get you => 'Sen';

  @override
  String get computer => 'Bilgisayar';

  @override
  String get light => 'Açık';

  @override
  String get dark => 'Koyu';

  @override
  String get roll => 'Zar at';

  @override
  String get doubleIt => 'Katla';

  @override
  String get undo => 'Geri al';

  @override
  String get done => 'Tamam';

  @override
  String get hint => 'İpucu';

  @override
  String get autoFinish => 'Benim için bitir';

  @override
  String get thinking => 'Düşünüyor';

  @override
  String noMoves(String name) {
    return '$name: oynanacak hamle yok';
  }

  @override
  String startsFirst(String name) {
    return '$name: ilk hamle';
  }

  @override
  String doubleOffer(String name, int n) {
    return '$name: $n katına çıkılsın mı?';
  }

  @override
  String doubleOfferBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sayı',
      one: '$n sayı',
    );
    return 'Kabul edip iki kat sayıya oyna ya da çekil ve $_temp0 kaybet.';
  }

  @override
  String get take => 'Kabul et';

  @override
  String get drop => 'Çekil';

  @override
  String get doubleTaken => 'Katlama kabul edildi';

  @override
  String get youWin => 'Kazandın';

  @override
  String get youLose => 'Bilgisayar kazandı';

  @override
  String sideWins(String name) {
    return '$name kazandı';
  }

  @override
  String get winGammon => 'Mars';

  @override
  String get winBackgammon => 'Üç katlı mars';

  @override
  String get winMars => 'Mars';

  @override
  String get nextGame => 'Sonraki oyun';

  @override
  String get rematch => 'Tekrar oyna';

  @override
  String get home => 'Ana sayfa';

  @override
  String get accuracy => 'Hamle isabeti';

  @override
  String get diceLuck => 'Zar şansı';

  @override
  String get rating => 'Puan';

  @override
  String get resign => 'Oyunu bırak';

  @override
  String get resignBody => 'Bu oyunu kaybedeceksin.';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get crawford => 'Crawford oyunu: katlama yok';

  @override
  String matchTo(int n) {
    return '$n sayılık maç';
  }

  @override
  String pips(int n) {
    return 'Pip $n';
  }

  @override
  String get boards => 'Tahtalar';

  @override
  String get boardWalnut => 'Ceviz';

  @override
  String get boardEmerald => 'Zümrüt';

  @override
  String get boardCarpet => 'Halı';

  @override
  String get boardTuff => 'Tüf taşı';

  @override
  String get boardMidnight => 'Gece yarısı';

  @override
  String unlockWins(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n galibiyet sonra açılır',
      one: '$n galibiyet sonra açılır',
    );
    return '$_temp0';
  }

  @override
  String get inUse => 'Kullanımda';

  @override
  String get useBoard => 'Bu tahtayı kullan';

  @override
  String get premium => 'Premium';

  @override
  String get premiumTitle => 'Sınırsız oyna';

  @override
  String get premiumNoAds => 'Hiç reklam yok';

  @override
  String get premiumBoards => 'Bütün tahtalar hemen açık';

  @override
  String get premiumHints => 'Sınırsız ipucu';

  @override
  String get premiumOnce => 'Tek ödeme. Abonelik yok.';

  @override
  String buyFor(String price) {
    return 'Premium al: $price';
  }

  @override
  String get restore => 'Satın alımı geri yükle';

  @override
  String get nothingToRestore => 'Bu Google hesabında satın alım bulunamadı.';

  @override
  String get storeUnavailable =>
      'Google Play şu anda kullanılamıyor. Bağlantını kontrol edip tekrar dene.';

  @override
  String get premiumActive => 'Premium etkin. Teşekkürler!';

  @override
  String get hintsGone => 'Bugünkü ipuçları bitti';

  @override
  String get hintsGoneBody => 'Yarın 3 yeni ipucu gelecek.';

  @override
  String get watchAd => 'Reklam izle, 3 ipucu al';

  @override
  String get adUnavailable =>
      'Şu anda reklam yok. Bir dakika sonra tekrar dene.';

  @override
  String get statistics => 'İstatistikler';

  @override
  String get bestRating => 'En yüksek puan';

  @override
  String get winStreak => 'Galibiyet serisi';

  @override
  String get bestStreak => 'En iyi seri';

  @override
  String get bestDaily => 'En uzun günlük seri';

  @override
  String get matches => 'Bilgisayara karşı maçlar';

  @override
  String wonOf(int won, int lost) {
    return '$won galibiyet, $lost yenilgi';
  }

  @override
  String get diceChart => 'Her sayı ne sıklıkta geldi';

  @override
  String get diceExpected =>
      'Çizgi %16,7: adil zarların zamanla ulaştığı oran.';

  @override
  String diceRolls(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n atış',
      one: '$n atış',
    );
    return '$_temp0';
  }

  @override
  String diceDoubles(String share) {
    return 'çift: $share';
  }

  @override
  String get noStats =>
      'İstatistikleri görmek için bilgisayara karşı bir oyun bitir.';

  @override
  String get resetStats => 'İstatistikleri sıfırla';

  @override
  String get resetBody =>
      'Puan, sonuçlar ve zar sayımı silinir. Açtığın tahtalar açık kalır.';

  @override
  String get reset => 'Sıfırla';

  @override
  String get fairDice => 'Adil zar';

  @override
  String get fairIntro =>
      'Bu oyunun bütün zarları ilk hamleden önce belirlendi. Bilgisayar yalnızca masadaki zarları görür.';

  @override
  String get fairCommit => 'Parmak izi (anahtarın SHA-256 değeri)';

  @override
  String get fairKey => 'Anahtar';

  @override
  String get fairKeyHidden => 'Oyun bitince gösterilir';

  @override
  String get fairHow =>
      'Kontrol: anahtarın SHA-256 değeri parmak iziyle aynı olmalı. n. atış, \"anahtar:n\" metninin SHA-256 değerinden gelir: 252\'den küçük ilk iki baytı al, her birini 6\'ya böl ve kalana 1 ekle.';

  @override
  String get copy => 'Kopyala';

  @override
  String get copied => 'Kopyalandı';

  @override
  String get checkDice => 'Zarları kontrol et';

  @override
  String get howToPlay => 'Nasıl oynanır';

  @override
  String get settings => 'Ayarlar';

  @override
  String get language => 'Dil';

  @override
  String get systemLanguage => 'Telefonla aynı';

  @override
  String get sound => 'Ses';

  @override
  String get haptics => 'Titreşim';

  @override
  String get speed => 'Oyun hızı';

  @override
  String get speedSlow => 'Yavaş';

  @override
  String get speedNormal => 'Normal';

  @override
  String get speedFast => 'Hızlı';

  @override
  String get oneTap => 'Tek dokunuşla hamle';

  @override
  String get oneTapBody =>
      'İlk zarı oynamak için pula dokun. Zarların yerini değiştirmek için zarlara dokun. Sürüklemek her zaman mümkün.';

  @override
  String get autoRoll => 'Zarı otomatik at';

  @override
  String get autoForced => 'Zorunlu hamleleri otomatik oyna';

  @override
  String get autoConfirm => 'Eli otomatik bitir';

  @override
  String get showPips => 'Pip sayısını göster';

  @override
  String get adPrivacy => 'Reklam gizlilik seçenekleri';

  @override
  String get privacyPolicy => 'Gizlilik politikası';

  @override
  String get fontLicences => 'Lisanslar';

  @override
  String get menu => 'Menü';

  @override
  String get close => 'Kapat';

  @override
  String get rulesGoalTitle => 'Amaç';

  @override
  String get rulesClassicGoal =>
      '15 pulun hepsini eve, yani sağ alt çeyreğe getir ve topla. İlk bitiren kazanır.';

  @override
  String get rulesMoveTitle => 'Hareket';

  @override
  String get rulesClassicMove =>
      'Her zar bir pulu oynatır. Çift gelirse dört kez oynanır. Rakibin iki veya daha fazla pulunun olduğu haneye giremezsin. İki zarı da oynayabiliyorsan oynamalısın; yalnızca biri oluyorsa büyüğünü oyna.';

  @override
  String get rulesHitTitle => 'Kırmak';

  @override
  String get rulesClassicHit =>
      'Rakibin tek kalan puluna gelirsen onu kırarsın. Kırık pul senin evinden girmeden rakip başka pul oynayamaz.';

  @override
  String get rulesOffTitle => 'Toplamak';

  @override
  String get rulesOff =>
      'Bütün pulların evdeyse zar, o hanedeki pulu toplar. O hane ve gerisi boşsa en uzaktaki dolu haneden al.';

  @override
  String get rulesScoreTitle => 'Sayı';

  @override
  String get rulesClassicScore =>
      'Galibiyet 1 sayıdır. Rakip hiç pul toplamadıysa 2 (mars), ayrıca kırık pulu ya da senin evinde pulu varsa 3 sayıdır. Zar atmadan önce sayıyı katlamayı önerebilirsin.';

  @override
  String get rulesNardyGoal =>
      '15 pulun hepsi tek hanede, başta başlar. Onları tahtanın çevresinden eve getir ve ilk toplayan sen ol.';

  @override
  String get rulesNardyMove =>
      'İki taraf da saat yönünün tersine oynar. Her elde baştan tek pul çıkar; ilk elde 3-3, 4-4 veya 6-6 gelirse iki pul çıkabilir.';

  @override
  String get rulesBlockTitle => 'Kapatmak';

  @override
  String get rulesNardyBlock =>
      'Kırmak yok: bir haneyi tek pul bile tutar. Rakibin en az bir pulu önüne geçmeden üst üste altı haneyi kapatamazsın.';

  @override
  String get rulesNardyScore =>
      'Galibiyet 1 sayı, rakip hiç pul toplamadıysa 2 (mars). Katlama zarı yok.';
}
