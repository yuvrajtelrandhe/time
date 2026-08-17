import '../models/stopwatch_model.dart';

/// Owns the collection of active stopwatches. TimeFlow allows up to 5
/// stopwatches side by side, each independently named, started, stopped
/// and lapped. This repository is the single source of truth the
/// StopwatchProvider talks to.
class StopwatchRepository {
  static const int maxStopwatches = 5;

  final List<StopwatchModel> _stopwatches = [];

  List<StopwatchModel> get all => List.unmodifiable(_stopwatches);

  bool get canAddMore => _stopwatches.length < maxStopwatches;

  StopwatchModel addStopwatch({String name = ''}) {
    if (!canAddMore) {
      throw StateError('Maximum of $maxStopwatches stopwatches reached.');
    }
    final sw = StopwatchModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
    );
    _stopwatches.add(sw);
    return sw;
  }

  void removeStopwatch(String id) {
    _stopwatches.removeWhere((s) => s.id == id);
  }

  void renameStopwatch(String id, String newName) {
    final sw = _findOrNull(id);
    sw?.name = newName;
  }

  void start(String id) {
    final sw = _findOrNull(id);
    if (sw == null || sw.isRunning) return;
    sw.isRunning = true;
    sw.markResumed();
  }

  void pause(String id) {
    final sw = _findOrNull(id);
    if (sw == null || !sw.isRunning) return;
    sw.tick();
    sw.isRunning = false;
  }

  void reset(String id) {
    _findOrNull(id)?.reset();
  }

  void lap(String id) {
    final sw = _findOrNull(id);
    if (sw == null || !sw.isRunning) return;
    sw.tick();
    sw.recordLap();
  }

  void tickAll() {
    for (final sw in _stopwatches) {
      if (sw.isRunning) sw.tick();
    }
  }

  void clearAll() => _stopwatches.clear();

  StopwatchModel? _findOrNull(String id) {
    for (final s in _stopwatches) {
      if (s.id == id) return s;
    }
    return null;
  }
}
