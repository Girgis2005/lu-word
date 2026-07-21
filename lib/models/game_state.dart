import '../data/words_en.dart';

/// Feedback state for a single letter in a guess.
enum LetterStatus {
  /// Not yet evaluated (letter typed but row not submitted).
  empty,

  /// Letter is in the word and in the correct position.
  correct,

  /// Letter is in the word but in a different position.
  present,

  /// Letter is not in the word at all.
  absent,
}

/// One evaluated letter: the character plus its feedback status.
class LetterResult {
  final String letter;
  final LetterStatus status;

  const LetterResult(this.letter, this.status);
}

/// Overall game outcome.
enum GameStatus { playing, won, lost }

/// Pure evaluation of a guess against the answer, with correct handling of
/// duplicate letters (the classic two-pass Wordle algorithm).
///
/// Pass 1 marks exact matches and consumes those letters from a tally.
/// Pass 2 marks remaining letters as [present] only while the answer still has
/// an unconsumed copy — otherwise [absent]. This prevents, e.g., guessing
/// "EERIE" against "THERE" from lighting up more E's than the answer contains.
List<LetterResult> evaluateGuess(String guess, String answer) {
  guess = guess.toLowerCase();
  answer = answer.toLowerCase();

  final result = List<LetterResult>.filled(
    guess.length,
    const LetterResult('', LetterStatus.absent),
  );

  // Tally of unconsumed answer letters.
  final remaining = <String, int>{};
  for (final c in answer.split('')) {
    remaining[c] = (remaining[c] ?? 0) + 1;
  }

  // Pass 1: exact matches.
  for (var i = 0; i < guess.length; i++) {
    final g = guess[i];
    if (i < answer.length && g == answer[i]) {
      result[i] = LetterResult(g, LetterStatus.correct);
      remaining[g] = remaining[g]! - 1;
    }
  }

  // Pass 2: present vs absent for the rest.
  for (var i = 0; i < guess.length; i++) {
    if (result[i].status == LetterStatus.correct) continue;
    final g = guess[i];
    if ((remaining[g] ?? 0) > 0) {
      result[i] = LetterResult(g, LetterStatus.present);
      remaining[g] = remaining[g]! - 1;
    } else {
      result[i] = LetterResult(g, LetterStatus.absent);
    }
  }

  return result;
}

/// Returns true if [word] is an accepted guess for the given [length]
/// (correct length + present in that length's dictionary).
bool isValidGuess(String word, int length) {
  if (word.length != length) return false;
  final set = kValidByLength[length];
  return set != null && set.contains(word.toLowerCase());
}

/// Merge two statuses for keyboard coloring, keeping the "best" one.
/// correct > present > absent > empty. A key never downgrades once green.
LetterStatus bestStatus(LetterStatus a, LetterStatus b) {
  int rank(LetterStatus s) {
    switch (s) {
      case LetterStatus.correct:
        return 3;
      case LetterStatus.present:
        return 2;
      case LetterStatus.absent:
        return 1;
      case LetterStatus.empty:
        return 0;
    }
  }

  return rank(a) >= rank(b) ? a : b;
}
