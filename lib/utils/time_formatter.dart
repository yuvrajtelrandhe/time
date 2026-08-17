class TimeFormatter {
  TimeFormatter._();

  /// HH:MM:SS
  static String hhmmss(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  /// HH:MM:SS with a smaller centisecond tail, split into two parts so
  /// callers can style them differently (main clock digits).
  static (String main, String centis) hhmmssWithCentis(Duration d) {
    final main = hhmmss(d);
    final centis = ((d.inMilliseconds % 1000) ~/ 10).toString().padLeft(2, '0');
    return (main, centis);
  }

  /// Compact label like "10 min" or "1h 30m" for presets/recents.
  static String compact(Duration d) {
    if (d.inHours > 0) {
      final m = d.inMinutes % 60;
      return m == 0 ? '${d.inHours}h' : '${d.inHours}h ${m}m';
    }
    if (d.inMinutes > 0) return '${d.inMinutes} min';
    return '${d.inSeconds} sec';
  }

  static String signedDiff(Duration d) {
    final sign = d.isNegative ? '-' : '+';
    return '$sign${hhmmss(d.abs())}';
  }
}
