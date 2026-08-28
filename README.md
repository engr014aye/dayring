# Dayrings - Clean Habit Tracker

Dayrings is a premium, minimalistic, and offline-first habit-tracking application built with Flutter. It utilizes Riverpod for clean state management and SQLite for local storage.

## 🚀 Key Features

- **Daily Visual Loops**: Concentric glowing progress rings paint daily stats dynamically.
- **Offline-First Storage**: Powered by `sqflite` (SQLite) ensuring absolute privacy and speed.
- **Streak Statistics**: Computes current and longest streaks, plus a 30-day completion rate.
- **Onboarding Flow**: Smooth introduction screens to guide first-time users.
- **Theme Modes**: Dark Mode (Cyber Obsidian) and Light Mode (Clean Slate) support.

## 📁 Architecture & File Structure

```text
lib/
├── core/
│   ├── db/
│   │   ├── database.dart             # SQLite Helper instance
│   │   └── tables.dart               # SQL schemas
│   ├── theme/
│   │   ├── app_colors.dart           # Dark/Light color schemes
│   │   ├── app_theme.dart            # ThemeData definitions
│   │   └── theme_mode_provider.dart  # Theme notifier
│   └── utils/
│       └── streak_calculator.dart    # Streak and rate statistics
├── features/
│   ├── habits/
│   │   ├── providers/
│   │   │   └── habit_providers.dart  # State providers & mock generators
│   │   ├── screens/
│   │   │   ├── add_edit_habit_screen.dart # Habit creator/modifier form
│   │   │   ├── habit_detail_screen.dart   # Metric dashboard & calendar
│   │   │   └── home_screen.dart           # Dashboard with global ring summary
│   │   └── widgets/
│   │       ├── habit_ring_tile.dart       # Habit list row containing custom ring
│   │       └── progress_ring_painter.dart # Custom progress ring custom painter
│   └── onboarding/
│       └── screens/
│           └── onboarding_screen.dart     # PageView introductory slideshow
├── app.dart                               # Router & MaterialApp wrapper
└── main.dart                              # Entrypoint with ProviderScope
```

## 🛠️ Run & Verify

1. Run dependencies installation:
   ```bash
   flutter pub get
   ```
2. Run code analyzer to ensure 0 warnings:
   ```bash
   flutter analyze
   ```
3. Run test specs:
   ```bash
   flutter test
   ```
4. Run locally on emulator or physical device:
   ```bash
   flutter run
   ```
