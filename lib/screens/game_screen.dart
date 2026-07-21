import 'dart:math';

import 'package:flutter/material.dart';

import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../config/difficulty.dart';
import '../config/strings.dart';
import '../config/theme.dart';
import '../data/categories.dart';
import '../data/clues.dart';
import '../data/words_ar.dart';
import '../models/game_controller.dart';
import '../models/game_state.dart';
import '../services/ad_service.dart';
import '../services/daily_service.dart';
import '../services/sound_service.dart';
import '../services/stats_service.dart';
import '../widgets/coin_chip.dart';
import '../widgets/word_grid.dart';

const int _hintCost = 10;
const int _revealCost = 25;

enum GameMode { daily, play }

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.mode,
    this.lang = WordLang.en,
    this.difficulty = Difficulty.medium,
  });

  final GameMode mode;

  /// Gameplay language.
  final WordLang lang;

  /// Difficulty (Play only): controls word length.
  final Difficulty difficulty;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late GameController _controller;
  late AnimationController _shakeCtrl;
  bool _resultShown = false;

  /// Daily already done before opening (so a replay does not re-count streak).
  bool _dailyAlreadyDone = false;

  /// Whether the player has revealed the written clue (Play, via a video).
  bool _clueRevealed = false;

  // Native keyboard input.
  final TextEditingController _input = TextEditingController();
  final FocusNode _focus = FocusNode();

  final Random _rng = Random();

  bool get _isPlay => widget.mode == GameMode.play;

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _startGame();
  }

  /// Ensure the device keyboard is visible (re-shows it even if the field
  /// already has focus but the keyboard was dismissed).
  void _showKeyboard() {
    if (_controller.isOver) return;
    if (_focus.hasFocus) {
      SystemChannels.textInput.invokeMethod('TextInput.show');
    } else {
      _focus.requestFocus();
    }
  }

  void _onInputChanged(String value) {
    SoundService.tap();
    _controller.setGuess(value);
  }

  void _onSubmitInput(String _) {
    _controller.submit();
    if (!_controller.isOver && _controller.currentGuess.isEmpty) {
      _input.clear();
    }
    // Keep focus for the next guess.
    _focus.requestFocus();
  }

  void _startGame() {
    final answer = _pickAnswer();
    _dailyAlreadyDone = widget.mode == GameMode.daily &&
        StatsService.isDailyDoneToday(DateTime.now());
    _controller = GameController(answer: answer, lang: widget.lang);
    _controller.addListener(_onChange);
    _resultShown = false;
    _clueRevealed = false;
    _input.clear();
  }

  String _pickAnswer() {
    if (widget.mode == GameMode.daily) {
      return DailyService.wordFor(DateTime.now(), widget.lang);
    }
    // Play: word length comes from the chosen difficulty.
    final lengths = switch (widget.difficulty) {
      Difficulty.easy => const [3, 4],
      Difficulty.medium => const [4, 5],
      Difficulty.hard => const [5, 6],
      Difficulty.expert => const [6],
    };
    final full = playPool(widget.lang);
    final pool = full.where((w) => lengths.contains(w.length)).toList();
    final chosen = pool.isEmpty ? full : pool;
    return chosen[_rng.nextInt(chosen.length)];
  }

  /// Start a fresh random word (Play mode "Next").
  void _nextWord() {
    setState(() {
      _controller.removeListener(_onChange);
      _startGame();
    });
  }

  void _onChange() {
    if (_controller.flashMessage != null) {
      final msg = _controller.flashMessage!;
      _controller.clearTransient();
      _shakeCtrl.forward(from: 0);
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(msg, textAlign: TextAlign.center),
            duration: const Duration(milliseconds: 1200),
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFF2C2F3F),
          ),
        );
    }

    setState(() {});

    if (_controller.isOver && !_resultShown) {
      _resultShown = true;
      _onGameOver();
    }
  }

  Future<void> _onGameOver() async {
    final won = _controller.isWin;
    final attempts = _controller.attemptsUsed;

    if (won) {
      SoundService.win();
      await StatsService.addCoins(widget.mode == GameMode.daily ? 30 : 15);
    } else {
      SoundService.lose();
    }

    if (widget.mode == GameMode.daily) {
      if (!_dailyAlreadyDone) {
        await StatsService.recordDaily(
          won: won,
          attempts: attempts,
          now: DateTime.now(),
        );
      }
    } else {
      await StatsService.recordGame(won: won, attempts: attempts);
      if (won) await StatsService.incrementPlaySolved();
    }

    if (!mounted) return;
    await Future.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    _showResultSheet(won);
  }

  void _showResultSheet(bool won) {
    final isDaily = widget.mode == GameMode.daily;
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
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(won ? '🎉' : '😵', style: const TextStyle(fontSize: 48)),
              const SizedBox(height: 8),
              Text(
                won ? s.youGotIt : s.outOfGuesses,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (!won)
                Text.rich(
                  TextSpan(
                    text: '${s.theWordWas}  ',
                    style: TextStyle(
                      color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                    ),
                    children: [
                      TextSpan(
                        text: widget.lang == WordLang.ar
                            ? _controller.answer
                            : _controller.answer.toUpperCase(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.correct,
                        ),
                      ),
                    ],
                  ),
                ),
              if (isDaily) ...[
                const SizedBox(height: 16),
                _StreakRow(s: s),
              ],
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
                  if (_isPlay) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          _nextWord();
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(won ? s.next : s.nextWord),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              TextButton.icon(
                onPressed: _shareResult,
                icon: const Icon(Icons.share, size: 18),
                label: Text(s.share),
              ),
              if (isDaily)
                Text(
                  s.comeBackTomorrow,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.removeListener(_onChange);
    _shakeCtrl.dispose();
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S(widget.lang);
    final title = widget.mode == GameMode.daily
        ? s.dailyTitle(DailyService.dayNumber(DateTime.now()))
        : s.playTitle(StatsService.playSolved);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: const [Center(child: CoinChip()), SizedBox(width: 6)],
      ),
      // Tapping anywhere re-opens the device keyboard.
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _showKeyboard,
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              _ClueLine(
                answer: _controller.answer,
                lang: widget.lang,
                showDescription: !_isPlay || _clueRevealed,
                onRevealClue: _isPlay ? _revealClue : null,
              ),
              _ClueBanner(text: _controller.clueWord, lang: widget.lang),
              AnimatedBuilder(
                animation: _shakeCtrl,
                builder: (context, child) {
                  final dx = sin(_shakeCtrl.value * pi * 4) *
                      8 *
                      (1 - _shakeCtrl.value);
                  return Transform.translate(
                      offset: Offset(dx, 0), child: child);
                },
                child: WordGrid(
                  controller: _controller,
                  rtl: widget.lang == WordLang.ar,
                ),
              ),
              const Spacer(),
              _HelpBar(
                hintLabel: '${s.hint} · $_hintCost🪙',
                revealLabel: '${s.reveal} · $_revealCost🪙',
                enabled: !_controller.isOver,
                onHint: () => _useHelp(_hintCost, _controller.useHint),
                onReveal: () => _useHelp(_revealCost, _controller.useReveal),
              ),
              const SizedBox(height: 10),
              _hiddenInput(),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }

  /// Off-screen field that drives the device keyboard.
  Widget _hiddenInput() {
    return SizedBox(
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
          keyboardType: widget.lang == WordLang.ar
              ? TextInputType.text
              : TextInputType.visiblePassword, // avoids autocorrect on EN
          textInputAction: TextInputAction.done,
          onChanged: _onInputChanged,
          onSubmitted: _onSubmitInput,
        ),
      ),
    );
  }

  void _revealClue() async {
    final ok = await AdService.show(context, widget.lang);
    if (ok && mounted) setState(() => _clueRevealed = true);
  }

  void _showHelpMessage(String msg) {
    if (msg.isEmpty) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(msg, textAlign: TextAlign.center),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.accent,
        ),
      );
  }

  /// Spend [cost] coins to run a help [action]; if short, offer a rewarded ad.
  Future<void> _useHelp(int cost, String Function() action) async {
    if (await StatsService.spendCoins(cost)) {
      _showHelpMessage(action());
      setState(() {});
      return;
    }
    _showHelpMessage(S(widget.lang).notEnoughCoins);
    if (!mounted) return;
    final granted = await AdService.rewardCoins(context, widget.lang);
    if (!granted || !mounted) return;
    setState(() {});
    if (await StatsService.spendCoins(cost)) {
      _showHelpMessage(action());
      if (mounted) setState(() {});
    }
  }

  Future<void> _shareResult() async {
    final s = S(widget.lang);
    final header = widget.mode == GameMode.daily
        ? s.dailyTitle(DailyService.dayNumber(DateTime.now()))
        : 'Lu Word';
    final grid = _controller.board
        .map((row) => row.map(_emoji).join())
        .join('\n');
    try {
      await Share.share('$header\n$grid');
    } catch (_) {}
  }

  String _emoji(LetterResult r) {
    switch (r.status) {
      case LetterStatus.correct:
        return '🟩';
      case LetterStatus.present:
        return '🟨';
      default:
        return '⬛';
    }
  }
}

/// The per-round clue: the word's field (always) + a written description
/// (when available). Tells the player what the secret word is about.
class _ClueLine extends StatelessWidget {
  const _ClueLine({
    required this.answer,
    required this.lang,
    this.showDescription = true,
    this.onRevealClue,
  });

  final String answer;
  final WordLang lang;

  /// When false, the written description is hidden behind a "watch video" CTA.
  final bool showDescription;
  final VoidCallback? onRevealClue;

  @override
  Widget build(BuildContext context) {
    final s = S(lang);
    final cat = categoryOfWord(answer, lang);
    final field = cat == null ? s.fieldUnknown : '${cat.emoji} ${cat.name(lang)}';
    final desc = lang == WordLang.ar ? arabicClue(answer) : writtenClue(answer);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14, left: 20, right: 20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              field,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.accent,
              ),
            ),
          ),
          if (desc != null) ...[
            const SizedBox(height: 8),
            if (showDescription)
              Text(
                '"$desc"',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontStyle: FontStyle.italic,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              )
            else
              OutlinedButton.icon(
                onPressed: onRevealClue,
                icon: const Icon(Icons.play_circle_outline, size: 18),
                label: Text(s.revealClue),
              ),
          ],
        ],
      ),
    );
  }
}

/// Persistent banner showing the current hint clue word (if any).
class _ClueBanner extends StatelessWidget {
  const _ClueBanner({required this.text, required this.lang});
  final String? text;
  final WordLang lang;

  @override
  Widget build(BuildContext context) {
    if (text == null) return const SizedBox(height: 8);
    final note = lang == WordLang.ar
        ? 'حرف واحد في مكانه الصح'
        : 'one letter is in its spot';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.present.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.present, width: 1),
        ),
        child: Text(
          '💡 $text  ·  $note',
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

/// Hint + Reveal (video) buttons shown above the keyboard.
class _HelpBar extends StatelessWidget {
  const _HelpBar({
    required this.hintLabel,
    required this.revealLabel,
    required this.enabled,
    required this.onHint,
    required this.onReveal,
  });

  final String hintLabel;
  final String revealLabel;
  final bool enabled;
  final VoidCallback onHint;
  final VoidCallback onReveal;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        OutlinedButton.icon(
          onPressed: enabled ? onHint : null,
          icon: const Text('💡', style: TextStyle(fontSize: 16)),
          label: Text(hintLabel),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          ),
        ),
        const SizedBox(width: 14),
        FilledButton.icon(
          onPressed: enabled ? onReveal : null,
          icon: const Icon(Icons.play_circle_outline, size: 18),
          label: Text(revealLabel),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accent,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          ),
        ),
      ],
    );
  }
}

class _StreakRow extends StatelessWidget {
  const _StreakRow({required this.s});
  final S s;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _stat('🔥 ${s.streak}', '${StatsService.currentStreak}'),
          _stat('🏆 ${s.best}', '${StatsService.maxStreak}'),
          _stat('✅ ${s.winRate}', '${StatsService.winRate}'),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
