import 'package:shared_preferences/shared_preferences.dart';

import '../data/categories.dart';
import '../data/words_en.dart';

/// Persistent player stats + daily streak, backed by SharedPreferences.
///
/// Call [init] once at startup before reading any values.
class StatsService {
  StatsService._();

  static late SharedPreferences _prefs;

  static const _kPlayed = 'stats_played';
  static const _kWins = 'stats_wins';
  static const _kCurStreak = 'daily_cur_streak';
  static const _kMaxStreak = 'daily_max_streak';
  static const _kLastDaily = 'daily_last_date'; // yyyymmdd of last completed
  static const _kLastDailyWon = 'daily_last_won';
  static const _kDistPrefix = 'stats_dist_'; // + attempt count (1..max)

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ---- Gameplay language ----

  static WordLang get gameLang =>
      _prefs.getString('game_lang') == 'ar' ? WordLang.ar : WordLang.en;

  static Future<void> setGameLang(WordLang lang) =>
      _prefs.setString('game_lang', lang.name);

  static bool get soundOn => _prefs.getBool('sound_on') ?? true;

  static Future<void> setSoundOn(bool v) => _prefs.setBool('sound_on', v);

  static bool get musicOn => _prefs.getBool('music_on') ?? true;

  static Future<void> setMusicOn(bool v) => _prefs.setBool('music_on', v);

  // ---- Theme ----

  /// Index into the accent palette (see ThemeService).
  static int get accentIndex => _prefs.getInt('accent_index') ?? 0;

  static Future<void> setAccentIndex(int i) => _prefs.setInt('accent_index', i);

  /// 0 = system, 1 = light, 2 = dark.
  static int get themeModeIndex => _prefs.getInt('theme_mode') ?? 0;

  static Future<void> setThemeModeIndex(int i) =>
      _prefs.setInt('theme_mode', i);

  // ---- Coins ----

  static int get coins => _prefs.getInt('coins') ?? 100;

  static Future<void> addCoins(int n) async =>
      _prefs.setInt('coins', coins + n);

  /// Spend [n] coins if affordable; returns true on success.
  static Future<bool> spendCoins(int n) async {
    if (coins < n) return false;
    await _prefs.setInt('coins', coins - n);
    return true;
  }

  // ---- First-run flag (How to Play) ----

  static bool get tutorialSeen => _prefs.getBool('tutorial_seen') ?? false;

  static Future<void> setTutorialSeen() => _prefs.setBool('tutorial_seen', true);

  // ---- Overall stats ----

  static int get gamesPlayed => _prefs.getInt(_kPlayed) ?? 0;
  static int get gamesWon => _prefs.getInt(_kWins) ?? 0;
  static int get winRate =>
      gamesPlayed == 0 ? 0 : ((gamesWon / gamesPlayed) * 100).round();

  /// Guess distribution: map of attempt-count -> games won in that many tries.
  static Map<int, int> get distribution {
    final m = <int, int>{};
    for (var i = 1; i <= kMaxPossibleGuesses; i++) {
      m[i] = _prefs.getInt('$_kDistPrefix$i') ?? 0;
    }
    return m;
  }

  // ---- Daily streak ----

  static int get currentStreak => _prefs.getInt(_kCurStreak) ?? 0;
  static int get maxStreak => _prefs.getInt(_kMaxStreak) ?? 0;

  /// yyyymmdd integer for a date (local time).
  static int dateKey(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

  static bool isDailyDoneToday(DateTime now) =>
      _prefs.getInt(_kLastDaily) == dateKey(now);

  static bool get lastDailyWon => _prefs.getBool(_kLastDailyWon) ?? false;

  // ---- Play mode (single random mode) ----

  static int get playSolved => _prefs.getInt('play_solved') ?? 0;

  static Future<void> incrementPlaySolved() async {
    await _prefs.setInt('play_solved', playSolved + 1);
  }

  // ---- Journey progress (per category + language) ----

  static String _journeyKey(String categoryId, WordLang lang) =>
      'journey_${lang.name}_$categoryId';

  /// Index of the next word to play in a category (0-based).
  static int journeyLevel(String categoryId, WordLang lang) =>
      _prefs.getInt(_journeyKey(categoryId, lang)) ?? 0;

  static Future<void> setJourneyLevel(
    String categoryId,
    WordLang lang,
    int level,
  ) async {
    await _prefs.setInt(_journeyKey(categoryId, lang), level);
  }

  /// Record the result of any finished game. [attempts] only matters on a win.
  static Future<void> recordGame({
    required bool won,
    required int attempts,
  }) async {
    await _prefs.setInt(_kPlayed, gamesPlayed + 1);
    if (won) {
      await _prefs.setInt(_kWins, gamesWon + 1);
      final key = '$_kDistPrefix$attempts';
      await _prefs.setInt(key, (_prefs.getInt(key) ?? 0) + 1);
    }
  }

  /// Record the daily-challenge result and update the streak.
  ///
  /// Streak rules: a win the day after the last completed daily continues the
  /// streak; a gap of more than one day resets it; a loss breaks it.
  static Future<void> recordDaily({
    required bool won,
    required int attempts,
    required DateTime now,
  }) async {
    await recordGame(won: won, attempts: attempts);

    final todayKey = dateKey(now);
    final lastKey = _prefs.getInt(_kLastDaily);
    final yesterdayKey = dateKey(now.subtract(const Duration(days: 1)));

    int newStreak;
    if (!won) {
      newStreak = 0;
    } else if (lastKey == yesterdayKey) {
      newStreak = currentStreak + 1;
    } else {
      newStreak = 1; // first daily, or a gap — start fresh
    }

    await _prefs.setInt(_kCurStreak, newStreak);
    if (newStreak > maxStreak) {
      await _prefs.setInt(_kMaxStreak, newStreak);
    }
    await _prefs.setInt(_kLastDaily, todayKey);
    await _prefs.setBool(_kLastDailyWon, won);
  }
}
