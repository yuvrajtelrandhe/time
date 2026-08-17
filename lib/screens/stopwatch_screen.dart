import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/stopwatch_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/stopwatch_card.dart';

class StopwatchScreen extends StatelessWidget {
  const StopwatchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StopwatchProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(color: AppColors.textPrimary),
        title: const Text('Stopwatch', style: TextStyle(color: AppColors.textPrimary)),
        actions: [
          IconButton(
            tooltip: 'Export all as CSV',
            icon: const Icon(Icons.ios_share_rounded, color: AppColors.textPrimary),
            onPressed: provider.stopwatches.any((s) => s.laps.isNotEmpty)
                ? () => _exportAll(context, provider)
                : null,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              Expanded(
                child: ListView.separated(
                  itemCount: provider.stopwatches.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final sw = provider.stopwatches[index];
                    return StopwatchCard(
                      model: sw,
                      onToggle: () => provider.toggle(sw.id),
                      onLap: () => provider.lap(sw.id),
                      onReset: () => provider.reset(sw.id),
                      onRemove: provider.stopwatches.length > 1
                          ? () => provider.removeStopwatch(sw.id)
                          : () => _showSnack(context, 'Keep at least one stopwatch.'),
                      onRename: (value) => provider.rename(sw.id, value),
                      onExportCsv: () => _exportSingle(context, provider, sw.id),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: provider.canAddMore
                      ? provider.addStopwatch
                      : () => _showSnack(context, 'Maximum of ${provider.maxStopwatches} stopwatches.'),
                  icon: Icon(Icons.add_rounded,
                      color: provider.canAddMore ? AppColors.neonPink : AppColors.textMuted),
                  label: Text(
                    provider.canAddMore
                        ? 'Add Stopwatch (${provider.stopwatches.length}/${provider.maxStopwatches})'
                        : 'Maximum reached (${provider.maxStopwatches}/${provider.maxStopwatches})',
                    style: TextStyle(
                      color: provider.canAddMore ? AppColors.neonPink : AppColors.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(
                        color: (provider.canAddMore ? AppColors.neonPink : AppColors.textMuted)
                            .withValues(alpha: 0.4)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _exportSingle(BuildContext context, StopwatchProvider provider, String id) async {
    final file = await provider.exportSingleCsv(id);
    if (!context.mounted) return;
    _showSnack(context, 'Saved ${file.path.split('/').last}');
    await provider.shareFile(file);
  }

  Future<void> _exportAll(BuildContext context, StopwatchProvider provider) async {
    final file = await provider.exportAllCsv();
    if (!context.mounted) return;
    _showSnack(context, 'Saved ${file.path.split('/').last}');
    await provider.shareFile(file);
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}
