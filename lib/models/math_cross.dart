import 'dart:math';

import '../config/difficulty.dart';

/// Interlocking math crossword (like the classic worksheets): ONE connected
/// grid where horizontal and vertical equations `a op b = c` cross at shared
/// number cells. The player fills the blank numbers so every equation holds.
///
/// Generation places equation entries crossing at number cells (the shared
/// number must be valid in both equations), then blanks numbers keeping at most
/// one blank per equation — which guarantees a unique, deducible solution.
enum MathCellType { number, op, equals }

class MathCell {
  MathCell({
    required this.type,
    this.value = 0,
    this.text = '',
    this.id = '',
    this.blank = false,
  });

  final MathCellType type;
  final int value; // number cells
  final String text; // op symbol / '='
  final String id; // "r,c" (number cells)
  bool blank;
}

class MathPuzzle {
  MathPuzzle({
    required this.rows,
    required this.cols,
    required this.grid,
    required this.blanks,
    required this.solution,
  });

  final int rows;
  final int cols;
  final List<List<MathCell?>> grid; // null = empty cell
  final Set<String> blanks;
  final Map<String, int> solution;
}

const int _gen = 31; // working grid size

List<String> _opsFor(Difficulty d) =>
    d == Difficulty.easy ? const ['+', '−'] : const ['+', '−', '×', '÷'];

int _apply(int a, String op, int b) {
  switch (op) {
    case '+':
      return a + b;
    case '−':
      return a - b;
    case '×':
      return a * b;
    case '÷':
      return (b != 0 && a % b == 0) ? a ~/ b : -1;
    default:
      return -1;
  }
}

/// Target number of equations by difficulty (bigger map for harder).
int _targetEquations(Difficulty d) => switch (d) {
      Difficulty.easy => 5,
      Difficulty.medium => 9,
      Difficulty.hard => 13,
      Difficulty.expert => 18,
    };

/// Build a 5-token equation [n, op, n, '=', n] whose number at [crossPos]
/// (0/2/4) equals [v]. Returns tokens or null if impossible.
List<dynamic>? _buildEq(int crossPos, int v, List<String> ops, Random r) {
  for (var t = 0; t < 40; t++) {
    final op = ops[r.nextInt(ops.length)];
    if (crossPos == 0) {
      final b = 1 + r.nextInt(9);
      final c = _apply(v, op, b);
      if (c < 0) continue;
      return [v, op, b, '=', c];
    } else if (crossPos == 2) {
      final a = 1 + r.nextInt(9);
      final c = _apply(a, op, v);
      if (c < 0) continue;
      return [a, op, v, '=', c];
    } else {
      // result == v
      if (op == '+') {
        if (v < 2) continue;
        final a = 1 + r.nextInt(v - 1);
        return [a, '+', v - a, '=', v];
      } else if (op == '−') {
        final b = 1 + r.nextInt(9);
        return [v + b, '−', b, '=', v];
      } else if (op == '×') {
        final divs = [for (var a = 2; a < v; a++) if (v % a == 0) a];
        if (divs.isEmpty) continue;
        final a = divs[r.nextInt(divs.length)];
        return [a, '×', v ~/ a, '=', v];
      } else {
        // a ÷ b = v  ->  a = v*b
        final b = 1 + r.nextInt(9);
        final a = v * b;
        if (a < 1 || a > 99 || b == 1 && v == a) continue;
        if (b == 1) continue;
        return [a, '÷', b, '=', v];
      }
    }
  }
  return null;
}

class _Cell {
  _Cell(this.type, this.value, this.text);
  final MathCellType type;
  int value;
  final String text;
}

MathPuzzle generateMathPuzzle(Difficulty difficulty, [Random? rng]) {
  final r = rng ?? Random();
  final target = _targetEquations(difficulty);
  final ops = _opsFor(difficulty);

  for (var attempt = 0; attempt < 250; attempt++) {
    final grid = <String, _Cell>{};
    final eqs = <List<List<int>>>[]; // each: 5 [r,c]

    // First equation across at the centre.
    final a = 1 + r.nextInt(9);
    final b = 1 + r.nextInt(9);
    final op = ops[r.nextInt(ops.length)];
    final c = _apply(a, op, b);
    if (c < 0) continue;
    final cr = _gen ~/ 2, cc0 = _gen ~/ 2 - 2;
    _place(grid, eqs, [a, op, b, '=', c], cr, cc0, true);

    var guard = 0;
    while (eqs.length < target && guard++ < 4000) {
      // Gather candidate placements, then pick the most COMPACT one so the
      // board packs tightly like a worksheet instead of spreading out.
      _Cand? best;
      var bestSpan = 1 << 30;
      for (var k = 0; k < 14; k++) {
        final eq = eqs[r.nextInt(eqs.length)];
        final numIdx = [0, 2, 4][r.nextInt(3)];
        final cell = eq[numIdx];
        final v = grid['${cell[0]},${cell[1]}']!.value;
        final across = _isVerticalEq(eq);
        final crossPos = [0, 2, 4][r.nextInt(3)];
        final tokens = _buildEq(crossPos, v, ops, r);
        if (tokens == null) continue;
        final sr = across ? cell[0] : cell[0] - crossPos;
        final sc = across ? cell[1] - crossPos : cell[1];
        if (!_canPlace(grid, tokens, sr, sc, across, cell[0], cell[1])) continue;
        final span = _spanIfPlaced(grid, sr, sc, across);
        if (span < bestSpan) {
          bestSpan = span;
          best = _Cand(tokens, sr, sc, across);
        }
      }
      if (best == null) continue;
      _place(grid, eqs, best.tokens, best.sr, best.sc, best.across);
    }

    if (eqs.length < 2) continue;
    return _finish(grid, eqs, difficulty, r);
  }

  // Fallback: a single equation.
  final grid = <String, _Cell>{};
  final eqs = <List<List<int>>>[];
  _place(grid, eqs, [2, '+', 3, '=', 5], 0, 0, true);
  return _finish(grid, eqs, difficulty, r);
}

class _Cand {
  _Cand(this.tokens, this.sr, this.sc, this.across);
  final List<dynamic> tokens;
  final int sr, sc;
  final bool across;
}

/// Bounding-box perimeter of the grid if a 5-cell entry were placed.
int _spanIfPlaced(Map<String, _Cell> grid, int sr, int sc, bool across) {
  var minR = sr, maxR = across ? sr : sr + 4;
  var minC = sc, maxC = across ? sc + 4 : sc;
  for (final key in grid.keys) {
    final p = key.split(',');
    final rr = int.parse(p[0]), ccx = int.parse(p[1]);
    if (rr < minR) minR = rr;
    if (rr > maxR) maxR = rr;
    if (ccx < minC) minC = ccx;
    if (ccx > maxC) maxC = ccx;
  }
  return (maxR - minR) + (maxC - minC);
}

bool _isVerticalEq(List<List<int>> eq) => eq[0][1] == eq[1][1];

void _place(Map<String, _Cell> grid, List<List<List<int>>> eqs,
    List<dynamic> tokens, int sr, int sc, bool across) {
  final cells = <List<int>>[];
  for (var i = 0; i < 5; i++) {
    final rr = across ? sr : sr + i;
    final ccx = across ? sc + i : sc;
    cells.add([rr, ccx]);
    final key = '$rr,$ccx';
    if (grid.containsKey(key)) continue; // crossing cell already there
    if (i == 1) {
      grid[key] = _Cell(MathCellType.op, 0, tokens[i] as String);
    } else if (i == 3) {
      grid[key] = _Cell(MathCellType.equals, 0, '=');
    } else {
      grid[key] = _Cell(MathCellType.number, tokens[i] as int, '');
    }
  }
  eqs.add(cells);
}

bool _occupied(Map<String, _Cell> grid, int r, int c) =>
    grid.containsKey('$r,$c');

bool _inBounds(int r, int c) => r >= 0 && r < _gen && c >= 0 && c < _gen;

bool _canPlace(Map<String, _Cell> grid, List<dynamic> tokens, int sr, int sc,
    bool across, int crossR, int crossC) {
  // Cell before start / after end (along axis) must be empty.
  final br = across ? sr : sr - 1;
  final bc = across ? sc - 1 : sc;
  final ar = across ? sr : sr + 5;
  final ac = across ? sc + 5 : sc;
  if (_inBounds(br, bc) && _occupied(grid, br, bc)) return false;
  if (_inBounds(ar, ac) && _occupied(grid, ar, ac)) return false;

  for (var i = 0; i < 5; i++) {
    final rr = across ? sr : sr + i;
    final ccx = across ? sc + i : sc;
    if (!_inBounds(rr, ccx)) return false;
    final isCross = rr == crossR && ccx == crossC;
    final key = '$rr,$ccx';
    if (isCross) {
      final cell = grid[key];
      if (cell == null || cell.type != MathCellType.number) return false;
      if (i != 0 && i != 2 && i != 4) return false; // cross only at numbers
      if (cell.value != tokens[i] as int) return false;
    } else {
      if (_occupied(grid, rr, ccx)) return false;
      // Perpendicular neighbours must be empty (no accidental adjacency).
      final p1r = across ? rr - 1 : rr;
      final p1c = across ? ccx : ccx - 1;
      final p2r = across ? rr + 1 : rr;
      final p2c = across ? ccx : ccx + 1;
      if (_inBounds(p1r, p1c) && _occupied(grid, p1r, p1c)) return false;
      if (_inBounds(p2r, p2c) && _occupied(grid, p2r, p2c)) return false;
    }
  }
  return true;
}

MathPuzzle _finish(Map<String, _Cell> grid, List<List<List<int>>> eqs,
    Difficulty difficulty, Random r) {
  // Bounding box.
  var minR = _gen, maxR = 0, minC = _gen, maxC = 0;
  for (final key in grid.keys) {
    final p = key.split(',').map(int.parse).toList();
    minR = min(minR, p[0]);
    maxR = max(maxR, p[0]);
    minC = min(minC, p[1]);
    maxC = max(maxC, p[1]);
  }
  final rows = maxR - minR + 1;
  final cols = maxC - minC + 1;

  // Number-cell coords per equation (positions 0,2,4), shifted.
  final eqNums = <List<String>>[];
  for (final eq in eqs) {
    eqNums.add([
      for (final i in [0, 2, 4])
        '${eq[i][0] - minR},${eq[i][1] - minC}'
    ]);
  }

  // Build shifted grid of MathCell.
  final out = [
    for (var i = 0; i < rows; i++) List<MathCell?>.filled(cols, null)
  ];
  final solution = <String, int>{};
  grid.forEach((key, cell) {
    final p = key.split(',').map(int.parse).toList();
    final rr = p[0] - minR, ccx = p[1] - minC;
    final id = '$rr,$ccx';
    out[rr][ccx] = MathCell(
      type: cell.type,
      value: cell.value,
      text: cell.text,
      id: id,
    );
  });

  // Blank numbers: at most one blank per equation -> unique & deducible.
  final blanks = <String>{};
  final blankedEqs = List<bool>.filled(eqNums.length, false);
  final allNums = [
    for (var rr = 0; rr < rows; rr++)
      for (var ccx = 0; ccx < cols; ccx++)
        if (out[rr][ccx]?.type == MathCellType.number) '$rr,$ccx'
  ]..shuffle(r);

  for (final id in allNums) {
    final eqIdxs = [
      for (var i = 0; i < eqNums.length; i++)
        if (eqNums[i].contains(id)) i
    ];
    if (eqIdxs.any((i) => blankedEqs[i])) continue; // keep <=1 per equation
    blanks.add(id);
    for (final i in eqIdxs) {
      blankedEqs[i] = true;
    }
    final p = id.split(',').map(int.parse).toList();
    out[p[0]][p[1]]!.blank = true;
    solution[id] = out[p[0]][p[1]]!.value;
  }

  return MathPuzzle(
    rows: rows,
    cols: cols,
    grid: out,
    blanks: blanks,
    solution: solution,
  );
}
