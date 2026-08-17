/// A configured countdown timer session: a total duration plus an optional
/// interval at which a beep alert fires (e.g. every 2 min within a 10 min
/// timer), and a final alarm when the whole duration elapses.
class TimerSessionModel {
  final String id;
  final String label;
  final Duration totalDuration;
  final Duration? intervalDuration; // null = no interval beeps
  final DateTime createdAt;

  const TimerSessionModel({
    required this.id,
    required this.label,
    required this.totalDuration,
    this.intervalDuration,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'totalMs': totalDuration.inMilliseconds,
        'intervalMs': intervalDuration?.inMilliseconds,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TimerSessionModel.fromJson(Map<String, dynamic> json) =>
      TimerSessionModel(
        id: json['id'] as String,
        label: json['label'] as String,
        totalDuration: Duration(milliseconds: json['totalMs'] as int),
        intervalDuration: json['intervalMs'] == null
            ? null
            : Duration(milliseconds: json['intervalMs'] as int),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
