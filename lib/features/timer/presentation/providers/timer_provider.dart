import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../main.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../../domain/entities/session.dart';
import '../../domain/repositories/session_repository.dart';
import '../../data/repositories/session_repository_impl.dart';

// Repository provider
final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return SessionRepositoryImpl(isar);
});

// Timer state
class TimerState {
  final int remainingSeconds;
  final bool isRunning;
  final bool isPaused;
  final SessionType currentType;
  final Session? currentSession;

  /// Absolute wall-clock time at which the running countdown ends.
  /// Used to recompute the remaining time accurately after the OS freezes the
  /// Dart timer (app backgrounded / device locked). Null when not running.
  final DateTime? endTime;

  /// Number of focus sessions completed in the current cycle.
  /// Used to decide when a long break should occur.
  final int completedFocusCount;

  TimerState({
    required this.remainingSeconds,
    required this.isRunning,
    required this.isPaused,
    required this.currentType,
    this.currentSession,
    this.endTime,
    this.completedFocusCount = 0,
  });

  TimerState copyWith({
    int? remainingSeconds,
    bool? isRunning,
    bool? isPaused,
    SessionType? currentType,
    Session? currentSession,
    DateTime? endTime,
    int? completedFocusCount,
    bool clearEndTime = false,
  }) {
    return TimerState(
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isRunning: isRunning ?? this.isRunning,
      isPaused: isPaused ?? this.isPaused,
      currentType: currentType ?? this.currentType,
      currentSession: currentSession ?? this.currentSession,
      endTime: clearEndTime ? null : (endTime ?? this.endTime),
      completedFocusCount: completedFocusCount ?? this.completedFocusCount,
    );
  }

  factory TimerState.initial() {
    return TimerState(
      remainingSeconds: 25 * 60, // 25 minutes default
      isRunning: false,
      isPaused: false,
      currentType: SessionType.focus,
      currentSession: null,
      endTime: null,
      completedFocusCount: 0,
    );
  }
}

// Timer notifier
//
// NOTE: we deliberately use ref.read (not ref.watch) for settings so that
// changing settings (e.g. switching the theme) does NOT recreate the notifier
// and reset a running timer. Live reaction to duration changes is handled via
// the ref.listen below instead.
final timerProvider = StateNotifierProvider<TimerNotifier, TimerState>((ref) {
  final repository = ref.read(sessionRepositoryProvider);
  return TimerNotifier(repository, ref);
});

class TimerNotifier extends StateNotifier<TimerState> {
  final SessionRepository _repository;
  final Ref _ref;
  Timer? _timer;

  /// Current settings, always read fresh from the provider.
  dynamic get settings => _ref.read(settingsNotifierProvider).value;

  TimerNotifier(this._repository, this._ref) : super(TimerState.initial()) {
    _initializeFromSettings();

    // React to settings changes (e.g. updated durations) without recreating
    // the notifier. Only adjusts the displayed duration when idle.
    _ref.listen(settingsNotifierProvider, (previous, next) {
      next.whenData((newSettings) {
        if (!state.isRunning && !state.isPaused) {
          _updateDurationFromSettings(newSettings);
        }
      });
    });
  }

  void _updateDurationFromSettings(dynamic newSettings) {
    final duration = _getDefaultDurationFromSettings(newSettings);
    state = state.copyWith(remainingSeconds: duration * 60);
  }

  void _initializeFromSettings() {
    if (settings != null) {
      state = state.copyWith(
        remainingSeconds: settings.focusDuration * 60,
      );
    }
  }

  // Start timer
  Future<void> start({int? customDuration, int? taskId}) async {
    if (state.isRunning && !state.isPaused) return;

    // If paused, just resume
    if (state.isPaused) {
      // Anchor a fresh end time based on the remaining seconds.
      final endTime =
          DateTime.now().add(Duration(seconds: state.remainingSeconds));
      state = state.copyWith(
        isRunning: true,
        isPaused: false,
        endTime: endTime,
      );

      // Re-schedule the completion notification for the remaining time.
      _ref.read(notificationServiceProvider).startSessionNotifications(
            endTime: endTime,
            title: _completionTitle(state.currentType),
            body: _completionBody(state.currentType),
            soundEnabled: settings?.soundEnabled ?? true,
          );

      _startTicking();
      return;
    }

    // Create new session
    final duration = customDuration ?? _getDefaultDuration();
    final session = Session(
      type: state.currentType,
      durationMinutes: duration,
      startTime: DateTime.now(),
      isCompleted: false,
      taskId: taskId,
    );

    final createdSession = await _repository.createSession(session);

    final endTime = DateTime.now().add(Duration(seconds: duration * 60));

    state = state.copyWith(
      remainingSeconds: duration * 60,
      isRunning: true,
      isPaused: false,
      currentSession: createdSession,
      endTime: endTime,
    );

    // Schedule the completion notification (fires even if app is backgrounded
    // or the device is locked).
    _ref.read(notificationServiceProvider).startSessionNotifications(
          endTime: endTime,
          title: _completionTitle(state.currentType),
          body: _completionBody(state.currentType),
          soundEnabled: settings?.soundEnabled ?? true,
        );

    _startTicking();
  }

  // Pause timer
  void pause() {
    if (!state.isRunning || state.isPaused) return;

    _timer?.cancel();
    // Remove the scheduled completion notification while paused.
    _ref.read(notificationServiceProvider).cancelTimerNotifications();

    // Freeze the remaining time from the absolute end time and clear it so the
    // countdown doesn't keep advancing while paused.
    final remaining = state.endTime != null
        ? state.endTime!.difference(DateTime.now()).inSeconds
        : state.remainingSeconds;

    state = state.copyWith(
      isPaused: true,
      isRunning: false,
      remainingSeconds: remaining > 0 ? remaining : 0,
      clearEndTime: true,
    );
  }

  // Stop/Cancel timer
  Future<void> stop() async {
    _timer?.cancel();

    // Cancel any scheduled / ongoing notifications.
    _ref.read(notificationServiceProvider).cancelTimerNotifications();

    // Delete incomplete session
    if (state.currentSession != null) {
      await _repository.deleteSession(state.currentSession!.id!);
    }

    state = TimerState.initial();
    _initializeFromSettings();
  }

  // Complete timer
  Future<void> complete() async {
    _timer?.cancel();

    final completedType = state.currentType;
    var newFocusCount = state.completedFocusCount;

    if (state.currentSession != null) {
      final completedSession = state.currentSession!.copyWith(
        endTime: DateTime.now(),
        isCompleted: true,
      );
      await _repository.updateSession(completedSession);

      // Count completed focus sessions for the long-break cycle.
      if (completedType == SessionType.focus) {
        newFocusCount += 1;
      }

      // Refresh session history so stats recalculate
      _ref.invalidate(sessionHistoryProvider);
      _ref.invalidate(todaySessionsProvider);
    }

    // Play completion sound / vibration based on settings.
    _playCompletionFeedback();

    // Determine the next session type in the pomodoro cycle.
    final nextType = _getNextSessionType(completedType, newFocusCount);

    // Reset to a fresh state for the next session.
    state = TimerState.initial().copyWith(
      currentType: nextType,
      completedFocusCount: newFocusCount,
    );
    final nextDuration = _getDefaultDuration();
    state = state.copyWith(remainingSeconds: nextDuration * 60);

    // Auto-start the next session if the user enabled it.
    final autoStart = settings?.autoStartBreaks ?? false;
    if (autoStart) {
      await start();
    }
  }

  /// Determines which session comes next in the pomodoro cycle.
  /// Focus -> break (long every N focus sessions), break -> focus.
  SessionType _getNextSessionType(SessionType completed, int focusCount) {
    if (completed == SessionType.focus) {
      // After the configured number of focus sessions, take a long break.
      if (focusCount > 0 &&
          focusCount % AppConstants.sessionsBeforeLongBreak == 0) {
        return SessionType.longBreak;
      }
      return SessionType.shortBreak;
    }
    // After any break, return to focus.
    return SessionType.focus;
  }

  void _playCompletionFeedback() {
    // The completion sound is delivered by the scheduled notification (so it
    // fires even in the background). Here we just clear the ongoing indicator
    // and add an in-app haptic when the app is in the foreground.
    final vibrationEnabled = settings?.vibrationEnabled ?? true;
    _ref.read(notificationServiceProvider).playSessionComplete(
          vibrationEnabled: vibrationEnabled,
        );
  }

  /// Notification title for when a session of [completedType] finishes.
  String _completionTitle(SessionType completedType) {
    switch (completedType) {
      case SessionType.focus:
        return 'Focus complete! 🎉';
      case SessionType.shortBreak:
        return 'Break over ☕';
      case SessionType.longBreak:
        return 'Break over 🌿';
    }
  }

  /// Notification body that tells the user what to do next: rest after a focus
  /// session, get back to work after a break.
  String _completionBody(SessionType completedType) {
    switch (completedType) {
      case SessionType.focus:
        return 'Great work! Time to take a break and recharge. 😌';
      case SessionType.shortBreak:
        return 'Break\'s done — time to focus and get back to it! 💪';
      case SessionType.longBreak:
        return 'Feeling refreshed? Let\'s start a new focus session! 🚀';
    }
  }

  // Change session type
  void changeSessionType(SessionType type) {
    if (state.isRunning) return; // Can't change while running

    state = state.copyWith(currentType: type);

    // Update remaining seconds based on type
    final duration = _getDefaultDuration();
    state = state.copyWith(remainingSeconds: duration * 60);
  }

  // Set custom duration
  void setCustomDuration(int minutes) {
    if (state.isRunning) return;
    state = state.copyWith(remainingSeconds: minutes * 60);
  }

  // Private methods
  void _startTicking() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _tick();
    });
  }

  /// Recomputes the remaining time from the absolute [endTime] so the countdown
  /// stays correct even after the OS paused the Dart timer (background / lock).
  void _tick() {
    final end = state.endTime;
    if (end == null) return;

    final remaining = end.difference(DateTime.now()).inSeconds;

    if (remaining > 0) {
      // Only emit a new state when the displayed second actually changes.
      if (remaining != state.remainingSeconds) {
        state = state.copyWith(remainingSeconds: remaining);
      }
    } else {
      state = state.copyWith(remainingSeconds: 0);
      complete();
    }
  }

  /// Called when the app returns to the foreground. Immediately re-syncs the
  /// countdown (and completes it if it already elapsed while in the background).
  void syncWithRealTime() {
    if (state.isRunning && !state.isPaused) {
      _tick();
    }
  }

  int _getDefaultDuration() {
    if (settings == null) {
      return state.currentType == SessionType.focus
          ? 25
          : state.currentType == SessionType.shortBreak
              ? 5
              : 15;
    }

    return _getDefaultDurationFromSettings(settings);
  }

  int _getDefaultDurationFromSettings(dynamic settings) {
    if (settings == null) {
      return state.currentType == SessionType.focus
          ? 25
          : state.currentType == SessionType.shortBreak
              ? 5
              : 15;
    }

    switch (state.currentType) {
      case SessionType.focus:
        return settings.focusDuration;
      case SessionType.shortBreak:
        return settings.shortBreakDuration;
      case SessionType.longBreak:
        return settings.longBreakDuration;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

// Session history provider
final sessionHistoryProvider = FutureProvider<List<Session>>((ref) async {
  final repository = ref.watch(sessionRepositoryProvider);
  return repository.getCompletedSessions();
});

// Today's sessions provider
final todaySessionsProvider = FutureProvider<List<Session>>((ref) async {
  final repository = ref.watch(sessionRepositoryProvider);
  final now = DateTime.now();
  final startOfDay = DateTime(now.year, now.month, now.day);
  final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
  return repository.getSessionsByDateRange(startOfDay, endOfDay);
});
