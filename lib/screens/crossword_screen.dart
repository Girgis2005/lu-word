import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../config/difficulty.dart';
import '../config/strings.dart';
import '../config/theme.dart';
import '../data/arabic.dart';
import '../data/categories.dart';
import '../data/crossword_data.dart';
import '../services/sound_service.dart';
import '../services/stats_service.dart';

const String _sentinel = '​'; // zero-width space, to catch backspace

class CrosswordScreen extends StatefulWidget {
  const CrosswordScreen({
    super.key,
    this.lang = WordLang.en,
    this.difficulty = Difficulty.medium,
  });

  final WordLang lang;
  final Difficulty difficulty;

  @override
  State<CrosswordScreen> createState() => _CrosswordScreenState();
}

class _CrosswordScreenState extends State<CrosswordScreen> {
  int _solved = 0;

  late CrossPuzzle _p;
  late List<List<String>> _entries;
  int _selR = 0, _selC = 0;
  bool _across = true;
  bool _wrongShown = false; // highlight wrong cells when the grid is full

  final TextEditingController _input = TextEditingController(text: _sentinel);
  final FocusNode _focus = FocusNode();

  bool get _ar => widget.lang == WordLang.ar;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _load() {
    _p = generateCrossword(
        crosswordTargetWords(widget.difficulty, widget.lang), widget.lang);
    _entries = [
      for (var r = 0; r < _p.size; r++) [for (var c = 0; c < _p.size; c++) '']
    ];
    final first =
        _p.slots.firstWhere((s) => s.across, orElse: () => _p.slots.first);
    _selR = first.row;
    _selC = first.col;
    _across = first.across;
    _resetInput();
  }

  void _resetInput() {
    _input.value = const TextEditingValue(
      text: _sentinel,
      selection: TextSelection.collapsed(offset: 1),
    );
  }

  void _showKeyboard() {
    if (_focus.hasFocus) {
      SystemChannels.textInput.invokeMethod('TextInput.show');
    } else {
      _showKeyboard();
    }
  }

  CrossSlot? get _currentSlot {
    for (final s in _p.slots) {
      if (s.across != _across) continue;
      for (final cell in s.cells) {
        if (cell[0] == _selR && cell[1] == _selC) return s;
      }
    }
    for (final s in _p.slots) {
      for (final cell in s.cells) {
        if (cell[0] == _selR && cell[1] == _selC) return s;
      }
    }
    return null;
  }

  bool _inCurrentSlot(int r, int c) {
    final s = _currentSlot;
    if (s == null) return false;
    return s.cells.any((cell) => cell[0] == r && cell[1] == c);
  }

  bool _slotExists(int r, int c, bool across) {
    for (final s in _p.slots) {
      if (s.across != across) continue;
      for (final cell in s.cells) {
        if (cell[0] == r && cell[1] == c) return true;
      }
    }
    return false;
  }

  void _tapCell(int r, int c) {
    if (_p.isBlock(r, c)) return;
    setState(() {
      if (_selR == r && _selC == c) {
        // Toggle direction if the other one has a slot here.
        if (_slotExists(r, c, !_across)) _across = !_across;
      } else {
        _selR = r;
        _selC = c;
        // Prefer keeping current direction if a slot exists; else switch.
        if (!_slotExists(r, c, _across)) _across = !_across;
      }
    });
    _focus.requestFocus();
  }

  void _onChanged(String v) {
    if (v.length > 1) {
      _typeChar(v.substring(v.length - 1));
    } else if (v.isEmpty) {
      _backspace();
    }
    _resetInput();
  }

  void _typeChar(String raw) {
    if (_p.isBlock(_selR, _selC)) return;
    String ch;
    if (_ar) {
      ch = normalizeArabic(raw);
      if (ch.isEmpty || !kArabicLetters.contains(ch)) return;
    } else {
      if (!RegExp(r'[a-zA-Z]').hasMatch(raw)) return;
      ch = raw.toUpperCase();
    }
    SoundService.tap();
    setState(() {
      _wrongShown = false;
      _entries[_selR][_selC] = ch;
      _advance();
    });
    _afterChange();
  }

  void _backspace() {
    setState(() {
      _wrongShown = false;
      if (_entries[_selR][_selC].isNotEmpty) {
        _entries[_selR][_selC] = '';
      } else {
        _retreat();
        _entries[_selR][_selC] = '';
      }
    });
  }

  void _advance() {
    final s = _currentSlot;
    if (s == null) return;
    final cells = s.cells;
    for (var i = 0; i < cells.length - 1; i++) {
      if (cells[i][0] == _selR && cells[i][1] == _selC) {
        _selR = cells[i + 1][0];
        _selC = cells[i + 1][1];
        return;
      }
    }
  }

  void _retreat() {
    final s = _currentSlot;
    if (s == null) return;
    final cells = s.cells;
    for (var i = 1; i < cells.length; i++) {
      if (cells[i][0] == _selR && cells[i][1] == _selC) {
        _selR = cells[i - 1][0];
        _selC = cells[i - 1][1];
        return;
      }
    }
  }

  void _moveSlot(int delta) {
    final slots = _p.slots;
    final cur = _currentSlot;
    final idx = cur == null ? 0 : slots.indexOf(cur);
    final next = slots[(idx + delta) % slots.length];
    setState(() {
      _selR = next.row;
      _selC = next.col;
      _across = next.across;
    });
    _focus.requestFocus();
  }

  bool get _isComplete {
    for (var r = 0; r < _p.size; r++) {
      for (var c = 0; c < _p.size; c++) {
        if (_p.isBlock(r, c)) continue;
        if (_entries[r][c] != _p.solution[r][c]) return false;
      }
    }
    return true;
  }

  bool get _isFilled {
    for (var r = 0; r < _p.size; r++) {
      for (var c = 0; c < _p.size; c++) {
        if (_p.isBlock(r, c)) continue;
        if (_entries[r][c].isEmpty) return false;
      }
    }
    return true;
  }

  /// After any edit: win if all correct; if the grid is full but wrong, tell
  /// the player and highlight the wrong cells.
  void _afterChange() {
    if (_isComplete) {
      SoundService.win();
      StatsService.addCoins(20);
      Future.delayed(const Duration(milliseconds: 250), _showWin);
    } else if (_isFilled) {
      SoundService.lose();
      setState(() => _wrongShown = true);
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(
          content: Text(S(widget.lang).someWrong, textAlign: TextAlign.center),
          duration: const Duration(milliseconds: 1500),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF2C2F3F),
        ));
    }
  }

  void _showWin() {
    if (!mounted) return;
    final s = S(widget.lang);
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
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 8),
            Text(s.solvedExcl,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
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
                      setState(() {
                        _solved++;
                        _load();
                      });
                      _showKeyboard();
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(s.nextPuzzle),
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
    final slot = _currentSlot;
    final s = S(widget.lang);
    final dir = _ar ? TextDirection.rtl : TextDirection.ltr;
    return Scaffold(
      appBar: AppBar(title: Text(s.crosswordTitle(_solved))),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _showKeyboard,
        child: Directionality(
          textDirection: dir,
          child: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 8),
                _ClueBar(
                  slot: slot,
                  s: s,
                  onPrev: () => _moveSlot(-1),
                  onNext: () => _moveSlot(1),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: SingleChildScrollView(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: _buildGrid(),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 1,
                  width: 1,
                  child: Opacity(
                    opacity: 0,
                    child: TextField(
                      controller: _input,
                      focusNode: _focus,
                      autofocus: true,
                      enableSuggestions: false,
                      autocorrect: false,
                      keyboardType: _ar
                          ? TextInputType.text
                          : TextInputType.visiblePassword,
                      onChanged: _onChanged,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGrid() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return LayoutBuilder(builder: (context, constraints) {
      final cell = (constraints.maxWidth / _p.size).clamp(16.0, 64.0);
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var r = 0; r < _p.size; r++)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var c = 0; c < _p.size; c++) _buildCell(r, c, cell, isDark),
              ],
            ),
        ],
      );
    });
  }

  Widget _buildCell(int r, int c, double size, bool isDark) {
    if (_p.isBlock(r, c)) {
      // Classic crossword: blocks are solid dark squares (keeps the grid clean).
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

    final selected = r == _selR && c == _selC;
    final inSlot = _inCurrentSlot(r, c);
    final number = _p.numbers[r][c];
    final wrong = _wrongShown &&
        _entries[r][c].isNotEmpty &&
        _entries[r][c] != _p.solution[r][c];

    Color bg;
    if (wrong) {
      bg = const Color(0xFFEB4D4B).withValues(alpha: 0.22);
    } else if (selected) {
      bg = AppColors.accent.withValues(alpha: 0.35);
    } else if (inSlot) {
      bg = AppColors.accent.withValues(alpha: 0.12);
    } else {
      bg = isDark ? AppColors.darkTile : Colors.white;
    }

    return GestureDetector(
      onTap: () => _tapCell(r, c),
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
                    : (isDark ? AppColors.darkBorder : const Color(0xFFCBD0DE)),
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
        child: Stack(
          children: [
            if (number > 0)
              PositionedDirectional(
                top: 2,
                start: 3,
                child: Text(
                  '$number',
                  style: TextStyle(
                    fontSize: size * 0.24,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white60 : Colors.black45,
                  ),
                ),
              ),
            Center(
              child: Text(
                _entries[r][c],
                style: TextStyle(
                  fontSize: size * 0.5,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF1A1A2E),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClueBar extends StatelessWidget {
  const _ClueBar({
    required this.slot,
    required this.s,
    required this.onPrev,
    required this.onNext,
  });

  final CrossSlot? slot;
  final S s;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final sl = slot;
    final dirWord = sl == null ? '' : (sl.across ? s.across : s.down);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          IconButton(onPressed: onPrev, icon: const Icon(Icons.chevron_left)),
          Expanded(
            child: Column(
              children: [
                Text(
                  sl == null
                      ? ''
                      : '${sl.number} $dirWord · ${s.letters(sl.length)}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  sl?.clue ?? '',
                  textAlign: TextAlign.center,
                  style:
                      const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          IconButton(onPressed: onNext, icon: const Icon(Icons.chevron_right)),
        ],
      ),
    );
  }
}
