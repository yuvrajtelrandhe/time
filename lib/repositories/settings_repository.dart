import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';

/// How stopwatch time should be measured / displayed.
enum StopwatchPrecision { seconds, milliseconds }

/// What CSV export should include.
enum CsvExportMode { csvOnly, csvWithSummary }

/// Persists and loads every user-configurable setting under
/// Settings, backed by SharedPreferences.
class SettingsRepository {
  static const _kTheme = 'settings.theme';
  static const _kSnooze = 'settings.snoozeEnabled';
  static const _kSnoozeMinutes = 'settings.snoozeMinutes';
  static const _kIntervalSound = 'settings.intervalSoundEnabled';
  static const _kEndSound = 'settings.endSoundEnabled';
  static const _kIntervalSoundId = 'settings.intervalSoundId';
  static const _kEndSoundId = 'settings.endSoundId';
  static const _kCountdownEnabled = 'settings.countdownEnabled';
  static const _kVibration = 'settings.vibrationEnabled';
  static const _kPrecision = 'settings.precision';
  static const _kCsvMode = 'settings.csvMode';
  static const _kTimerNotifications = 'settings.timerNotifications';
  static const _kShowOnLockScreen = 'settings.showOnLockScreen';
  static const _kFloatingActive = 'settings.floatingActive';

  Future<AppThemeStyle> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final index = prefs.getInt(_kTheme) ?? 0;
    return AppThemeStyle.values[index.clamp(0, AppThemeStyle.values.length - 1).toInt()];
  }

  Future<void> saveTheme(AppThemeStyle style) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kTheme, style.index);
  }

  Future<bool> loadSnoozeEnabled() async =>
      (await SharedPreferences.getInstance()).getBool(_kSnooze) ?? true;
  Future<void> saveSnoozeEnabled(bool v) async =>
      (await SharedPreferences.getInstance()).setBool(_kSnooze, v);

  Future<int> loadSnoozeMinutes() async =>
      (await SharedPreferences.getInstance()).getInt(_kSnoozeMinutes) ?? 5;
  Future<void> saveSnoozeMinutes(int v) async =>
      (await SharedPreferences.getInstance()).setInt(_kSnoozeMinutes, v);

  Future<bool> loadIntervalSound() async =>
      (await SharedPreferences.getInstance()).getBool(_kIntervalSound) ?? true;
  Future<void> saveIntervalSound(bool v) async =>
      (await SharedPreferences.getInstance()).setBool(_kIntervalSound, v);

  Future<bool> loadEndSound() async =>
      (await SharedPreferences.getInstance()).getBool(_kEndSound) ?? true;
  Future<void> saveEndSound(bool v) async =>
      (await SharedPreferences.getInstance()).setBool(_kEndSound, v);

  Future<String> loadIntervalSoundId() async =>
      (await SharedPreferences.getInstance()).getString(_kIntervalSoundId) ?? 'interval_1';
  Future<void> saveIntervalSoundId(String id) async =>
      (await SharedPreferences.getInstance()).setString(_kIntervalSoundId, id);

  Future<String> loadEndSoundId() async =>
      (await SharedPreferences.getInstance()).getString(_kEndSoundId) ?? 'end_1';
  Future<void> saveEndSoundId(String id) async =>
      (await SharedPreferences.getInstance()).setString(_kEndSoundId, id);

  Future<bool> loadCountdownEnabled() async =>
      (await SharedPreferences.getInstance()).getBool(_kCountdownEnabled) ?? true;
  Future<void> saveCountdownEnabled(bool v) async =>
      (await SharedPreferences.getInstance()).setBool(_kCountdownEnabled, v);

  Future<bool> loadVibration() async =>
      (await SharedPreferences.getInstance()).getBool(_kVibration) ?? true;
  Future<void> saveVibration(bool v) async =>
      (await SharedPreferences.getInstance()).setBool(_kVibration, v);

  Future<StopwatchPrecision> loadPrecision() async {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getInt(_kPrecision) ?? 1;
    return StopwatchPrecision.values[v.clamp(0, 1).toInt()];
  }

  Future<void> savePrecision(StopwatchPrecision p) async =>
      (await SharedPreferences.getInstance()).setInt(_kPrecision, p.index);

  Future<CsvExportMode> loadCsvMode() async {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getInt(_kCsvMode) ?? 0;
    return CsvExportMode.values[v.clamp(0, 1).toInt()];
  }

  Future<void> saveCsvMode(CsvExportMode m) async =>
      (await SharedPreferences.getInstance()).setInt(_kCsvMode, m.index);

  Future<bool> loadTimerNotifications() async =>
      (await SharedPreferences.getInstance()).getBool(_kTimerNotifications) ??
      true;
  Future<void> saveTimerNotifications(bool v) async =>
      (await SharedPreferences.getInstance())
          .setBool(_kTimerNotifications, v);

  Future<bool> loadShowOnLockScreen() async =>
      (await SharedPreferences.getInstance()).getBool(_kShowOnLockScreen) ??
      true;
  Future<void> saveShowOnLockScreen(bool v) async =>
      (await SharedPreferences.getInstance()).setBool(_kShowOnLockScreen, v);

  Future<bool> loadFloatingActive() async =>
      (await SharedPreferences.getInstance()).getBool(_kFloatingActive) ??
      false;
  Future<void> saveFloatingActive(bool v) async =>
      (await SharedPreferences.getInstance()).setBool(_kFloatingActive, v);
}
