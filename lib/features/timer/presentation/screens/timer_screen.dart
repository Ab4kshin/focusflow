import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/time_formatter.dart';
import '../../domain/entities/session.dart';
import '../providers/timer_provider.dart';
import '../widgets/animated_timer_ring.dart';
import '../widgets/timer_controls.dart';
import '../widgets/session_type_selector.dart';

class TimerScreen extends ConsumerWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(timerProvider);

    final isIdle = !timerState.isRunning && !timerState.isPaused;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Focus Timer'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const SizedBox(height: 12),

              // Session type selector sits right under the title. While the
              // timer is running it's disabled (kept in place via maintainSize)
              // so the ring below never shifts position.
              Visibility(
                visible: isIdle,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: SessionTypeSelector(
                  currentType: timerState.currentType,
                  onTypeChanged: (type) {
                    ref.read(timerProvider.notifier).changeSessionType(type);
                  },
                ),
              ),

              const SizedBox(height: 24),

              // Animated timer ring - centered and fixed in place.
              Expanded(
                child: Center(
                  child: AnimatedTimerRing(
                    remainingSeconds: timerState.remainingSeconds,
                    totalSeconds: _getTotalSeconds(timerState),
                    isRunning: timerState.isRunning,
                    sessionType: timerState.currentType,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Timer display
              Text(
                TimeFormatter.formatTimer(timerState.remainingSeconds),
                style: AppTextStyles.timerDisplay(context),
              ),

              const SizedBox(height: 8),

              // Session type label
              Text(
                _getSessionTypeLabel(timerState.currentType),
                style: AppTextStyles.titleMedium(context).copyWith(
                  color: _getSessionTypeColor(timerState.currentType),
                ),
              ),

              const SizedBox(height: 32),

              // Timer controls
              TimerControls(
                isRunning: timerState.isRunning,
                isPaused: timerState.isPaused,
                onStart: () => ref.read(timerProvider.notifier).start(),
                onPause: () => ref.read(timerProvider.notifier).pause(),
                onResume: () => ref.read(timerProvider.notifier).start(),
                onStop: () => _showStopDialog(context, ref),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  int _getTotalSeconds(TimerState state) {
    if (state.currentSession != null) {
      return state.currentSession!.durationMinutes * 60;
    }
    return state.remainingSeconds;
  }

  String _getSessionTypeLabel(SessionType type) {
    switch (type) {
      case SessionType.focus:
        return 'Focus Session';
      case SessionType.shortBreak:
        return 'Short Break';
      case SessionType.longBreak:
        return 'Long Break';
    }
  }

  Color _getSessionTypeColor(SessionType type) {
    switch (type) {
      case SessionType.focus:
        return AppColors.focusColor;
      case SessionType.shortBreak:
        return AppColors.shortBreakColor;
      case SessionType.longBreak:
        return AppColors.longBreakColor;
    }
  }

  void _showStopDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Stop Session?'),
        content: const Text(
          'Are you sure you want to stop this session? Your progress will not be saved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(timerProvider.notifier).stop();
              Navigator.pop(context);
            },
            child: const Text(
              'Stop',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
