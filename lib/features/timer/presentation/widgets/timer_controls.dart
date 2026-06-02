import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class TimerControls extends StatelessWidget {
  final bool isRunning;
  final bool isPaused;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onStop;

  const TimerControls({
    super.key,
    required this.isRunning,
    required this.isPaused,
    required this.onStart,
    required this.onPause,
    required this.onResume,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Main action button (Start/Pause/Resume)
        _buildMainButton(context),

        // Stop button (only when running or paused)
        if (isRunning || isPaused) ...[
          const SizedBox(width: 16),
          _buildStopButton(context),
        ],
      ],
    );
  }

  Widget _buildMainButton(BuildContext context) {
    IconData icon;
    String label;
    VoidCallback callback;
    Color color;

    if (!isRunning && !isPaused) {
      // Start state
      icon = Icons.play_arrow_rounded;
      label = 'Start';
      callback = onStart;
      color = AppColors.primary;
    } else if (isRunning && !isPaused) {
      // Running state
      icon = Icons.pause_rounded;
      label = 'Pause';
      callback = onPause;
      color = AppColors.warning;
    } else {
      // Paused state
      icon = Icons.play_arrow_rounded;
      label = 'Resume';
      callback = onResume;
      color = AppColors.success;
    }

    return ElevatedButton(
      onPressed: callback,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        elevation: 4,
        shadowColor: color.withValues(alpha: 0.4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 28),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStopButton(BuildContext context) {
    return OutlinedButton(
      onPressed: onStop,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.error,
        side: const BorderSide(color: AppColors.error, width: 2),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.stop_rounded, size: 24),
          const SizedBox(width: 8),
          const Text(
            'Stop',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
