import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/timer_session_model.dart';
import '../repositories/alert_repository.dart';
import '../repositories/settings_repository.dart';

enum TimerStatus { idle, running, paused, finished }

class TimerProvider extends ChangeNotifier {
  final AlertRepository _alertRepo;
  final SettingsRepository _settingsRepo;
  Timer? _ticker;

  TimerProvider({AlertRepository? alertRepository, SettingsRepository? settingsRepository})
      : _alertRepo = alertRepository ?? AlertRepository(),
        _settingsRepo = settingsRepository ?? SettingsRepository();

  TimerStatus status = TimerStatus.idle;
  Duration totalDuration = const Duration(minutes: 10);
  Duration? intervalDuration = const Duration(minutes: 2);
  Duration remaining = const Duration(minutes: 10);
  String label = 'Focus Timer';

  Duration _sinceLastBeep = Duration.zero;
  bool _countdownFiredForThisRun = false;
  final List<TimerSessionModel> recentTimers = [];

  // Cached settings to avoid redundant disk reads during ticking
  bool _cachedCountdownOn = true;
  bool _cachedSoundOn = true;
  bool _cachedVibrationOn = true;
  String _cachedIntervalSoundId = 'interval_1';
  String _cachedEndSoundId = 'end_1';
  bool _cachedIntervalSoundOn = true;

  double get progress => totalDuration.inMilliseconds == 0
      ? 0
      : 1 - (remaining.inMilliseconds / totalDuration.inMilliseconds);

  void configure({
    required Duration duration,
    Duration? interval,
    String label = 'Focus Timer',
  }) {
    _ticker?.cancel();
    totalDuration = duration;
    intervalDuration = interval;
    remaining = duration;
    this.label = label;
    status = TimerStatus.idle;
    _sinceLastBeep = Duration.zero;
    _countdownFiredForThisRun = false;
    notifyListeners();
  }

  Future<void> start() async {
    if (status == TimerStatus.running) return;

    // Pre-load settings once before starting the ticker
    _cachedCountdownOn = await _settingsRepo.loadCountdownEnabled();
    _cachedIntervalSoundOn = await _settingsRepo.loadIntervalSound();
    _cachedSoundOn = await _settingsRepo.loadEndSound();
    _cachedVibrationOn = await _settingsRepo.loadVibration();
    _cachedIntervalSoundId = await _settingsRepo.loadIntervalSoundId();
    _cachedEndSoundId = await _settingsRepo.loadEndSoundId();

    status = TimerStatus.running;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    notifyListeners();
  }

  void pause() {
    _ticker?.cancel();
    status = TimerStatus.paused;
    notifyListeners();
  }

  void resume() => start();

  void reset() {
    _ticker?.cancel();
    remaining = totalDuration;
    status = TimerStatus.idle;
    _sinceLastBeep = Duration.zero;
    _countdownFiredForThisRun = false;
    notifyListeners();
  }

  void stop() {
    _ticker?.cancel();
    status = TimerStatus.idle;
    remaining = totalDuration;
    _sinceLastBeep = Duration.zero;
    _countdownFiredForThisRun = false;
    notifyListeners();
  }

  Future<void> _tick() async {
    remaining -= const Duration(seconds: 1);
    _sinceLastBeep += const Duration(seconds: 1);

    if (remaining.inSeconds <= 0) {
      await _finish();
      return;
    }

    // Final 3-second countdown clip
    if (_cachedCountdownOn &&
        !_countdownFiredForThisRun &&
        remaining.inSeconds == 3 &&
        totalDuration.inSeconds > 3) {
      _countdownFiredForThisRun = true;
      _alertRepo.playCountdown(vibrate: _cachedVibrationOn);
      notifyListeners();
      return;
    }

    final interval = intervalDuration;
    if (interval != null &&
        interval.inSeconds > 0 &&
        _sinceLastBeep >= interval &&
        remaining.inSeconds > 3) {
      _sinceLastBeep = Duration.zero;
      if (_cachedIntervalSoundOn) {
        _alertRepo.playIntervalBeep(_cachedIntervalSoundId, vibrate: _cachedVibrationOn);
      } else if (_cachedVibrationOn) {
        _alertRepo.vibrateOnly();
      }
    }
    notifyListeners();
  }

  Future<void> _finish() async {
    _ticker?.cancel();
    status = TimerStatus.finished;
    remaining = Duration.zero;

    if (_cachedSoundOn) {
      _alertRepo.playEndAlarm(_cachedEndSoundId, vibrate: _cachedVibrationOn);
    } else if (_cachedVibrationOn) {
      _alertRepo.vibrateOnly(pattern: const [0, 300, 100, 300, 100, 300]);
    }
    recentTimers.insert(
      0,
      TimerSessionModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        label: label,
        totalDuration: totalDuration,
        intervalDuration: intervalDuration,
        createdAt: DateTime.now(),
      ),
    );
    if (recentTimers.length > 10) recentTimers.removeLast();
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _alertRepo.dispose();
    super.dispose();
  }
}
