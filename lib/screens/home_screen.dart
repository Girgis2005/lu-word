import 'package:flutter/material.dart';

import '../config/app_lang.dart';
import '../config/difficulty.dart';
import '../config/strings.dart';
import '../config/theme.dart';
import '../data/categories.dart';
import '../services/stats_service.dart';
import '../widgets/coin_chip.dart';
import 'crossword_screen.dart';
import 'game_screen.dart';
import 'how_to_play_screen.dart';
import 'math_cross_screen.dart';
import 'settings_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  WordLang get _lang => langNotifier.value;

  @override
  void initState() {
    super.initState();
    // Show How to Play on first ever launch.
    if (!StatsService.tutorialSeen) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await StatsService.setTutorialSeen();
        if (!mounted) return;
        await Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => HowToPlayScreen(lang: _lang),
        ));
        if (mounted) setState(() {});
      });
    }
  }

  Future<void> _openSettings() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.darkSurface
          : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SettingsSheet(lang: _lang),
    );
    if (mounted) setState(() {});
  }

  Future<void> _open(GameMode mode,
      [Difficulty difficulty = Difficulty.medium]) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            GameScreen(mode: mode, lang: _lang, difficulty: difficulty),
      ),
    );
    if (mounted) setState(() {});
  }

  /// Bottom sheet to pick a difficulty before starting a mode.
  Future<Difficulty?> _chooseDifficulty() {
    final s = S(_lang);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Widget btn(Difficulty d, String label, Color color, IconData icon) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => Navigator.of(context).pop(d),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                child: Row(
                  children: [
                    Icon(icon, color: color),
                    const SizedBox(width: 14),
                    Text(label,
                        style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: color)),
                  ],
                ),
              ),
            ),
          ),
        );
    return showModalBottomSheet<Difficulty>(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Text(s.chooseDifficulty,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 18),
            btn(Difficulty.easy, s.easy, const Color(0xFF00B894),
                Icons.sentiment_satisfied_rounded),
            btn(Difficulty.medium, s.medium, const Color(0xFFE1B12C),
                Icons.local_fire_department_rounded),
            btn(Difficulty.hard, s.hard, const Color(0xFFEB4D4B),
                Icons.whatshot_rounded),
            btn(Difficulty.expert, s.expert, const Color(0xFF6C5CE7),
                Icons.workspace_premium_rounded),
          ],
        ),
      ),
    );
  }

  Future<void> _playWithDifficulty() async {
    final d = await _chooseDifficulty();
    if (d != null) await _open(GameMode.play, d);
  }

  Future<void> _openCrossword() async {
    final d = await _chooseDifficulty();
    if (d != null && mounted) {
      await _openScreen(CrosswordScreen(lang: _lang, difficulty: d));
    }
  }

  Future<void> _openMath() async {
    final d = await _chooseDifficulty();
    if (d != null && mounted) {
      await _openScreen(MathCrossScreen(lang: _lang, difficulty: d));
    }
  }

  /// Daily can only be played once per day.
  Future<void> _openDaily() async {
    if (StatsService.isDailyDoneToday(DateTime.now())) {
      _showDailyDone();
      return;
    }
    await _open(GameMode.daily);
  }

  void _showDailyDone() {
    final s = S(_lang);
    showModalBottomSheet(
      context: context,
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
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: AppColors.correct.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.check_circle_rounded,
                  color: AppColors.correct, size: 48),
            ),
            const SizedBox(height: 14),
            Text(s.dailyDoneTitle,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.present.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '🔥 ${StatsService.currentStreak}',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 14),
            Text(s.comeBackTomorrowLong,
                textAlign: TextAlign.center,
                style: TextStyle(
                    height: 1.4,
                    color: Theme.of(ctx).colorScheme.onSurfaceVariant)),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(ctx).pop(),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(s.done),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openScreen(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    if (mounted) setState(() {});
  }

  Future<void> _toggleLang() async {
    final next = _lang == WordLang.ar ? WordLang.en : WordLang.ar;
    await StatsService.setGameLang(next);
    langNotifier.value = next; // rebuilds app direction
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = S(_lang);
    final dailyDone = StatsService.isDailyDoneToday(DateTime.now());
    final streak = StatsService.currentStreak;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: _openSettings,
                    icon: const Icon(Icons.settings_rounded),
                    tooltip: s.settings,
                  ),
                  Row(
                    children: [
                      const CoinChip(),
                      const SizedBox(width: 4),
                      OutlinedButton.icon(
                        onPressed: _toggleLang,
                        icon: const Icon(Icons.language, size: 18),
                        label: Text(s.langLabel),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Center(
                child: Column(
                  children: [
                    _LogoTiles(),
                    const SizedBox(height: 12),
                    Text(
                      s.tagline,
                      style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Daily lives on its own, above Play.
              _ModeCard(
                title: s.daily,
                subtitle: dailyDone ? s.dailyDone(streak) : s.dailyOpen(streak),
                icon: Icons.calendar_today_rounded,
                color: AppColors.accent,
                badge: dailyDone ? s.playedBadge : s.newBadge,
                onTap: _openDaily,
              ),
              const SizedBox(height: 16),
              _PlayCard(
                label: s.play,
                subtitle: s.playSubtitle,
                solved: StatsService.playSolved,
                onTap: _playWithDifficulty,
              ),
              const SizedBox(height: 16),
              _ModeCard(
                title: s.crossword,
                subtitle: s.crosswordSubtitle,
                icon: Icons.grid_on_rounded,
                color: const Color(0xFF0984E3),
                onTap: _openCrossword,
              ),
              const SizedBox(height: 16),
              _ModeCard(
                title: s.mathCross,
                subtitle: s.mathSubtitle,
                icon: Icons.calculate_rounded,
                color: const Color(0xFFE84393),
                onTap: _openMath,
              ),
              const SizedBox(height: 28),
              _StatsBar(s: s),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogoTiles extends StatelessWidget {
  static const _letters = ['L', 'U', 'W', 'O', 'R', 'D'];

  @override
  Widget build(BuildContext context) {
    final colors = [
      AppColors.accent,
      AppColors.correct,
      AppColors.present,
      AppColors.accent,
      AppColors.correct,
      AppColors.accentBright,
    ];
    // Force LTR so the wordmark always reads "LU WORD".
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < _letters.length; i++) ...[
            Container(
              width: 42,
              height: 42,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: colors[i],
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: Text(
                _letters[i],
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            if (i == 1) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _PlayCard extends StatelessWidget {
  const _PlayCard({
    required this.label,
    required this.subtitle,
    required this.solved,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final int solved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.accent,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 24),
          child: Row(
            children: [
              const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 13, color: Colors.white70),
                    ),
                  ],
                ),
              ),
              Text(
                '$solved',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    this.badge,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (badge != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              badge!,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatsBar extends StatelessWidget {
  const _StatsBar({required this.s});
  final S s;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _stat(context, '${StatsService.gamesPlayed}', s.played),
        _stat(context, '${StatsService.winRate}%', s.winRate),
        _stat(context, '${StatsService.currentStreak}', s.streak),
        _stat(context, '${StatsService.maxStreak}', s.best),
      ],
    );
  }

  Widget _stat(BuildContext context, String value, String label) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
