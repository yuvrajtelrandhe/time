/// A single recorded lap within a stopwatch session.
class LapModel {
  final int lapNumber;
  final Duration totalTime; // time on the clock when lap was recorded
  final Duration lapTime; // duration of just this lap
  final Duration diff; // difference vs previous lap (+/-)

  const LapModel({
    required this.lapNumber,
    required this.totalTime,
    required this.lapTime,
    required this.diff,
  });

  Map<String, dynamic> toJson() => {
        'lapNumber': lapNumber,
        'totalTimeMs': totalTime.inMilliseconds,
        'lapTimeMs': lapTime.inMilliseconds,
        'diffMs': diff.inMilliseconds,
      };

  factory LapModel.fromJson(Map<String, dynamic> json) => LapModel(
        lapNumber: json['lapNumber'] as int,
        totalTime: Duration(milliseconds: json['totalTimeMs'] as int),
        lapTime: Duration(milliseconds: json['lapTimeMs'] as int),
        diff: Duration(milliseconds: json['diffMs'] as int),
      );
}
