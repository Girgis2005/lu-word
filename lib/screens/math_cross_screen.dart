import 'package:flutter/material.dart';

import '../config/difficulty.dart';
import '../config/strings.dart';
import '../config/theme.dart';
import '../data/categories.dart';
import '../models/math_cross.dart';
import '../services/ad_service.dart';
import '../services/sound_service.dart';
import '../services/stats_service.dart';
import '../widgets/coin_chip.dart';

const int _hintCost = 15;

class MathCrossScreen extends StatefulWidget {
  const MathCrossScreen({
    super.key,
    this.lang = WordLang.en,
    this.difficulty = Difficulty.medium,
  });

  final WordLang lang;
  final Difficulty difficulty;

  @override
  State<MathCrossScreen> createState() => _MathCrossScreenState();
}

class _MathCrossScreenState extends State<MathCrossScreen> {
  late MathPuzzle _p;
  final Map<String, String> _entered = {};
  String? _selected;
  int _solved = 0;
  int _mistakes = 0;
  bool _wrongShown = false;

  @override
  void initState() {
    super.initState();
    _newPuzzle();
  }

  void _newPuzzle() {
    _p = generateMathPuzzle(widget.difficulty);
    _entered.clear();
    _mistakes = 0;
    _wrongShown = false;
    _selected = _orderedBlanks().first;
  }

  List<String> _orderedBlanks() {
    final ids = <String>[];
    for (final row in _p.grid) {
      for (final cell in row) {
        if (cell != null && cell.blank) ids.add(cell.id);
      }
    }
    return ids;
  }

  void _typeDigit(int d) {
    if (_selected == null) return;
    SoundService.tap();
    setState(() {
      _wrongShown = false;
      final cur = _entered[_selected!] ?? '';
      _entered[_selected!] = cur.length >= 2 ? '$d' : '$cur$d';
    });
    _maybeCheck();
  }

  void _erase() {
    if (_selected == null) return;
    setState(() {
      _wrongShown = false;
      _entered.remove(_selected);
    });
  }

  Future<void> _hint() async {
    if (_selected == null) {
      _toast(S(widget.lang).noBlankSelected);
      return;
    }
    if (!await StatsService.spendCoins(_hintCost)) {
      if (!mounted) return;
      final ok = await AdService.rewardCoins(context, widget.lang);
      if (!ok || !mounted) return;
      if (!await StatsService.spendCoins(_hintCost)) return;
    }
    setState(() {
      _wrongShown = false;
      _entered[_selected!] = '${_p.solution[_selected!]}';
    });
    _maybeCheck();
  }

  void _maybeCheck() {
    final allFilled = _p.blanks.every((b) => (_entered[b] ?? '').isNotEmpty);
    if (!allFilled) return;
    final correct =
        _p.blanks.every((b) => int.tryParse(_entered[b] ?? '') == _p.solution[b]);
    if (correct) {
      _solved++;
      SoundService.win();
      StatsService.addCoins(20);
      Future.delayed(const Duration(milliseconds: 250), _showWin);
    } else {
      _mistakes++;
      SoundService.lose();
      setState(() => _wrongShown = true);
      _toast(S(widget.lang).notQuite);
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text(msg, textAlign: TextAlign.center),
        duration: const Duration(milliseconds: 1300),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF2C2F3F),
      ));
  }

  int get _stars => _mistakes == 0 ? 3 : (_mistakes <= 2 ? 2 : 1);

  void _showWin() {
    if (!mounted) return;
    final s = S(widget.lang);
    final stars = _stars;
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.darkSurface
          : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 3; i++)
                  Icon(
                    i < stars ? Icons.star_rounded : Icons.star_border_rounded,
                    color: AppColors.present,
                    size: 46,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(s.correctExcl,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('🪙 +20',
                style: TextStyle(
                    fontSize: 15,
                    color: Theme.of(ctx).colorScheme.onSurfaceVariant)),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      Navigator.of(context).pop();
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(s.home),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      setState(_newPuzzle);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(s.next),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S(widget.lang);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.mathTitle(_solved)),
        actions: const [Center(child: CoinChip()), SizedBox(width: 6)],
      ),
      body: Directionality(
        textDirection: TextDirection.ltr, // numbers read left-to-right
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 8),
              Text(
                s.mistakes(_mistakes),
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.all(12),
                    child: _buildGrid(),
                  ),
                ),
              ),
              _buildKeypad(s),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGrid() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const cell = 46.0;
    // Classic crossword frame: a solid dark board with white tiles sitting on
    // it. Empty cells stay dark (the "blocks"), filled cells are white.
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF080910) : const Color(0xFF2C2F3F),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var r = 0; r < _p.rows; r++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var c = 0; c < _p.cols; c++)
                  _buildCell(_p.grid[r][c], cell, isDark),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildCell(MathCell? mc, double size, bool isDark) {
    final fg = isDark ? Colors.white : const Color(0xFF1A1A2E);

    // Empty cell = a black block (just like the word crossword).
    if (mc == null) {
      return Container(
        width: size,
        height: size,
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF080910) : const Color(0xFF2C2F3F),
          borderRadius: BorderRadius.circular(6),
        ),
      );
    }

    final tileColor = isDark ? AppColors.darkTile : Colors.white;
    final borderColor =
        isDark ? AppColors.darkBorder : const Color(0xFFCBD0DE);

    // Operator / equals = a white tile showing the symbol (a "given").
    if (mc.type == MathCellType.op || mc.type == MathCellType.equals) {
      return Container(
        width: size,
        height: size,
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: tileColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor, width: 1.2),
        ),
        alignment: Alignment.center,
        child: Text(
          mc.text,
          style: TextStyle(
            fontSize: size * 0.46,
            fontWeight: FontWeight.bold,
            color: mc.type == MathCellType.equals ? AppColors.accent : fg,
          ),
        ),
      );
    }

    final blank = mc.blank;
    final selected = blank && _selected == mc.id;
    final entered = _entered[mc.id] ?? '';
    final wrong = blank &&
        _wrongShown &&
        entered.isNotEmpty &&
        int.tryParse(entered) != _p.solution[mc.id];
    final text = blank ? entered : '${mc.value}';

    Color bg;
    if (wrong) {
      bg = const Color(0xFFEB4D4B).withValues(alpha: 0.22);
    } else if (selected) {
      bg = AppColors.accent.withValues(alpha: 0.35);
    } else {
      bg = tileColor;
    }

    return GestureDetector(
      onTap: blank ? () => setState(() => _selected = mc.id) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: size,
        height: size,
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: wrong
                ? const Color(0xFFEB4D4B)
                : selected
                    ? AppColors.accent
                    : borderColor,
            width: (selected || wrong) ? 2.5 : 1.2,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.3),
                    blurRadius: 8,
                  )
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(
            fontSize: size * 0.46,
            fontWeight: FontWeight.bold,
            // Given numbers slightly dimmer; blanks full strength.
            color: blank ? fg : fg.withValues(alpha: 0.55),
          ),
        ),
      ),
    );
  }

  Widget _buildKeypad(S s) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final keyColor = isDark ? AppColors.darkKey : AppColors.lightKey;
    final fg = isDark ? Colors.white : const Color(0xFF1A1A2E);

    Widget digit(int n) => Expanded(
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Material(
              color: keyColor,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => _typeDigit(n),
                child: SizedBox(
                  height: 48,
                  child: Center(
                    child: Text('$n',
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: fg)),
                  ),
                ),
              ),
            ),
          ),
        );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(children: [for (var n = 1; n <= 5; n++) digit(n)]),
          Row(children: [for (var n = 6; n <= 9; n++) digit(n), digit(0)]),
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: OutlinedButton(
                    onPressed: _erase,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Icon(Icons.backspace_outlined, size: 20),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: FilledButton.icon(
                    onPressed: _hint,
                    icon: const Icon(Icons.lightbulb_outline, size: 18),
                    label: Text('${s.hintWord} · $_hintCost🪙'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
