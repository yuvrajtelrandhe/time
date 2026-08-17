import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/timer_preset_model.dart';
import '../providers/timer_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import 'timer_screen.dart';

class PresetsScreen extends StatelessWidget {
  const PresetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final timer = context.read<TimerProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(color: AppColors.textPrimary),
        title: const Text('Quick Timer Presets', style: TextStyle(color: AppColors.textPrimary)),
      ),
      body: SafeArea(
        child: GridView.builder(
          padding: const EdgeInsets.all(20),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 1.4,
          ),
          itemCount: TimerPreset.defaults.length,
          itemBuilder: (context, index) {
            final preset = TimerPreset.defaults[index];
            return InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () {
                timer.configure(duration: preset.duration, label: preset.label.replaceAll('\n', ' '));
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TimerScreen()));
              },
              child: GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: preset.color.withValues(alpha: 0.18), shape: BoxShape.circle),
                      child: Icon(preset.icon, color: preset.color, size: 22),
                    ),
                    const Spacer(),
                    Text(preset.label.replaceAll('\n', ' '),
                        style: const TextStyle(
                            color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
