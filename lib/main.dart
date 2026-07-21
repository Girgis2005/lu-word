import 'package:flutter/material.dart';

import 'config/app_lang.dart';
import 'config/theme.dart';
import 'data/categories.dart';
import 'data/words_ar.dart';
import 'screens/home_screen.dart';
import 'services/sound_service.dart';
import 'services/stats_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Only the critical service is awaited before the first frame paints.
  // (See cold-start hardening: heavy SDKs like AdMob must go post-frame.)
  try {
    await StatsService.init();
    langNotifier.value = StatsService.gameLang;
    ThemeService.applyAccent(StatsService.accentIndex);
  } catch (e) {
    debugPrint('StatsService.init failed: $e');
  }

  // Cheap, synchronous: make themed words typeable as guesses.
  registerCategoryWords();
  registerArabicWords();

  runApp(const LuWordApp());
}

class LuWordApp extends StatelessWidget {
  const LuWordApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([langNotifier, themeNotifier]),
      builder: (context, _) {
        final lang = langNotifier.value;
        return MaterialApp(
          title: 'Lu Word',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeService.modeFromIndex(StatsService.themeModeIndex),
          // Whole app mirrors for Arabic.
          builder: (context, child) => Directionality(
            textDirection:
                lang == WordLang.ar ? TextDirection.rtl : TextDirection.ltr,
            child: child!,
          ),
          home: const SplashScreen(),
        );
      },
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Start background music after the first frame (keeps cold start fast).
    WidgetsBinding.instance.addPostFrameCallback((_) => SoundService.startMusic());
    // Fire-and-forget; splash holds briefly then routes to home.
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(22),
              ),
              alignment: Alignment.center,
              child: const Text(
                'Lu',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Lu Word',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
