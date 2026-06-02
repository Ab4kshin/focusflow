import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/stats.dart';

class StreakCounter extends StatelessWidget {
  final Streak streak;

  const StreakCounter({super.key, required this.streak});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.warning,
              AppColors.warning.withValues(alpha: 0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Fire icon with animation
            if (streak.currentStreak > 0)
              Icon(
                Icons.local_fire_department,
                size: 60,
                color: Colors.white,
              )
                  .animate(
                    onPlay: (controller) => controller.repeat(reverse: true),
                  )
                  .scale(
                    begin: const Offset(1.0, 1.0),
                    end: const Offset(1.1, 1.1),
                    duration: 1000.ms,
                  )
                  .then()
                  .shimmer(
                    duration: 1500.ms,
                    color: Colors.orange.withValues(alpha: 0.5),
                  )
            else
              const Icon(
                Icons.local_fire_department_outlined,
                size: 60,
                color: Colors.white70,
              ),

            const SizedBox(height: 16),

            // Current streak
            Text(
              '${streak.currentStreak}',
              style: AppTextStyles.streakCounter(context).copyWith(
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              streak.currentStreak == 1 ? 'Day Streak' : 'Days Streak',
              style: AppTextStyles.titleMedium(context).copyWith(
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 16),

            // Longest streak
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.emoji_events,
                    size: 20,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Best: ${streak.longestStreak} ${streak.longestStreak == 1 ? 'day' : 'days'}',
                    style: AppTextStyles.bodyMedium(context).copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            if (streak.currentStreak == 0) ...[
              const SizedBox(height: 12),
              Text(
                'Complete a focus session to start your streak!',
                style: AppTextStyles.bodySmall(context).copyWith(
                  color: Colors.white70,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
