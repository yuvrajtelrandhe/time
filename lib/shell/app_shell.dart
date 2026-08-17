import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/stopwatch_provider.dart';
import '../providers/timer_provider.dart';
import '../screens/home_screen.dart';
import '../screens/presets_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/stopwatch_screen.dart';
import '../theme/app_colors.dart';
import '../widgets/app_bottom_nav.dart';

/// Root scaffold shown once the user is signed in. Owns the bottom nav
/// and lazily builds each tab.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomeScreen(),
      const PresetsScreen(),
      const _StatsTab(),
      const SettingsScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        onAddTap: () {
          // Quick-add jumps straight into the Stopwatch flow, matching
          // the "+" affordance in the reference design.
          context.read<TimerProvider>();
          context.read<StopwatchProvider>();
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => const StopwatchScreen()));
        },
      ),
    );
  }
}

class _StatsTab extends StatelessWidget {
  const _StatsTab();

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<TimerProvider>();
    final stopwatch = context.watch<StopwatchProvider>();
    final totalLaps = stopwatch.stopwatches.fold<int>(0, (sum, s) => sum + s.laps.length);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Stats',
                style: TextStyle(color: AppColors.textPrimary, fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Timers completed',
                    value: '${timer.recentTimers.length}',
                    color: AppColors.neonPurple,
                    icon: Icons.hourglass_bottom_rounded,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _StatCard(
                    label: 'Total laps recorded',
                    value: '$totalLaps',
                    color: AppColors.neonPink,
                    icon: Icons.flag_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _StatCard(
              label: 'Active stopwatches',
              value: '${stopwatch.stopwatches.length} / ${stopwatch.maxStopwatches}',
              color: AppColors.neonBlue,
              icon: Icons.timer_outlined,
              wide: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  final bool wide;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    this.wide = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: wide ? double.infinity : null,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(22)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }
}
