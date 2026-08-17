import 'lap_model.dart';

/// Represents a single stopwatch "slot". Up to 5 of these can live on
/// screen at once, each with its own name, elapsed time and lap history.
class StopwatchModel {
  final String id;
  String name;
  Duration elapsed;
  bool isRunning;
  final List<LapModel> laps;
  DateTime? _lastResumedAt;

  StopwatchModel({
    required this.id,
    this.name = '',
    this.elapsed = Duration.zero,
    this.isRunning = false,
    List<LapModel>? laps,
  }) : laps = laps ?? [];

  String get displayName => name.trim().isEmpty ? 'Stopwatch' : name.trim();

  void markResumed() => _lastResumedAt = DateTime.now();

  /// Applies the elapsed real time since the last resume, used by the
  /// ticking timer in the provider.
  Duration tick() {
    if (!isRunning) return elapsed;
    final now = DateTime.now();
    final delta = now.difference(_lastResumedAt ?? now);
    _lastResumedAt = now;
    elapsed += delta;
    return elapsed;
  }

  LapModel recordLap() {
    final previousTotal =
        laps.isEmpty ? Duration.zero : laps.last.totalTime;
    final lapTime = elapsed - previousTotal;
    final diff = laps.isEmpty ? Duration.zero : lapTime - laps.last.lapTime;
    final lap = LapModel(
      lapNumber: laps.length + 1,
      totalTime: elapsed,
      lapTime: lapTime,
      diff: diff,
    );
    laps.add(lap);
    return lap;
  }

  void reset() {
    elapsed = Duration.zero;
    isRunning = false;
    laps.clear();
    _lastResumedAt = null;
  }

  StopwatchModel copyWith({String? name}) => StopwatchModel(
        id: id,
        name: name ?? this.name,
        elapsed: elapsed,
        isRunning: isRunning,
        laps: List.of(laps),
      );
}
