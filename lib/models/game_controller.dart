import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/arabic.dart';
import '../data/categories.dart';
import '../data/words_en.dart';
import 'game_state.dart';

/// Holds and mutates the state of a single game (one secret word).
///
/// UI listens via [ChangeNotifier]; all rules live here so the screen stays
/// a thin view. Word length is derived from [answer], and the number of
/// allowed guesses scales with it ([triesFor]).
class GameController extends ChangeNotifier {
  GameController({required this.answer, this.lang = WordLang.en})
      : wordLength = answer.length,
        maxGuesses = triesFor(answer.length);

  /// The secret word (lowercase).
  final String answer;

  /// Gameplay language (affects help-message wording + hint alphabet).
  final WordLang lang;

  bool get _ar => lang == WordLang.ar;
  String _t(String en, String ar) => _ar ? ar : en;

  /// Length of the secret word (3..6).
  final int wordLength;

  /// Number of attempts allowed for this word.
  final int maxGuesses;

  /// Submitted rows, each a list of evaluated letters.
  final List<List<LetterResult>> board = [];

  /// The row currently being typed (not yet submitted).
  String currentGuess = '';

  GameStatus status = GameStatus.playing;

  /// Best-known status per keyboard letter, for key coloring.
  final Map<String, LetterStatus> keyStatuses = {};

  /// Positions whose correct letter has been revealed by the video reward,
  /// shown as a faint ghost in the active row. position -> letter.
  final Map<int, String> revealed = {};

  /// A "clue word" surfaced by a hint, shown above the grid until next submit.
  String? clueWord;

  /// Transient message (e.g. "Not in word list") shown by the UI as a toast.
  String? flashMessage;

  /// Set true for one notify cycle when an invalid guess is submitted, so the
  /// UI can play a shake animation on the active row.
  bool shake = false;

  int hintsUsed = 0;
  int revealsUsed = 0;

  final Random _rng = Random();

  int get attemptsUsed => board.length;
  bool get isOver => status != GameStatus.playing;
  bool get isWin => status == GameStatus.won;

  void addLetter(String letter) {
    if (isOver) return;
    if (currentGuess.length >= wordLength) return;
    currentGuess += letter.toLowerCase();
    notifyListeners();
  }

  /// Set the whole guess from raw native-keyboard text: normalize, keep only
  /// valid letters, and trim to [wordLength]. Used with the device keyboard.
  void setGuess(String raw) {
    if (isOver) return;
    var v = _ar ? normalizeArabic(raw) : raw.toLowerCase();
    final allowed = _ar ? kArabicLetters : 'abcdefghijklmnopqrstuvwxyz';
    v = v.split('').where(allowed.contains).join();
    if (v.length > wordLength) v = v.substring(0, wordLength);
    currentGuess = v;
    notifyListeners();
  }

  void removeLetter() {
    if (isOver) return;
    if (currentGuess.isEmpty) return;
    currentGuess = currentGuess.substring(0, currentGuess.length - 1);
    notifyListeners();
  }

  void submit() {
    if (isOver) return;

    if (currentGuess.length < wordLength) {
      _flash(_t('Not enough letters', 'حروف ناقصة'));
      return;
    }
    if (!isValidGuess(currentGuess, wordLength)) {
      _flash(_t('Not in word list', 'الكلمة مش موجودة'));
      return;
    }

    final results = evaluateGuess(currentGuess, answer);
    board.add(results);
    clueWord = null; // clue is consumed once you actually guess

    // Update keyboard coloring.
    for (final r in results) {
      final prev = keyStatuses[r.letter] ?? LetterStatus.empty;
      keyStatuses[r.letter] = bestStatus(prev, r.status);
    }

    if (currentGuess == answer) {
      status = GameStatus.won;
    } else if (board.length >= maxGuesses) {
      status = GameStatus.lost;
    }

    currentGuess = '';
    notifyListeners();
  }

  // ---- Help: hint (free-ish, random behavior) ----

  /// Performs one of three random hint behaviors and returns a message for the
  /// UI to display. Falls back gracefully if a behavior isn't applicable.
  String useHint() {
    if (isOver) return '';
    hintsUsed++;
    switch (_rng.nextInt(3)) {
      case 0:
        return _clueWordHint();
      case 1:
        return _greyLetterHint();
      default:
        return _duplicateHint();
    }
  }

  /// Shows another valid word that has exactly ONE letter in the right spot —
  /// the player must deduce which. Indirect but unique.
  String _clueWordHint() {
    final set = kValidByLength[wordLength];
    if (set != null) {
      final candidates = set
          .where((w) => w != answer && _correctPositions(w) == 1)
          .toList();
      if (candidates.isNotEmpty) {
        final pick = candidates[_rng.nextInt(candidates.length)];
        clueWord = _ar ? pick : pick.toUpperCase();
        notifyListeners();
        return _t(
          'Clue: $clueWord — one letter is in its correct spot',
          'كلمة دليل: $clueWord — حرف واحد في مكانه الصح',
        );
      }
    }
    return _greyLetterHint(); // fallback
  }

  /// Greys out a keyboard letter that is NOT in the word.
  String _greyLetterHint() {
    final alphabet = _ar ? kArabicLetters : 'abcdefghijklmnopqrstuvwxyz';
    final inWord = answer.split('').toSet();
    final candidates = alphabet.split('').where((c) {
      final known = keyStatuses[c] ?? LetterStatus.empty;
      return !inWord.contains(c) && known == LetterStatus.empty;
    }).toList();
    if (candidates.isEmpty) return _duplicateHint();
    final c = candidates[_rng.nextInt(candidates.length)];
    keyStatuses[c] = LetterStatus.absent;
    notifyListeners();
    final disp = _ar ? c : c.toUpperCase();
    return _t("Hint: '$disp' is not in the word", 'تلميح: حرف $disp مش في الكلمة');
  }

  /// Tells the player whether the word contains a repeated letter.
  String _duplicateHint() {
    final counts = <String, int>{};
    for (final ch in answer.split('')) {
      counts[ch] = (counts[ch] ?? 0) + 1;
    }
    final hasDup = counts.values.any((v) => v > 1);
    return hasDup
        ? _t('Hint: the word has a repeated letter', 'تلميح: في الكلمة حرف متكرر')
        : _t('Hint: no letter repeats in this word', 'تلميح: مفيش حرف متكرر في الكلمة');
  }

  int _correctPositions(String w) {
    var c = 0;
    final n = w.length < wordLength ? w.length : wordLength;
    for (var i = 0; i < n; i++) {
      if (w[i] == answer[i]) c++;
    }
    return c;
  }

  // ---- Help: reveal a letter (rewarded video) ----

  /// Reveals one correct letter in its position. Returns a message for the UI.
  /// (AdMob not wired yet — the caller currently grants this directly.)
  String useReveal() {
    if (isOver) return '';
    final taken = <int>{...revealed.keys};
    for (final row in board) {
      for (var i = 0; i < row.length; i++) {
        if (row[i].status == LetterStatus.correct) taken.add(i);
      }
    }
    final open = [
      for (var i = 0; i < wordLength; i++)
        if (!taken.contains(i)) i
    ];
    if (open.isEmpty) {
      return _t('All letters already revealed!', 'كل الحروف ظهرت بالفعل');
    }
    final pos = open[_rng.nextInt(open.length)];
    final letter = answer[pos];
    revealed[pos] = letter;
    keyStatuses[letter] =
        bestStatus(keyStatuses[letter] ?? LetterStatus.empty, LetterStatus.correct);
    revealsUsed++;
    notifyListeners();
    final disp = _ar ? letter : letter.toUpperCase();
    return _t(
      "Revealed: letter ${pos + 1} is '$disp'",
      'الحرف رقم ${pos + 1} هو $disp',
    );
  }

  void _flash(String message) {
    flashMessage = message;
    shake = true;
    notifyListeners();
  }

  /// Called by the UI once it has consumed [flashMessage] / [shake].
  void clearTransient() {
    flashMessage = null;
    shake = false;
  }
}
