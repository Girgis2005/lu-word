import 'package:flutter/material.dart';

import '../config/app_lang.dart';
import '../config/strings.dart';
import '../config/theme.dart';
import '../data/categories.dart';
import '../services/sound_service.dart';
import '../services/stats_service.dart';
import 'how_to_play_screen.dart';

/// Bottom sheet with theme color, appearance mode, sound, music, and help.
class SettingsSheet extends StatefulWidget {
  const SettingsSheet({super.key, required this.lang});

  final WordLang lang;

  @override
  State<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<SettingsSheet> {
  @override
  Widget build(BuildContext context) {
    final s = S(widget.lang);
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(s.settings,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 20),

          // Accent palette
          Text(s.themeColor,
              style: TextStyle(fontSize: 13, color: onSurface.withValues(alpha: 0.7))),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (var i = 0; i < ThemeService.palette.length; i++)
                _ColorDot(
                  color: ThemeService.palette[i][0],
                  selected: StatsService.accentIndex == i,
                  onTap: () async {
                    await StatsService.setAccentIndex(i);
                    ThemeService.applyAccent(i);
                    themeNotifier.value++;
                    setState(() {});
                  },
                ),
            ],
          ),
          const SizedBox(height: 22),

          // Appearance mode
          Text(s.appearance,
              style: TextStyle(fontSize: 13, color: onSurface.withValues(alpha: 0.7))),
          const SizedBox(height: 10),
          SegmentedButton<int>(
            segments: [
              ButtonSegment(value: 0, label: Text(s.modeSystem)),
              ButtonSegment(value: 1, label: Text(s.modeLight)),
              ButtonSegment(value: 2, label: Text(s.modeDark)),
            ],
            selected: {StatsService.themeModeIndex},
            onSelectionChanged: (set) async {
              await StatsService.setThemeModeIndex(set.first);
              themeNotifier.value++;
              setState(() {});
            },
          ),
          const SizedBox(height: 12),

          // Toggles
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(s.sound),
            value: StatsService.soundOn,
            activeColor: AppColors.accent,
            onChanged: (v) async {
              await StatsService.setSoundOn(v);
              setState(() {});
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(s.music),
            value: StatsService.musicOn,
            activeColor: AppColors.accent,
            onChanged: (v) async {
              await SoundService.setMusic(v);
              setState(() {});
            },
          ),

          // How to play
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.help_outline),
            title: Text(s.howToPlay),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => HowToPlayScreen(lang: widget.lang),
              ));
            },
          ),
          const SizedBox(height: 8),
          Center(
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
              ),
              child: Text(s.done),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected
                ? Theme.of(context).colorScheme.onSurface
                : Colors.transparent,
            width: 3,
          ),
        ),
        child: selected
            ? const Icon(Icons.check, color: Colors.white, size: 22)
            : null,
      ),
    );
  }
}
