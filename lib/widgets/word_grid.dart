import 'package:flutter/material.dart';

import '../config/theme.dart';
import '../models/game_controller.dart';
import '../models/game_state.dart';

/// The board of letter tiles. Rows = [GameController.maxGuesses],
/// columns = [GameController.wordLength]. Tile size adapts to fit the width.
class WordGrid extends StatelessWidget {
  const WordGrid({super.key, required this.controller, this.rtl = false});

  final GameController controller;
  final bool rtl;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final len = controller.wordLength;

    // Fit tiles to available width (leave horizontal padding).
    final maxWidth = MediaQuery.of(context).size.width - 32;
    const gap = 8.0;
    final size = ((maxWidth - gap * len) / len).clamp(40.0, 60.0);

    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(controller.maxGuesses, (row) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: _buildRow(row, isDark, size),
          );
        }),
      ),
    );
  }

  Widget _buildRow(int row, bool isDark, double size) {
    final len = controller.wordLength;

    // Submitted row.
    if (row < controller.board.length) {
      final results = controller.board[row];
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(len, (col) {
          return _Tile(
            letter: results[col].letter.toUpperCase(),
            status: results[col].status,
            isDark: isDark,
            size: size,
          );
        }),
      );
    }

    // Active row (currently typing).
    if (row == controller.board.length && !controller.isOver) {
      final guess = controller.currentGuess;
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(len, (col) {
          final hasLetter = col < guess.length;
          final ghost = controller.revealed[col];
          return _Tile(
            letter: hasLetter ? guess[col].toUpperCase() : '',
            ghost: !hasLetter ? ghost?.toUpperCase() : null,
            status: LetterStatus.empty,
            isDark: isDark,
            filled: hasLetter,
            size: size,
          );
        }),
      );
    }

    // Empty future row.
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        len,
        (_) => _Tile(
          letter: '',
          status: LetterStatus.empty,
          isDark: isDark,
          size: size,
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.letter,
    required this.status,
    required this.isDark,
    required this.size,
    this.filled = false,
    this.ghost,
  });

  final String letter;
  final LetterStatus status;
  final bool isDark;
  final double size;
  final bool filled;

  /// Faint, revealed-by-video letter shown when the cell is empty.
  final String? ghost;

  Color _bg() {
    switch (status) {
      case LetterStatus.correct:
        return AppColors.correct;
      case LetterStatus.present:
        return AppColors.present;
      case LetterStatus.absent:
        return AppColors.absent;
      case LetterStatus.empty:
        return isDark ? AppColors.darkTile : AppColors.lightTile;
    }
  }

  Color _border() {
    if (status != LetterStatus.empty) return _bg();
    if (filled) return AppColors.accentBright;
    return isDark ? AppColors.darkBorder : AppColors.lightBorder;
  }

  Color _textColor() {
    if (status == LetterStatus.empty) {
      return isDark ? Colors.white : const Color(0xFF1A1A2E);
    }
    return status == LetterStatus.present
        ? const Color(0xFF1A1A2E)
        : Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    final showGhost = letter.isEmpty && ghost != null;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _bg(),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _border(), width: 2),
      ),
      alignment: Alignment.center,
      child: Text(
        showGhost ? ghost! : letter,
        style: TextStyle(
          fontSize: size * 0.46,
          fontWeight: FontWeight.bold,
          color: showGhost
              ? AppColors.correct.withValues(alpha: 0.45)
              : _textColor(),
        ),
      ),
    );
  }
}
