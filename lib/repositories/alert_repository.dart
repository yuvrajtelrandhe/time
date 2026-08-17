import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';
import '../models/sound_option_model.dart';

/// Plays the interval "beep", the final alarm, and the last-3-seconds
/// countdown clip for timers, plus device vibration — respecting the
/// user's choice of sound in Settings.
///
/// Each alert gets its own [AudioPlayer] instance so overlapping sounds
/// (e.g. an interval beep firing right as the countdown clip starts)
/// don't cut each other off.
class AlertRepository {
  final AudioPlayer _intervalPlayer = AudioPlayer();
  final AudioPlayer _endPlayer = AudioPlayer();
  final AudioPlayer _countdownPlayer = AudioPlayer();

  Future<void> playIntervalBeep(String soundId, {bool vibrate = true}) async {
    try {
      final sound = SoundCatalog.intervalById(soundId);
      await _intervalPlayer.stop();
      await _intervalPlayer.play(AssetSource(sound.asset));
    } catch (_) {
      // Asset missing or playback failed — fail silently, timer keeps running.
    }
    if (vibrate) await _vibrate(pattern: const [0, 120]);
  }

  Future<void> playEndAlarm(String soundId, {bool vibrate = true}) async {
    try {
      final sound = SoundCatalog.endById(soundId);
      await _endPlayer.stop();
      await _endPlayer.play(AssetSource(sound.asset));
    } catch (_) {}
    if (vibrate) await _vibrate(pattern: const [0, 300, 100, 300, 100, 300]);
  }

  Future<void> playCountdown({bool vibrate = true}) async {
    try {
      await _countdownPlayer.stop();
      await _countdownPlayer.play(AssetSource(SoundCatalog.countdownSound.asset));
    } catch (_) {}
    if (vibrate) await _vibrate(pattern: const [0, 100, 100, 100, 100, 100]);
  }

  /// Lets Settings play a short preview of a chosen sound.
  Future<void> preview(String asset) async {
    try {
      final player = AudioPlayer();
      await player.play(AssetSource(asset));
      player.onPlayerComplete.listen((_) => player.dispose());
    } catch (_) {}
  }

  /// Public so callers can vibrate on its own when sound is disabled but
  /// vibration is still wanted.
  Future<void> vibrateOnly({List<int> pattern = const [0, 150]}) => _vibrate(pattern: pattern);

  Future<void> _vibrate({required List<int> pattern}) async {
    final hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator) {
      Vibration.vibrate(pattern: pattern);
    }
  }

  void dispose() {
    _intervalPlayer.dispose();
    _endPlayer.dispose();
    _countdownPlayer.dispose();
  }
}
