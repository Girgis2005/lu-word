import '../data/categories.dart';

/// All user-facing UI text, localized by [WordLang]. Use `S(lang).xxx`.
class S {
  const S(this.lang);
  final WordLang lang;

  bool get ar => lang == WordLang.ar;
  String _t(String en, String arr) => ar ? arr : en;

  // Home
  String get tagline => _t('Word & number puzzles', 'ألعاب كلمات وأرقام');
  String get play => _t('Play', 'العب');
  String get playSubtitle => _t('Endless words with clues', 'كلمات بلا نهاية مع تلميحات');
  String get daily => _t('Daily Challenge', 'تحدي اليوم');
  String get crossword => _t('Crossword', 'كلمات متقاطعة');
  String get crosswordSubtitle =>
      _t('Classic crossing-words puzzle', 'لغز الكلمات المتقاطعة الكلاسيكي');
  String get mathCross => _t('Math Cross', 'أرقام متقاطعة');
  String get mathSubtitle => _t('Fill the number grid', 'املا شبكة الأرقام');
  String get newBadge => _t('NEW', 'جديد');
  String get playedBadge => _t('PLAYED', 'اتلعب');
  String dailyDone(int streak) =>
      _t('Done today · 🔥 $streak day streak', 'اتعمل النهاردة · 🔥 سلسلة $streak يوم');
  String dailyOpen(int streak) =>
      _t('One word a day · 🔥 $streak streak', 'كلمة كل يوم · 🔥 سلسلة $streak');

  // Stats
  String get played => _t('Played', 'لعبت');
  String get winRate => _t('Win Rate', 'نسبة الفوز');
  String get streak => _t('Streak', 'السلسلة');
  String get best => _t('Best', 'الأفضل');
  String get solved => _t('solved', 'محلولة');

  // Game
  String get hint => _t('Hint', 'تلميح');
  String get reveal => _t('Reveal', 'كشف');
  String get home => _t('Home', 'الرئيسية');
  String get next => _t('Next', 'التالي');
  String get nextWord => _t('Next Word', 'كلمة تانية');
  String get nextPuzzle => _t('Next Puzzle', 'لغز تاني');
  String get youGotIt => _t('You got it!', 'برافو عليك!');
  String get outOfGuesses => _t('Out of guesses', 'خلصت المحاولات');
  String get theWordWas => _t('The word was', 'الكلمة كانت');
  String get comeBackTomorrow =>
      _t('Come back tomorrow for a new word', 'تعالى بكرة لكلمة جديدة');
  String playTitle(int n) => _t('Play · $n solved', 'العب · $n محلولة');
  String dailyTitle(int n) => _t('Daily #$n', 'يومي #$n');
  String get fieldUnknown => _t('❓ Word', '❓ كلمة');
  String get oneLetterInSpot =>
      _t('one letter is in its spot', 'حرف واحد في مكانه الصح');

  // Crossword
  String crosswordTitle(int n) => _t('Crossword · $n solved', 'كلمات متقاطعة · $n محلولة');
  String get across => _t('Across', 'أفقي');
  String get down => _t('Down', 'رأسي');
  String letters(int n) => _t('$n letters', '$n حروف');
  String get solvedExcl => _t('Solved!', 'حليتها!');
  String get someWrong =>
      _t('Some letters are wrong — check the red ones', 'فيه حروف غلط — بصّ على الأحمر');

  // Math
  String mathTitle(int n) => _t('Math Cross · $n solved', 'أرقام متقاطعة · $n محلولة');
  String get mathHelp => _t(
      'Fill the blanks so every row and column equation is correct',
      'املا الفراغات بحيث كل معادلة (أفقي وعمودي) تطلع صح');
  String get correctExcl => _t('Correct!', 'صح!');
  String get notQuite =>
      _t('Not quite — check your sums', 'مش مظبوط — راجع الحساب');

  // Misc
  String get langLabel => _t('English', 'العربية');

  // Settings
  String get settings => _t('Settings', 'الإعدادات');
  String get themeColor => _t('Theme color', 'لون الثيم');
  String get appearance => _t('Appearance', 'المظهر');
  String get modeSystem => _t('System', 'النظام');
  String get modeLight => _t('Light', 'فاتح');
  String get modeDark => _t('Dark', 'غامق');
  String get sound => _t('Sound effects', 'المؤثرات الصوتية');
  String get music => _t('Music', 'الموسيقى');
  String get language => _t('Language', 'اللغة');
  String get howToPlay => _t('How to play', 'إزاي تلعب');
  String get done => _t('Done', 'تمام');

  // How to play
  String get htpTitle => _t('How to play', 'إزاي تلعب');
  String get htpGoal => _t(
      'Guess the hidden word. You have a few tries — the number of tries grows with the word length.',
      'خمّن الكلمة المخفية. عندك كذا محاولة — وعددها بيزيد مع طول الكلمة.');
  String get htpGreen =>
      _t('Green: right letter, right spot', 'أخضر: الحرف صح وفي مكانه');
  String get htpYellow => _t(
      'Yellow: letter is in the word, wrong spot', 'أصفر: الحرف في الكلمة بس مكانه غلط');
  String get htpGrey =>
      _t('Grey: letter is not in the word', 'رمادي: الحرف مش في الكلمة');
  String get htpClue => _t(
      'The line above the grid tells you the topic and a clue.',
      'السطر اللي فوق الشبكة بيقولك الموضوع وتلميح عن الكلمة.');
  String get htpHelp => _t(
      'Stuck? Use a Hint or Reveal a letter — they cost coins.',
      'محتاج مساعدة؟ استخدم تلميح أو اكشف حرف — بيكلّفوا عملات.');

  // Coins / ads
  String get coins => _t('Coins', 'العملات');
  String get notEnoughCoins => _t('Not enough coins', 'العملات مش كفاية');
  String get watchAdForCoins =>
      _t('Watch an ad for +50 coins', 'شوف إعلان وخد +50 عملة');
  String get watchAd => _t('Watch ad', 'شوف إعلان');
  String coinsAdded(int n) => _t('+$n coins', '+$n عملة');
  String get cancel => _t('Cancel', 'إلغاء');

  String get revealClue =>
      _t('Watch a video for the clue', 'شوف فيديو عشان التلميح');

  // Daily lock
  String get dailyDoneTitle => _t('Daily done!', 'خلصت تحدي اليوم!');
  String get comeBackTomorrowLong => _t(
      'You already played today. Come back tomorrow for a new word.',
      'لعبت النهاردة خلاص. تعالى بكرة لكلمة جديدة.');
  String get typeAGuess => _t('Tap to type', 'دوس عشان تكتب');

  // Difficulty
  String get chooseDifficulty => _t('Choose difficulty', 'اختار المستوى');
  String get easy => _t('Easy', 'سهل');
  String get medium => _t('Medium', 'متوسط');
  String get hard => _t('Hard', 'صعب');
  String get expert => _t('Expert', 'خبير');

  // Math game UI
  String get hintWord => _t('Hint', 'تلميح');
  String mistakes(int n) => _t('Mistakes: $n', 'أخطاء: $n');
  String get noBlankSelected => _t('Pick a blank cell first', 'اختار خانة فاضية الأول');

  // Share
  String get share => _t('Share', 'شارك');
  String get shareEnvNote =>
      _t('Lu Word', 'Lu Word');
}
