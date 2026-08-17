# TimeFlow

A sleek, dark-mode Gen-Z Timer & Stopwatch app built with Flutter — neon
purple/pink/blue gradients, up to 5 concurrent stopwatches with CSV
export, interval-beeping countdown timers, and a full settings + account
system with local OAuth-style auth.

## Getting started

This repo ships the `lib/`, `assets/`, and `pubspec.yaml` for the app.
Native `android/` and `ios/` platform folders aren't included (they're
generated binaries/config specific to your machine & bundle ID), so the
first time you open this project run:

```bash
cd timeflow
flutter create --platforms=android,ios .   # generates android/ and ios/
flutter pub get
```

Sound clips are already bundled in `assets/sounds/` (4 interval sounds,
2 end sounds, 1 final-countdown clip) and wired up in Settings > Alarm,
where you can pick and preview each one.

Run it:

```bash
flutter run
```

## Project structure

```
lib/
  main.dart                    # entry point, providers, MaterialApp
  theme/                       # colors + selectable app themes
  models/                      # plain data classes (Stopwatch, Lap, Timer, User...)
  repositories/                # data layer: persistence, CSV, alerts, auth
  providers/                   # ChangeNotifier state that screens listen to
  shell/app_shell.dart         # bottom-nav container (Home/Presets/Stats/Settings)
  screens/
    home_screen.dart
    timer_screen.dart
    stopwatch_screen.dart
    presets_screen.dart
    settings_screen.dart
    account_screen.dart
    auth/
      splash_screen.dart
      login_screen.dart
      register_screen.dart
      forgot_password_screen.dart
  widgets/                     # shared UI: cards, buttons, nav, stopwatch card
  utils/                       # time formatting, form validators
```

## Feature notes

- **Stopwatch**: `StopwatchScreen` renders a column of `StopwatchCard`s
  from `StopwatchProvider`, backed by `StopwatchRepository`. Up to 5
  stopwatches can run side by side, each optionally named, with its own
  laps and its own "Export as CSV" action, plus a combined "export all"
  in the app bar. `CsvRepository` builds and shares the files.
- **Timer**: `TimerProvider` runs a real countdown and fires an interval
  beep every `intervalDuration` (configurable in the sheet on
  `TimerScreen`) via `AlertRepository`, plus a louder alarm at zero.
- **Settings**: theme picker, alarm (interval/end sound, snooze),
  vibration, stopwatch precision (sec/ms), CSV export mode (CSV only vs.
  CSV + summary), timer notifications, lock-screen display, and a
  floating-window toggle — all persisted via `SettingsRepository`
  (SharedPreferences). The lock-screen / notification / floating toggles
  are UI-level switches; wiring them to real OS behavior needs
  platform-specific work (e.g. `flutter_local_notifications`,
  a native overlay window) which isn't included here.
- **Auth**: `AuthRepository` is a self-contained local mock (no backend
  required) supporting register (name/age/sex/purpose survey stored on
  the account), login, logout, "OAuth" provider buttons, and a
  forgot-password flow with a reset code. Swap it for real OAuth SDKs
  (`google_sign_in`, `sign_in_with_apple`) or a backend call when ready.

## Packages used

`provider`, `shared_preferences`, `path_provider`, `csv`, `share_plus`,
`vibration`, `audioplayers`, `google_fonts`.
