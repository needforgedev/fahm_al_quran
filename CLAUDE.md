# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Understanding the Quran is a Flutter app for learning Quranic Arabic vocabulary through spaced repetition flashcards. Uses a 4.3MB JSON dataset of 1100 enriched Quranic words with meanings, grammar, verse examples, and tafsir.

## Build & Run Commands

```bash
flutter run                    # Run on connected device/emulator
flutter run -d chrome          # Run on web
flutter build apk              # Build Android APK
flutter build ios              # Build iOS
flutter test                   # Run all tests
flutter test test/widget_test.dart  # Run a single test file
flutter analyze                # Run static analysis (uses flutter_lints)
```

## Architecture

```
lib/
├── main.dart              # Entry point, MultiProvider setup, MainLayout (bottom tab nav via IndexedStack + NavigationProvider)
├── theme/
│   └── app_colors.dart    # Centralized color system (surface, primary/green, secondary/gold, tertiary/brown, gradients)
├── models/
│   ├── quran_word.dart    # QuranWord + VerseExample data classes (maps to JSON dataset)
│   ├── word_progress.dart # WordProgress + MasteryLevel enum (spaced repetition state per word)
│   └── user_stats.dart    # UserStats (streak, weekly activity, review sessions)
├── services/
│   ├── quran_data_service.dart        # Loads & caches JSON from assets/quran_words_enriched.json
│   ├── progress_service.dart          # SharedPreferences persistence for progress & stats
│   └── spaced_repetition_service.dart # Simplified SM-2 algorithm (quality: 0=Again, 3=Good, 5=Easy)
├── providers/
│   ├── quran_data_provider.dart  # ChangeNotifier: word list, word of the day
│   ├── progress_provider.dart    # ChangeNotifier: user progress, streak, accuracy, weekly activity
│   ├── flashcard_provider.dart   # ChangeNotifier: session deck, current card index
│   └── navigation_provider.dart  # ChangeNotifier: bottom tab index
└── screens/
    ├── home_screen.dart               # Dashboard with real progress, bento grid actions, word of the day
    ├── flashcard_front_screen.dart     # Flashcard with flip animation, real data, spaced repetition review
    ├── flashcard_back_screen.dart      # Placeholder (unused)
    └── progress_overview_screen.dart   # Stats, milestones, weekly activity chart
```

## Key Conventions

- **State management**: Provider (ChangeNotifier pattern). 4 providers wired via MultiProvider in main.dart.
- **Persistence**: SharedPreferences for word progress and user stats.
- **Navigation**: Bottom tab bar with NavigationProvider. Screens can switch tabs via `context.read<NavigationProvider>().switchTo(index)`.
- **Typography**: Uses `google_fonts` package — Manrope (headings), Inter (body/UI), Amiri (Arabic/Quranic text).
- **Colors**: Always use constants from `AppColors` in `theme/app_colors.dart`. Do not use hardcoded color values.
- **Linting**: `flutter_lints` package (standard Flutter recommended rules). Run `flutter analyze` to check.
- **Dart SDK**: >=3.11.0
- **Android**: Kotlin DSL (`build.gradle.kts`), Java 17, namespace `com.example.fahm_al_quran`

## Data

- `assets/quran_words_enriched.json` — 4.3MB, 1100 entries (800 words, 300 phrases)
- Each entry: rank, arabic, transliteration, meaning, frequency, grammatical info, 2 verse examples with tafsir
- Loaded once at startup via QuranDataService, cached in memory
- Spaced repetition uses simplified SM-2: Again resets, Good schedules 1d→6d→EF*interval, Easy starts at 4d
