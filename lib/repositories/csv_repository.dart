import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/stopwatch_model.dart';

/// Handles turning stopwatch data into CSV files, saving them to disk,
/// and (optionally) opening the native share sheet.
class CsvRepository {
  /// Builds CSV rows for a single stopwatch: Lap, Lap Name, Total Time,
  /// Lap Time, Diff.
  List<List<dynamic>> _rowsForStopwatch(StopwatchModel sw,
      {bool useMilliseconds = false}) {
    String fmt(Duration d) => _formatDuration(d, useMilliseconds);

    final rows = <List<dynamic>>[
      ['Lap', 'Lap Name', 'Total Time', 'Lap Time', 'Diff'],
    ];
    for (final lap in sw.laps) {
      final diffStr = lap.lapNumber == 1
          ? '—'
          : '${lap.diff.isNegative ? '-' : '+'}${fmt(lap.diff.abs())}';
      rows.add([
        lap.lapNumber,
        '${sw.displayName} - Lap ${lap.lapNumber}',
        fmt(lap.totalTime),
        fmt(lap.lapTime),
        diffStr,
      ]);
    }
    return rows;
  }

  String _formatDuration(Duration d, bool ms) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    if (!ms) return '$h:$m:$s';
    final milli = (d.inMilliseconds % 1000).toString().padLeft(3, '0');
    return '$h:$m:$s.$milli';
  }

  /// Exports one stopwatch to its own CSV file. Returns the saved [File].
  Future<File> exportSingle(
    StopwatchModel sw, {
    bool useMilliseconds = false,
    bool includeSummary = false,
  }) async {
    final rows = _rowsForStopwatch(sw, useMilliseconds: useMilliseconds);
    if (includeSummary) {
      rows.add([]);
      rows.add(['Summary']);
      rows.add(['Total laps', sw.laps.length]);
      rows.add(['Total time', _formatDuration(sw.elapsed, useMilliseconds)]);
    }
    final csvData = Csv().encode(rows);
    return _saveToFile(csvData, _fileNameFor(sw.displayName));
  }

  /// Exports up to 5 stopwatches into one combined CSV, each section
  /// separated by a blank row and a header naming the stopwatch.
  Future<File> exportCombined(
    List<StopwatchModel> stopwatches, {
    bool useMilliseconds = false,
    bool includeSummary = false,
  }) async {
    final rows = <List<dynamic>>[];
    for (final sw in stopwatches) {
      if (sw.laps.isEmpty) continue;
      rows.add(['# ${sw.displayName}']);
      rows.addAll(_rowsForStopwatch(sw, useMilliseconds: useMilliseconds));
      if (includeSummary) {
        rows.add(['Total laps', sw.laps.length]);
        rows.add(['Total time', _formatDuration(sw.elapsed, useMilliseconds)]);
      }
      rows.add([]);
    }
    final csvData = Csv().encode(rows);
    return _saveToFile(csvData, _fileNameFor('timeflow_laps'));
  }

  Future<File> _saveToFile(String csvData, String fileName) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');
    return file.writeAsString(csvData);
  }

  String _fileNameFor(String base) {
    final safe = base.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
    final date = DateTime.now();
    final stamp =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}_'
        '${date.hour.toString().padLeft(2, '0')}${date.minute.toString().padLeft(2, '0')}${date.second.toString().padLeft(2, '0')}';
    return '${safe}_$stamp.csv';
  }

  Future<void> shareFile(File file) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'TimeFlow lap export',
      ),
    );
  }
}
