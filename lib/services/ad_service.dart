import 'package:flutter/material.dart';

import '../config/strings.dart';
import '../config/theme.dart';
import '../data/categories.dart';
import 'stats_service.dart';

/// Rewarded-ad placeholder. Real AdMob keys are added later — when they are,
/// replace the dialog body with a real rewarded ad load/show and grant the
/// reward in the onReward callback. The public API stays the same.
class AdService {
  AdService._();

  /// Show a (placeholder) rewarded ad. Returns true if "watched".
  /// When real AdMob keys arrive, replace the dialog with a real rewarded ad.
  static Future<bool> show(
    BuildContext context,
    WordLang lang, {
    String? message,
  }) async {
    final s = S(lang);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.play_circle_outline, size: 40, color: AppColors.accent),
        title: Text(message ?? s.watchAd, textAlign: TextAlign.center),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.accent),
            child: Text(s.watchAd),
          ),
        ],
      ),
    );
    return ok == true;
  }

  /// Offer the player coins "for watching an ad". Returns true if granted.
  static Future<bool> rewardCoins(
    BuildContext context,
    WordLang lang, {
    int coins = 50,
  }) async {
    final granted = await show(context, lang, message: S(lang).watchAdForCoins);
    if (granted) {
      await StatsService.addCoins(coins);
      return true;
    }
    return false;
  }
}
