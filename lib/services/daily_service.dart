import '../data/categories.dart';
import '../data/words_ar.dart';

/// Picks the Daily Challenge word deterministically from the date, so every
/// player worldwide gets the same secret word on the same calendar day.
class DailyService {
  DailyService._();

  /// Reference epoch for counting days. Arbitrary but fixed.
  static final DateTime _epoch = DateTime(2024, 1, 1);

  /// Stable, sorted daily pools (themed, so every daily word has a clue).
  static final List<String> _arPool = [...kAllPlayWordsAr]..sort();
  static final List<String> _enPool = [...kAllPlayWords]..sort();

  /// Whole days between [_epoch] and the local date of [now].
  static int dayNumber(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return today.difference(_epoch).inDays;
  }

  /// Deterministic answer for the given date and language. A linear-congruential
  /// scramble of the day number spreads picks across the list so consecutive
  /// days don't give adjacent words.
  static String wordFor(DateTime now, [WordLang lang = WordLang.en]) {
    final pool = lang == WordLang.ar ? _arPool : _enPool;
    final d = dayNumber(now);
    final scrambled = (d * 1103515245 + 12345) & 0x7fffffff;
    return pool[scrambled % pool.length];
  }

  /// Human-readable label, e.g. "Daily #842".
  static String label(DateTime now) => 'Daily #${dayNumber(now)}';
}
