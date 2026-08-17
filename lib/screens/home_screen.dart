import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/timer_preset_model.dart';
import '../providers/auth_provider.dart';
import '../providers/timer_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/gradient_action_card.dart';
import '../widgets/quick_preset_tile.dart';
import '../widgets/recent_timer_tile.dart';
import 'account_screen.dart';
import 'presets_screen.dart';
import 'stopwatch_screen.dart';
import 'timer_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final timerProvider = context.watch<TimerProvider>();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.auto_awesome_rounded, color: AppColors.neonPurple, size: 26),
                    SizedBox(width: 8),
                    Text('TimeFlow',
                        style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w800)),
                  ],
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AccountScreen()),
                  ),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.surfaceElevated,
                    child: Text(
                      (auth.currentUser?.name.isNotEmpty ?? false)
                          ? auth.currentUser!.name[0].toUpperCase()
                          : 'G',
                      style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Your time.',
                style: TextStyle(color: AppColors.textPrimary, fontSize: 30, fontWeight: FontWeight.w800)),
            ShaderMask(
              shaderCallback: (bounds) => AppColors.brandGradient.createShader(bounds),
              child: const Text('Your flow.',
                  style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: GradientActionCard(
                    title: 'Timer',
                    subtitle: 'Set your time,\nstay focused.',
                    icon: Icons.hourglass_bottom_rounded,
                    gradient: AppColors.timerGradient,
                    onTap: () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => const TimerScreen())),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: GradientActionCard(
                    title: 'Stopwatch',
                    subtitle: 'Measure every\nmoment.',
                    icon: Icons.timer_outlined,
                    gradient: AppColors.stopwatchGradient,
                    onTap: () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => const StopwatchScreen())),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Quick Timer Presets',
                    style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
                TextButton(
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const PresetsScreen())),
                  child: const Text('See all', style: TextStyle(color: AppColors.neonPurple)),
                ),
              ],
            ),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: TimerPreset.defaults.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final preset = TimerPreset.defaults[i];
                  return QuickPresetTile(
                    preset: preset,
                    onTap: () {
                      timerProvider.configure(
                        duration: preset.duration,
                        label: preset.label.replaceAll('\n', ' '),
                      );
                      Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => const TimerScreen()));
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            const Text('Recent Timers',
                style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            if (timerProvider.recentTimers.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('No timers yet — start one above.',
                    style: TextStyle(color: AppColors.textMuted)),
              )
            else
              ...timerProvider.recentTimers.take(4).map(
                    (session) => RecentTimerTile(
                      session: session,
                      onReplay: () {
                        timerProvider.configure(
                          duration: session.totalDuration,
                          interval: session.intervalDuration,
                          label: session.label,
                        );
                        Navigator.of(context)
                            .push(MaterialPageRoute(builder: (_) => const TimerScreen()));
                      },
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
