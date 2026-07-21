import 'package:flutter/foundation.dart';

import '../data/categories.dart';

/// App-wide current UI/gameplay language. Changing it rebuilds the whole app
/// (direction + text) via the [ValueListenableBuilder] in main.
final ValueNotifier<WordLang> langNotifier = ValueNotifier<WordLang>(WordLang.en);

/// Bumped whenever the theme (accent or mode) changes, to rebuild MaterialApp.
final ValueNotifier<int> themeNotifier = ValueNotifier<int>(0);
