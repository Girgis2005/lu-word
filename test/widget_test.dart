import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lu_word/config/difficulty.dart';
import 'package:lu_word/data/arabic.dart';
import 'package:lu_word/data/categories.dart';
import 'package:lu_word/data/clues.dart';
import 'package:lu_word/data/crossword_data.dart';
import 'package:lu_word/data/words_ar.dart';
import 'package:lu_word/data/words_en.dart';
import 'package:lu_word/models/game_state.dart';
import 'package:lu_word/models/math_cross.dart';

void main() {
  group('evaluateGuess', () {
    test('all correct', () {
      final r = evaluateGuess('apple', 'apple');
      expect(r.every((x) => x.status == LetterStatus.correct), isTrue);
    });

    test('all absent', () {
      final r = evaluateGuess('crumb', 'gipsy'.replaceAll('i', 'i'));
      // 'crumb' vs 'gipsy' share no letters
      final r2 = evaluateGuess('crumb', 'voids');
      expect(r2.every((x) => x.status == LetterStatus.absent), isTrue);
      expect(r.length, 5);
    });

    test('present vs absent positions', () {
      // guess 'alert' against 'later': a,l,e,r,t all present (none aligned)
      final r = evaluateGuess('alert', 'great');
      // g r e a t  vs  a l e r t
      // a -> present (a in answer at pos3, not pos0)
      // l -> absent (no l in great)
      // e -> correct (pos2)
      // r -> present (r at pos1)
      // t -> correct (pos4)
      expect(r[0].status, LetterStatus.present);
      expect(r[1].status, LetterStatus.absent);
      expect(r[2].status, LetterStatus.correct);
      expect(r[3].status, LetterStatus.present);
      expect(r[4].status, LetterStatus.correct);
    });

    test('duplicate letters do not over-count', () {
      // guess 'eerie' vs answer 'there': answer has 2 e's.
      // e(0): present, e(1): correct? let's just assert e count lit <= 2.
      final r = evaluateGuess('eerie', 'there');
      final lit = r
          .where((x) =>
              x.letter == 'e' &&
              (x.status == LetterStatus.correct ||
                  x.status == LetterStatus.present))
          .length;
      expect(lit, lessThanOrEqualTo(2));
    });
  });

  group('isValidGuess', () {
    test('rejects wrong length for the requested slot', () {
      expect(isValidGuess('cat', 5), isFalse);
    });

    test('accepts a known 5-letter word', () {
      expect(isValidGuess('apple', 5), isTrue);
    });

    test('accepts words at other lengths', () {
      expect(isValidGuess('cat', 3), isTrue);
      expect(isValidGuess('love', 4), isTrue);
      expect(isValidGuess('animal', 6), isTrue);
    });
  });

  group('word data integrity', () {
    test('every word matches its length key', () {
      kAnswersByLength.forEach((len, words) {
        for (final w in words) {
          expect(w.length, len, reason: '"$w" is not $len letters');
          expect(w, w.toLowerCase(), reason: '"$w" must be lowercase');
        }
      });
    });

    test('triesFor scales with length', () {
      expect(triesFor(3), 4);
      expect(triesFor(6), 7);
    });
  });

  group('categories', () {
    test('every category word is 3-6 letters and lowercase', () {
      for (final c in kCategories) {
        for (final w in c.wordsEn) {
          expect(w.length, inInclusiveRange(3, 6), reason: '"$w" in ${c.id}');
          expect(w, w.toLowerCase(), reason: '"$w" must be lowercase');
        }
      }
    });

    test('registered category words become valid guesses', () {
      registerCategoryWords();
      // A themed answer must be typeable by the player.
      expect(isValidGuess('soccer', 6), isTrue);
      expect(isValidGuess('latte', 5), isTrue);
      expect(isValidGuess('owl', 3), isTrue);
    });

    test('journey order is deterministic and easy-to-hard', () {
      final a = journeyWords('sports', WordLang.en);
      final b = journeyWords('sports', WordLang.en);
      expect(a, b); // deterministic
      for (var i = 1; i < a.length; i++) {
        expect(a[i].length, greaterThanOrEqualTo(a[i - 1].length));
      }
    });
  });

  group('play mode + clues', () {
    test('play pool is non-empty and deduped', () {
      expect(kAllPlayWords, isNotEmpty);
      expect(kAllPlayWords.length, kAllPlayWords.toSet().length);
    });

    test('every play word has a field/category', () {
      for (final w in kAllPlayWords) {
        expect(categoryOfWord(w), isNotNull, reason: '"$w" has no category');
      }
    });

    test('every clue key is a real play word (catches typos)', () {
      for (final key in kClues.keys) {
        expect(kAllPlayWords.contains(key), isTrue,
            reason: '"$key" has a clue but is not a play word');
      }
    });
  });

  group('crossword', () {
    test('every authored slot has a real clue (no fallback) and length >= 2', () {
      for (final p in buildCrosswords()) {
        expect(p.slots, isNotEmpty);
        for (final s in p.slots) {
          expect(s.length, greaterThanOrEqualTo(2));
          expect(s.clue.startsWith('('), isFalse,
              reason: '${s.answer} has no written clue');
        }
      }
    });

    test('generated English puzzles are valid (every slot is a clued word)', () {
      final r = Random(11);
      for (final d in Difficulty.values) {
        for (var i = 0; i < 12; i++) {
          final p = generateCrossword(crosswordTargetWords(d), WordLang.en, r);
          expect(p.slots.length, greaterThanOrEqualTo(2));
          for (final s in p.slots) {
            expect(s.length, greaterThanOrEqualTo(2));
            expect(s.clue.startsWith('('), isFalse,
                reason: '${s.answer} unclued in generated puzzle');
          }
        }
      }
    });

    test('generated Arabic puzzles are valid (every slot is a clued word)', () {
      final r = Random(3);
      for (final d in Difficulty.values) {
        for (var i = 0; i < 10; i++) {
          final p = generateCrossword(
              crosswordTargetWords(d, WordLang.ar), WordLang.ar, r);
          expect(p.slots, isNotEmpty);
          for (final s in p.slots) {
            expect(s.length, greaterThanOrEqualTo(2));
            expect(s.clue.startsWith('('), isFalse,
                reason: '${s.answer} unclued in generated Arabic puzzle');
          }
        }
      }
    });
  });

  group('arabic', () {
    test('every Arabic word is canonical and 3-6 letters with a clue', () {
      for (final entry in kArabicByCategory.entries) {
        entry.value.forEach((word, clue) {
          expect(word.length, inInclusiveRange(3, 6),
              reason: '"$word" wrong length');
          expect(isCanonicalArabic(word), isTrue,
              reason: '"$word" has a non-canonical letter');
          expect(clue.trim(), isNotEmpty, reason: '"$word" has no clue');
        });
      }
    });

    test('Arabic pool + lookups are consistent', () {
      expect(kAllPlayWordsAr, isNotEmpty);
      for (final w in kAllPlayWordsAr) {
        expect(arabicCategoryId(w), isNotNull);
        expect(arabicClue(w), isNotNull);
        expect(categoryOfWord(w, WordLang.ar), isNotNull);
      }
    });

    test('normalizer maps variants to canonical', () {
      expect(normalizeArabic('أإآ'), 'ااا');
      expect(normalizeArabic('مى'), 'مي');
    });
  });

  group('math cross', () {
    test('interlocking puzzles: blanks have solutions matching the grid', () {
      final r = Random(7);
      for (final d in Difficulty.values) {
        for (var i = 0; i < 12; i++) {
          final p = generateMathPuzzle(d, r);
          expect(p.blanks, isNotEmpty);
          expect(p.grid.length, p.rows);
          // Each blank's solution equals that cell's true value.
          for (final id in p.blanks) {
            final parts = id.split(',').map(int.parse).toList();
            final cell = p.grid[parts[0]][parts[1]];
            expect(cell, isNotNull);
            expect(cell!.blank, isTrue);
            expect(p.solution[id], cell.value);
            expect(p.solution[id], greaterThanOrEqualTo(0));
          }
        }
      }
    });
  });
}
