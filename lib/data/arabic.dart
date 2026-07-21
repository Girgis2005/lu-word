/// Arabic gameplay support: the canonical letter set, keyboard layout, and a
/// light normalizer so variant letter forms still match.
///
/// Word data uses ONLY the canonical letters below (no hamza-on-alef, no ى, no
/// ؤ/ئ), which keeps the game fair and the per-tile rendering clean.
library;

/// Canonical Arabic letters used by the game (28 letters + ة).
const String kArabicLetters = 'ابتثجحخدذرزسشصضطظعغفقكلمنهوية';

/// Keyboard rows for Arabic — only canonical letters (28 + ة), three rows.
const List<String> kArabicKeyboardRows = [
  'ضصثقفغعهخح',
  'جدشسيبلاتن',
  'مكطظزرذوة',
];

/// Normalize common variant forms to the canonical set, so a guess typed with
/// (or data containing) a variant still matches.
String normalizeArabic(String s) {
  final sb = StringBuffer();
  for (final ch in s.split('')) {
    switch (ch) {
      case 'أ':
      case 'إ':
      case 'آ':
      case 'ٱ':
        sb.write('ا');
        break;
      case 'ى':
        sb.write('ي');
        break;
      case 'ؤ':
        sb.write('و');
        break;
      case 'ئ':
        sb.write('ي');
        break;
      case 'ء':
        break; // drop bare hamza
      default:
        sb.write(ch);
    }
  }
  return sb.toString();
}

/// True if [w] uses only canonical letters (for data validation).
bool isCanonicalArabic(String w) {
  for (final ch in w.split('')) {
    if (!kArabicLetters.contains(ch)) return false;
  }
  return true;
}
