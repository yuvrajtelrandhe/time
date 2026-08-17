import 'package:flutter/material.dart';
import '../models/timer_session_model.dart';
import '../theme/app_colors.dart';
import '../utils/time_formatter.dart';

class RecentTimerTile extends StatelessWidget {
  final TimerSessionModel session;
  final VoidCallback onReplay;

  const RecentTimerTile({super.key, required this.session, required this.onReplay});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Color(0x2200E5A0),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.timer_rounded, color: AppColors.neonGreen, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  TimeFormatter.compact(session.totalDuration),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                Text(
                  session.label,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: onReplay,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: AppColors.neonPurple,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}
