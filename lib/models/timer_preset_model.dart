import 'package:flutter/material.dart';

/// A quick-start timer preset shown on the Home screen.
class TimerPreset {
  final String id;
  final String label;
  final Duration duration;
  final IconData icon;
  final Color color;

  const TimerPreset({
    required this.id,
    required this.label,
    required this.duration,
    required this.icon,
    required this.color,
  });

  static List<TimerPreset> defaults = const [
    TimerPreset(
      id: 'focus_1',
      label: '1 min\nFocus',
      duration: Duration(minutes: 1),
      icon: Icons.eco_rounded,
      color: Color(0xFF00E5A0),
    ),
    TimerPreset(
      id: 'break_5',
      label: '5 min\nBreak',
      duration: Duration(minutes: 5),
      icon: Icons.local_cafe_rounded,
      color: Color(0xFFFFC24B),
    ),
    TimerPreset(
      id: 'study_10',
      label: '10 min\nStudy',
      duration: Duration(minutes: 10),
      icon: Icons.menu_book_rounded,
      color: Color(0xFF448AFF),
    ),
    TimerPreset(
      id: 'pomodoro_25',
      label: '25 min\nPomodoro',
      duration: Duration(minutes: 25),
      icon: Icons.local_fire_department_rounded,
      color: Color(0xFFFF5C6C),
    ),
  ];
}
