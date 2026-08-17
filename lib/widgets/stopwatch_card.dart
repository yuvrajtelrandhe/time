import 'package:flutter/material.dart';
import '../models/stopwatch_model.dart';
import '../theme/app_colors.dart';
import '../utils/time_formatter.dart';
import 'glass_card.dart';

/// A single stopwatch "slot" — editable name, a compact circular dial,
/// start/pause/lap/reset controls and a scrollable lap list. Several of
/// these stack in a column on the Stopwatch screen (up to 5).
class StopwatchCard extends StatefulWidget {
  final StopwatchModel model;
  final VoidCallback onToggle;
  final VoidCallback onLap;
  final VoidCallback onReset;
  final VoidCallback onRemove;
  final ValueChanged<String> onRename;
  final VoidCallback onExportCsv;

  const StopwatchCard({
    super.key,
    required this.model,
    required this.onToggle,
    required this.onLap,
    required this.onReset,
    required this.onRemove,
    required this.onRename,
    required this.onExportCsv,
  });

  @override
  State<StopwatchCard> createState() => _StopwatchCardState();
}

class _StopwatchCardState extends State<StopwatchCard> {
  late final TextEditingController _nameController =
      TextEditingController(text: widget.model.name);

  @override
  Widget build(BuildContext context) {
    final sw = widget.model;
    final (main, centis) = TimeFormatter.hhmmssWithCentis(sw.elapsed);

    return GlassCard(
      color: AppColors.surfaceElevated,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameController,
                  onChanged: widget.onRename,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                  decoration: const InputDecoration(
                    isDense: true,
                    filled: false,
                    hintText: 'Name this stopwatch (optional)',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              if (sw.isRunning)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.neonGreen.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.circle, color: AppColors.neonGreen, size: 8),
                      SizedBox(width: 5),
                      Text('RUNNING',
                          style: TextStyle(
                              color: AppColors.neonGreen,
                              fontSize: 10,
                              fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              IconButton(
                onPressed: widget.onRemove,
                icon: const Icon(Icons.close_rounded, color: AppColors.textMuted, size: 20),
                splashRadius: 20,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Center(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: main,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 40,
                      fontWeight: FontWeight.w800,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  TextSpan(
                    text: '.$centis',
                    style: const TextStyle(
                      color: AppColors.neonPink,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: sw.elapsed == Duration.zero ? null : widget.onLap,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.neonPurple.withValues(alpha: 0.4)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('LAP',
                      style: TextStyle(color: AppColors.neonPurple, fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: widget.onToggle,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        sw.isRunning ? AppColors.neonRed : AppColors.neonGreen,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                  ),
                  child: Text(
                    sw.isRunning ? 'PAUSE' : (sw.elapsed == Duration.zero ? 'START' : 'RESUME'),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: sw.elapsed == Duration.zero ? null : widget.onReset,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('RESET',
                      style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
          if (sw.laps.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 160),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: sw.laps.length,
                reverse: true,
                itemBuilder: (context, index) {
                  final lap = sw.laps[sw.laps.length - 1 - index];
                  final isFastest = sw.laps.length > 1 &&
                      lap.lapTime ==
                          sw.laps.map((l) => l.lapTime).reduce((a, b) => a < b ? a : b);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Text('#${lap.lapNumber.toString().padLeft(2, '0')}',
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            TimeFormatter.hhmmss(lap.totalTime),
                            style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13,
                                fontFeatures: [FontFeature.tabularFigures()]),
                          ),
                        ),
                        Text(
                          lap.lapNumber == 1 ? '—' : TimeFormatter.signedDiff(lap.diff),
                          style: TextStyle(
                            color: lap.diff.isNegative ? AppColors.neonGreen : AppColors.neonPink,
                            fontSize: 12,
                            fontWeight: isFastest ? FontWeight.w800 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: widget.onExportCsv,
                icon: const Icon(Icons.ios_share_rounded, size: 18, color: AppColors.neonGreen),
                label: const Text('Export this stopwatch as CSV',
                    style: TextStyle(color: AppColors.neonGreen, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}
