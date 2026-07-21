import 'package:flutter/material.dart';

import '../config/strings.dart';
import '../config/theme.dart';
import '../data/categories.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key, required this.lang});

  final WordLang lang;

  @override
  Widget build(BuildContext context) {
    final s = S(lang);
    return Scaffold(
      appBar: AppBar(title: Text(s.htpTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          children: [
            Text(s.htpGoal, style: const TextStyle(fontSize: 16, height: 1.5)),
            const SizedBox(height: 24),
            _rule(context, AppColors.correct, 'A', s.htpGreen),
            const SizedBox(height: 12),
            _rule(context, AppColors.present, 'B', s.htpYellow),
            const SizedBox(height: 12),
            _rule(context, AppColors.absent, 'C', s.htpGrey),
            const SizedBox(height: 24),
            _bullet(context, Icons.lightbulb_outline, s.htpClue),
            const SizedBox(height: 12),
            _bullet(context, Icons.help_outline, s.htpHelp),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(s.done),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rule(BuildContext context, Color color, String letter, String text) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(
            letter,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 15))),
      ],
    );
  }

  Widget _bullet(BuildContext context, IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.accent, size: 22),
        const SizedBox(width: 14),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 15, height: 1.4))),
      ],
    );
  }
}
