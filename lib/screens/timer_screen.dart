import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/timer_provider.dart';
import '../theme/app_colors.dart';
import '../utils/time_formatter.dart';
import '../widgets/glass_card.dart';
import '../widgets/primary_button.dart';

class TimerScreen extends StatelessWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<TimerProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(color: AppColors.textPrimary),
        title: const Text('Timer', style: TextStyle(color: AppColors.textPrimary)),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded, color: AppColors.textPrimary),
            onPressed: () => _openConfigureSheet(context, timer),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(timer.label,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 15, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              _StatusPill(status: timer.status),
              const SizedBox(height: 30),
              Expanded(child: Center(child: _TimerDial(timer: timer))),
              const SizedBox(height: 20),
              if (timer.intervalDuration != null)
                Text(
                  'Beeps every ${TimeFormatter.compact(timer.intervalDuration!)}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                ),
              const SizedBox(height: 24),
              _Controls(timer: timer),
            ],
          ),
        ),
      ),
    );
  }

  void _openConfigureSheet(BuildContext context, TimerProvider timer) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _ConfigureTimerSheet(timer: timer),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final TimerStatus status;
  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    late Color color;
    late String label;
    switch (status) {
      case TimerStatus.running:
        color = AppColors.neonGreen;
        label = 'RUNNING';
        break;
      case TimerStatus.paused:
        color = AppColors.neonOrange;
        label = 'PAUSED';
        break;
      case TimerStatus.finished:
        color = AppColors.neonPink;
        label = 'DONE';
        break;
      case TimerStatus.idle:
        color = AppColors.textMuted;
        label = 'READY';
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.circle, color: color, size: 8),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w800)),
      ]),
    );
  }
}

class _TimerDial extends StatelessWidget {
  final TimerProvider timer;
  const _TimerDial({required this.timer});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 280,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(280, 280),
            painter: _DialPainter(progress: timer.progress),
          ),
          Text(
            TimeFormatter.hhmmss(timer.remaining),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 48,
              fontWeight: FontWeight.w800,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  final double progress;
  _DialPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    final track = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, track);

    final sweep = Paint()
      ..shader = const SweepGradient(
        colors: [AppColors.neonPurple, AppColors.neonBlue, AppColors.neonPink],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * pi * progress.clamp(0, 1).toDouble();
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      sweepAngle,
      false,
      sweep,
    );
  }

  @override
  bool shouldRepaint(covariant _DialPainter oldDelegate) => oldDelegate.progress != progress;
}

class _Controls extends StatelessWidget {
  final TimerProvider timer;
  const _Controls({required this.timer});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SecondaryButton(
            label: 'Reset',
            icon: Icons.replay_rounded,
            onPressed: timer.status == TimerStatus.idle ? null : timer.reset,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          flex: 2,
          child: PrimaryButton(
            label: timer.status == TimerStatus.running ? 'Pause' : 'Start',
            icon: timer.status == TimerStatus.running ? Icons.pause_rounded : Icons.play_arrow_rounded,
            gradient: AppColors.timerGradient,
            onPressed: timer.status == TimerStatus.finished
                ? timer.reset
                : (timer.status == TimerStatus.running ? timer.pause : timer.start),
          ),
        ),
      ],
    );
  }
}

class _ConfigureTimerSheet extends StatefulWidget {
  final TimerProvider timer;
  const _ConfigureTimerSheet({required this.timer});

  @override
  State<_ConfigureTimerSheet> createState() => _ConfigureTimerSheetState();
}

class _ConfigureTimerSheetState extends State<_ConfigureTimerSheet> {
  late int _minutes = widget.timer.totalDuration.inMinutes.clamp(1, 180).toInt();
  late int _intervalMinutes = widget.timer.intervalDuration?.inMinutes ?? 0;
  late final TextEditingController _labelController =
      TextEditingController(text: widget.timer.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: const BoxDecoration(
          color: AppColors.bgSecondary,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4)),
              ),
            ),
            const SizedBox(height: 18),
            const Text('Configure timer',
                style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            TextField(
              controller: _labelController,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(labelText: 'Label'),
            ),
            const SizedBox(height: 20),
            _StepperRow(
              label: 'Total duration',
              value: '$_minutes min',
              onDecrement: () => setState(() => _minutes = max(1, _minutes - 1)),
              onIncrement: () => setState(() => _minutes = min(180, _minutes + 1)),
            ),
            const SizedBox(height: 12),
            _StepperRow(
              label: 'Beep interval',
              value: _intervalMinutes == 0 ? 'Off' : '$_intervalMinutes min',
              onDecrement: () => setState(() => _intervalMinutes = max(0, _intervalMinutes - 1)),
              onIncrement: () => setState(() => _intervalMinutes = min(_minutes, _intervalMinutes + 1)),
            ),
            const SizedBox(height: 8),
            const Text(
              'Example: a 10 min timer with a 2 min interval beeps at 2, 4, 6 and 8 min, then plays a louder alarm at the end.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 22),
            PrimaryButton(
              label: 'Apply',
              gradient: AppColors.timerGradient,
              onPressed: () {
                widget.timer.configure(
                  duration: Duration(minutes: _minutes),
                  interval: _intervalMinutes == 0 ? null : Duration(minutes: _intervalMinutes),
                  label: _labelController.text.trim().isEmpty ? 'Focus Timer' : _labelController.text.trim(),
                );
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StepperRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _StepperRow({
    required this.label,
    required this.value,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      color: AppColors.surfaceElevated,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
          ),
          IconButton(onPressed: onDecrement, icon: const Icon(Icons.remove_circle_outline, color: AppColors.textSecondary)),
          SizedBox(
            width: 56,
            child: Text(value, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
          ),
          IconButton(onPressed: onIncrement, icon: const Icon(Icons.add_circle_outline, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
