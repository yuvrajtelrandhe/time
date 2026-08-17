import 'package:flutter/foundation.dart';
import '../repositories/settings_repository.dart';
import '../theme/app_theme.dart';

class SettingsProvider extends ChangeNotifier {
  final SettingsRepository _repo;
  SettingsProvider({SettingsRepository? repository})
      : _repo = repository ?? SettingsRepository() {
    _load();
  }

  bool _loaded = false;
  bool get loaded => _loaded;

  AppThemeStyle theme = AppThemeStyle.midnight;
  bool snoozeEnabled = true;
  int snoozeMinutes = 5;
  bool intervalSoundEnabled = true;
  bool endSoundEnabled = true;
  String intervalSoundId = 'interval_1';
  String endSoundId = 'end_1';
  bool countdownEnabled = true;
  bool vibrationEnabled = true;
  StopwatchPrecision precision = StopwatchPrecision.milliseconds;
  CsvExportMode csvMode = CsvExportMode.csvOnly;
  bool timerNotifications = true;
  bool showOnLockScreen = true;
  bool floatingActive = false;

  Future<void> _load() async {
    theme = await _repo.loadTheme();
    snoozeEnabled = await _repo.loadSnoozeEnabled();
    snoozeMinutes = await _repo.loadSnoozeMinutes();
    intervalSoundEnabled = await _repo.loadIntervalSound();
    endSoundEnabled = await _repo.loadEndSound();
    intervalSoundId = await _repo.loadIntervalSoundId();
    endSoundId = await _repo.loadEndSoundId();
    countdownEnabled = await _repo.loadCountdownEnabled();
    vibrationEnabled = await _repo.loadVibration();
    precision = await _repo.loadPrecision();
    csvMode = await _repo.loadCsvMode();
    timerNotifications = await _repo.loadTimerNotifications();
    showOnLockScreen = await _repo.loadShowOnLockScreen();
    floatingActive = await _repo.loadFloatingActive();
    _loaded = true;
    notifyListeners();
  }

  Future<void> setTheme(AppThemeStyle style) async {
    theme = style;
    notifyListeners();
    await _repo.saveTheme(style);
  }

  Future<void> setSnoozeEnabled(bool v) async {
    snoozeEnabled = v;
    notifyListeners();
    await _repo.saveSnoozeEnabled(v);
  }

  Future<void> setSnoozeMinutes(int v) async {
    snoozeMinutes = v;
    notifyListeners();
    await _repo.saveSnoozeMinutes(v);
  }

  Future<void> setIntervalSound(bool v) async {
    intervalSoundEnabled = v;
    notifyListeners();
    await _repo.saveIntervalSound(v);
  }

  Future<void> setEndSound(bool v) async {
    endSoundEnabled = v;
    notifyListeners();
    await _repo.saveEndSound(v);
  }

  Future<void> setIntervalSoundId(String id) async {
    intervalSoundId = id;
    notifyListeners();
    await _repo.saveIntervalSoundId(id);
  }

  Future<void> setEndSoundId(String id) async {
    endSoundId = id;
    notifyListeners();
    await _repo.saveEndSoundId(id);
  }

  Future<void> setCountdownEnabled(bool v) async {
    countdownEnabled = v;
    notifyListeners();
    await _repo.saveCountdownEnabled(v);
  }

  Future<void> setVibration(bool v) async {
    vibrationEnabled = v;
    notifyListeners();
    await _repo.saveVibration(v);
  }

  Future<void> setPrecision(StopwatchPrecision p) async {
    precision = p;
    notifyListeners();
    await _repo.savePrecision(p);
  }

  Future<void> setCsvMode(CsvExportMode m) async {
    csvMode = m;
    notifyListeners();
    await _repo.saveCsvMode(m);
  }

  Future<void> setTimerNotifications(bool v) async {
    timerNotifications = v;
    notifyListeners();
    await _repo.saveTimerNotifications(v);
  }

  Future<void> setShowOnLockScreen(bool v) async {
    showOnLockScreen = v;
    notifyListeners();
    await _repo.saveShowOnLockScreen(v);
  }

  Future<void> setFloatingActive(bool v) async {
    floatingActive = v;
    notifyListeners();
    await _repo.saveFloatingActive(v);
  }
}
