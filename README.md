# Lu Word

A Wordle-style word puzzle built in Flutter — part of the **Lu** family.

Guess the hidden word in six tries. Each guess colours every letter: correct and in place,
in the word but misplaced, or not in the word at all.

## Modes

| Mode | What you do |
|------|-------------|
| **Daily** | One puzzle per day, identical for every player, resets at midnight |
| **Practice** | Unlimited rounds — play as long as you want |

## Features

- Colour-coded feedback on every guess
- On-screen keyboard that tracks which letters you have ruled out
- Fully offline — the word list ships with the app, no network needed
- Streak and statistics tracking, stored locally
- Light / dark / system themes

## Build & run

```bash
flutter pub get
flutter analyze
flutter build apk --release   # -> build/app/outputs/flutter-apk/app-release.apk
```

Requires the Flutter SDK.
