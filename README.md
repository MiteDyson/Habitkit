# Habitkit

A habit tracker built with Flutter, with streaks, grid views and interactive Android home screen widgets.

> An unofficial clone made for learning. Not affiliated with or endorsed by the original HabitKit app or its developer.

## Features

- Habits with custom icons and colours
- Grid, history and statistics views
- Streak goals, notes and reminders
- Reorder and archive habits
- Light and dark themes, with an optional dark-mode gradient
- JSON backup (export and import)

## Home screen widgets (Android)

You can add several copies of each widget and tap squares to complete habits.

| Widget | What it shows |
|---|---|
| Single habit | One habit: 5 days, heatmap or month, depending on size |
| 4 habits | Up to four chosen habits over 7 days |
| All habits | Every habit over 7 days, resizable and scrollable |

## How it works

### App architecture

```mermaid
flowchart TD
    UI[Screens and widgets] --> State[HabitProvider]
    State --> DB[(SQLite)]
    State --> Prefs[(Shared preferences)]
    State --> Notify[Reminders]
    State --> Sync[Widget sync]
    Sync --> Home[Home screen widgets]
```

### Completing a habit from a widget

```mermaid
flowchart LR
    A[Tap a square] --> B[Android broadcast]
    B --> C[Dart background callback]
    C --> D[(Update SQLite)]
    D --> E[Redraw all widgets]
    D --> F[App reloads when reopened]
```

### Single-habit widget sizing

```mermaid
flowchart TD
    A[Widget resized] --> B{One row?}
    B -- Yes --> C[5-day view]
    B -- No --> D{About 4x4 or bigger?}
    D -- Yes --> E[Month view]
    D -- No --> F[Heatmap]
```

## Tech stack

- Flutter and Dart, with Provider for state
- sqflite and shared_preferences for storage
- flutter_local_notifications for reminders
- home_widget with native Kotlin widgets

## Getting started

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install) and Android Studio.

```bash
git clone https://github.com/MiteDyson/Habitkit.git
cd Habitkit
flutter pub get
flutter run
```

Habit icons are chosen at runtime, so release builds need icon tree shaking turned off:

```bash
flutter build apk --release --no-tree-shake-icons
```

## Project structure

```
lib/
├── models/     Data models
├── screens/    Home, habit, stats and settings screens
├── services/   Database, notifications, widgets
├── state/      App state
├── theme/      Theming
├── utils/      Helpers
└── widgets/    Reusable UI
android/app/src/main/   Native widget code and layouts
```
