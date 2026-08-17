import 'package:flutter/material.dart';
import '../models/timer_preset_model.dart';
import '../theme/app_colors.dart';

class QuickPresetTile extends StatelessWidget {
  final TimerPreset preset;
  final VoidCallback onTap;

  const QuickPresetTile({super.key, required this.preset, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 84,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: preset.color.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
              child: Icon(preset.icon, color: preset.color, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              preset.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
