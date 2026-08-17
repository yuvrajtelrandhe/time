import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/stopwatch_model.dart';
import '../repositories/stopwatch_repository.dart';
import '../repositories/csv_repository.dart';
import '../repositories/settings_repository.dart';

class StopwatchProvider extends ChangeNotifier {
  final StopwatchRepository _repo;
  final CsvRepository _csvRepo;
  final SettingsRepository _settingsRepo;
  Timer? _ticker;

  StopwatchProvider({
    StopwatchRepository? repository,
    CsvRepository? csvRepository,
    SettingsRepository? settingsRepository,
  })  : _repo = repository ?? StopwatchRepository(),
        _csvRepo = csvRepository ?? CsvRepository(),
        _settingsRepo = settingsRepository ?? SettingsRepository() {
    // Start with one stopwatch on screen by default.
    _repo.addStopwatch();
    _startTicker();
  }

  List<StopwatchModel> get stopwatches => _repo.all;
  bool get canAddMore => _repo.canAddMore;
  int get maxStopwatches => StopwatchRepository.maxStopwatches;

  void _startTicker() {
    _ticker = Timer.periodic(const Duration(milliseconds: 33), (_) {
      if (_repo.all.any((s) => s.isRunning)) {
        _repo.tickAll();
        notifyListeners();
      }
    });
  }

  void addStopwatch() {
    if (!canAddMore) return;
    _repo.addStopwatch();
    notifyListeners();
  }

  void removeStopwatch(String id) {
    _repo.removeStopwatch(id);
    notifyListeners();
  }

  void rename(String id, String name) {
    _repo.renameStopwatch(id, name);
    notifyListeners();
  }

  void toggle(String id) {
    final sw = stopwatches.firstWhere((s) => s.id == id);
    sw.isRunning ? _repo.pause(id) : _repo.start(id);
    notifyListeners();
  }

  void lap(String id) {
    _repo.lap(id);
    notifyListeners();
  }

  void reset(String id) {
    _repo.reset(id);
    notifyListeners();
  }

  Future<File> exportSingleCsv(String id) async {
    final sw = stopwatches.firstWhere((s) => s.id == id);
    final precision = await _settingsRepo.loadPrecision();
    final mode = await _settingsRepo.loadCsvMode();
    return _csvRepo.exportSingle(
      sw,
      useMilliseconds: precision == StopwatchPrecision.milliseconds,
      includeSummary: mode == CsvExportMode.csvWithSummary,
    );
  }

  Future<File> exportAllCsv() async {
    final precision = await _settingsRepo.loadPrecision();
    final mode = await _settingsRepo.loadCsvMode();
    return _csvRepo.exportCombined(
      stopwatches,
      useMilliseconds: precision == StopwatchPrecision.milliseconds,
      includeSummary: mode == CsvExportMode.csvWithSummary,
    );
  }

  Future<void> shareFile(File file) => _csvRepo.shareFile(file);

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
