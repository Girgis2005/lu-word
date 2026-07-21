import 'dart:math';

import '../config/difficulty.dart';
import 'categories.dart';
import 'clues.dart';
import 'words_ar.dart';

/// A single across/down entry in a crossword.
class CrossSlot {
  CrossSlot({
    required this.number,
    required this.across,
    required this.row,
    required this.col,
    required this.answer,
    required this.clue,
  });

  final int number;
  final bool across;
  final int row;
  final int col;
  final String answer; // uppercase
  final String clue;

  int get length => answer.length;

  /// All (row, col) cells this slot covers.
  List<List<int>> get cells => [
        for (var i = 0; i < length; i++)
          across ? [row, col + i] : [row + i, col],
      ];
}

/// A parsed crossword: the solution grid, the per-cell numbers, and the slots.
class CrossPuzzle {
  CrossPuzzle({
    required this.size,
    required this.solution,
    required this.numbers,
    required this.slots,
  });

  final int size;
  final List<List<String>> solution; // '#' block, else uppercase letter
  final List<List<int>> numbers; // 0 = no number
  final List<CrossSlot> slots;

  bool isBlock(int r, int c) => solution[r][c] == '#';
}

/// Raw puzzle layouts. '#' = block; letters = solution. All across/down runs of
/// length >= 2 must be real words with clues (guarded by a unit test).
const List<List<String>> kCrosswordLayouts = [
  [
    'WATER',
    'I###O',
    'N###C',
    'D###K',
    '#####',
  ],
  [
    '##P#E',
    '##E#A',
    'WATER',
    '##A##',
    '##L##',
  ],
  [
    'SHARK',
    'N####',
    'O####',
    'WHALE',
    '#####',
  ],
];

/// Build a [CrossPuzzle] from a raw layout, deriving slots + numbering and
/// pulling each slot's clue from [kClues].
CrossPuzzle parseCrossword(List<String> rows, [WordLang lang = WordLang.en]) {
  final size = rows.length;
  final grid = [for (final r in rows) r.split('')];

  bool isLetter(int r, int c) =>
      r >= 0 && r < size && c >= 0 && c < size && grid[r][c] != '#';

  final numbers = [for (var r = 0; r < size; r++) List<int>.filled(size, 0)];
  final slots = <CrossSlot>[];
  var counter = 0;

  String runWord(int r, int c, bool across) {
    final sb = StringBuffer();
    var rr = r, cc = c;
    while (isLetter(rr, cc)) {
      sb.write(grid[rr][cc]);
      if (across) {
        cc++;
      } else {
        rr++;
      }
    }
    return sb.toString();
  }

  String clueFor(String answer) {
    final c = lang == WordLang.ar
        ? arabicClue(answer)
        : writtenClue(answer.toLowerCase());
    return c ?? '($answer)';
  }

  for (var r = 0; r < size; r++) {
    for (var c = 0; c < size; c++) {
      if (!isLetter(r, c)) continue;
      final startsAcross = !isLetter(r, c - 1) && isLetter(r, c + 1);
      final startsDown = !isLetter(r - 1, c) && isLetter(r + 1, c);
      if (startsAcross || startsDown) {
        numbers[r][c] = ++counter;
      }
      if (startsAcross) {
        final w = runWord(r, c, true);
        slots.add(CrossSlot(
          number: numbers[r][c],
          across: true,
          row: r,
          col: c,
          answer: w,
          clue: clueFor(w),
        ));
      }
      if (startsDown) {
        final w = runWord(r, c, false);
        slots.add(CrossSlot(
          number: numbers[r][c],
          across: false,
          row: r,
          col: c,
          answer: w,
          clue: clueFor(w),
        ));
      }
    }
  }

  return CrossPuzzle(
    size: size,
    solution: grid,
    numbers: numbers,
    slots: slots,
  );
}

/// All authored fallback crossword puzzles.
List<CrossPuzzle> buildCrosswords() =>
    [for (final layout in kCrosswordLayouts) parseCrossword(layout)];

// ---------------------------------------------------------------------------
// Endless generator — builds fresh interlocking puzzles from clued words.
// Every output is validated (each run must be a clued word); invalid attempts
// are discarded, so correctness is guaranteed regardless of placement luck.
// ---------------------------------------------------------------------------

const int _genN = 18;

final List<String> _cluedWordsEn = kClues.keys
    .where((w) => w.length >= 3 && w.length <= 6)
    .map((w) => w.toUpperCase())
    .toList();

final List<String> _cluedWordsAr = [
  for (final m in kArabicByCategory.values)
    for (final w in m.keys)
      if (w.length >= 3 && w.length <= 6) w
];

List<String> _cluedWords(WordLang lang) =>
    lang == WordLang.ar ? _cluedWordsAr : _cluedWordsEn;

class _Placed {
  _Placed(this.word, this.row, this.col, this.across);
  final String word;
  final int row, col;
  final bool across;
}

/// Number of interlocking words to aim for, by difficulty. Arabic caps lower
/// (smaller vocabulary). Each difficulty is endless (puzzles are generated).
int crosswordTargetWords(Difficulty difficulty, [WordLang lang = WordLang.en]) {
  if (lang == WordLang.ar) {
    return switch (difficulty) {
      Difficulty.easy => 4,
      Difficulty.medium => 7,
      Difficulty.hard => 11,
      Difficulty.expert => 14,
    };
  }
  return switch (difficulty) {
    Difficulty.easy => 5,
    Difficulty.medium => 10,
    Difficulty.hard => 16,
    Difficulty.expert => 22,
  };
}

/// Generate an endless crossword with about [targetWords] interlocking words.
CrossPuzzle generateCrossword(int targetWords,
    [WordLang lang = WordLang.en, Random? rng]) {
  final r = rng ?? Random();
  final words = _cluedWords(lang);

  for (var attempt = 0; attempt < 600; attempt++) {
    final grid = [for (var i = 0; i < _genN; i++) List.filled(_genN, '#')];
    final placed = <_Placed>[];

    final w0 = words[r.nextInt(words.length)];
    final r0 = _genN ~/ 2;
    final c0 = (_genN - w0.length) ~/ 2;
    _write(grid, w0, r0, c0, true);
    placed.add(_Placed(w0, r0, c0, true));

    var guard = 0;
    while (placed.length < targetWords && guard++ < 2500) {
      final base = placed[r.nextInt(placed.length)];
      final bi = r.nextInt(base.word.length);
      final letter = base.word[bi];
      final cr = base.across ? base.row : base.row + bi;
      final cc = base.across ? base.col + bi : base.col;

      final cands =
          words.where((w) => w != base.word && w.contains(letter)).toList();
      if (cands.isEmpty) continue;
      final nw = cands[r.nextInt(cands.length)];
      final spots = [for (var i = 0; i < nw.length; i++) if (nw[i] == letter) i];
      final pi = spots[r.nextInt(spots.length)];
      final across = !base.across;
      final nr = across ? cr : cr - pi;
      final nc = across ? cc - pi : cc;

      if (_canPlace(grid, nw, nr, nc, across, cr, cc)) {
        _write(grid, nw, nr, nc, across);
        placed.add(_Placed(nw, nr, nc, across));
      }
    }

    if (placed.length < 2) continue;
    final rows = _trimSquare(grid);
    if (rows == null) continue;
    final puzzle = parseCrossword(rows, lang);
    if (_allSlotsClued(puzzle)) return puzzle;
  }

  // Fallback if generation struggles: English uses an authored layout; Arabic
  // builds a trivial single-word puzzle (a square grid, always valid + clued).
  if (lang == WordLang.ar) {
    final w = words[r.nextInt(words.length)];
    final n = w.length;
    final mid = n ~/ 2;
    final rows = [for (var i = 0; i < n; i++) i == mid ? w : '#' * n];
    return parseCrossword(rows, lang);
  }
  return parseCrossword(kCrosswordLayouts[r.nextInt(kCrosswordLayouts.length)]);
}

void _write(List<List<String>> g, String w, int r, int c, bool across) {
  for (var i = 0; i < w.length; i++) {
    if (across) {
      g[r][c + i] = w[i];
    } else {
      g[r + i][c] = w[i];
    }
  }
}

bool _inBounds(int r, int c) => r >= 0 && r < _genN && c >= 0 && c < _genN;

bool _canPlace(List<List<String>> g, String w, int r, int c, bool across,
    int crossR, int crossC) {
  // Cell before start and after end (along axis) must be a block.
  final beforeR = across ? r : r - 1;
  final beforeC = across ? c - 1 : c;
  final afterR = across ? r : r + w.length;
  final afterC = across ? c + w.length : c;
  if (_inBounds(beforeR, beforeC) && g[beforeR][beforeC] != '#') return false;
  if (_inBounds(afterR, afterC) && g[afterR][afterC] != '#') return false;

  for (var i = 0; i < w.length; i++) {
    final rr = across ? r : r + i;
    final cc = across ? c + i : c;
    if (!_inBounds(rr, cc)) return false;

    final isCross = rr == crossR && cc == crossC;
    if (isCross) {
      if (g[rr][cc] != w[i]) return false; // must match the existing letter
    } else {
      if (g[rr][cc] != '#') return false; // must be empty
      // Perpendicular neighbors must be blocks (no parallel side-runs).
      final p1r = across ? rr - 1 : rr;
      final p1c = across ? cc : cc - 1;
      final p2r = across ? rr + 1 : rr;
      final p2c = across ? cc : cc + 1;
      if (_inBounds(p1r, p1c) && g[p1r][p1c] != '#') return false;
      if (_inBounds(p2r, p2c) && g[p2r][p2c] != '#') return false;
    }
  }
  return true;
}

/// Trim to the bounding box and pad to a square; null if empty.
List<String>? _trimSquare(List<List<String>> g) {
  var minR = _genN, maxR = -1, minC = _genN, maxC = -1;
  for (var r = 0; r < _genN; r++) {
    for (var c = 0; c < _genN; c++) {
      if (g[r][c] != '#') {
        minR = min(minR, r);
        maxR = max(maxR, r);
        minC = min(minC, c);
        maxC = max(maxC, c);
      }
    }
  }
  if (maxR < 0) return null;
  final h = maxR - minR + 1;
  final w = maxC - minC + 1;
  final side = max(h, w);
  final rows = <String>[];
  for (var r = 0; r < side; r++) {
    final sb = StringBuffer();
    for (var c = 0; c < side; c++) {
      final gr = minR + r, gc = minC + c;
      sb.write((gr <= maxR && gc <= maxC) ? g[gr][gc] : '#');
    }
    rows.add(sb.toString());
  }
  return rows;
}

bool _allSlotsClued(CrossPuzzle p) {
  if (p.slots.isEmpty) return false;
  for (final s in p.slots) {
    if (s.length < 2) return false;
    if (s.clue.startsWith('(')) return false; // fallback clue = unknown word
  }
  return true;
}
