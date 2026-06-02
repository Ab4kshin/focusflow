import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../main.dart';
import '../../domain/entities/settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../data/repositories/settings_repository_impl.dart';

// Repository provider
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return SettingsRepositoryImpl(isar);
});

// Settings state provider
final settingsProvider = StreamProvider<Settings>((ref) {
  final repository = ref.watch(settingsRepositoryProvider);
  return Stream.fromFuture(repository.getSettings());
});

// Settings notifier for updates
final settingsNotifierProvider =
    StateNotifierProvider<SettingsNotifier, AsyncValue<Settings>>((ref) {
  final repository = ref.watch(settingsRepositoryProvider);
  return SettingsNotifier(repository);
});

class SettingsNotifier extends StateNotifier<AsyncValue<Settings>> {
  final SettingsRepository _repository;

  SettingsNotifier(this._repository) : super(const AsyncValue.loading()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    state = const AsyncValue.loading();
    try {
      final settings = await _repository.getSettings();
      state = AsyncValue.data(settings);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateSettings(Settings settings) async {
    try {
      await _repository.updateSettings(settings);
      state = AsyncValue.data(settings);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateFocusDuration(int minutes) async {
    final currentSettings = state.value;
    if (currentSettings != null) {
      await updateSettings(currentSettings.copyWith(focusDuration: minutes));
    }
  }

  Future<void> updateShortBreakDuration(int minutes) async {
    final currentSettings = state.value;
    if (currentSettings != null) {
      await updateSettings(
          currentSettings.copyWith(shortBreakDuration: minutes));
    }
  }

  Future<void> updateLongBreakDuration(int minutes) async {
    final currentSettings = state.value;
    if (currentSettings != null) {
      await updateSettings(currentSettings.copyWith(longBreakDuration: minutes));
    }
  }

  Future<void> toggleDarkMode() async {
    final currentSettings = state.value;
    if (currentSettings != null) {
      await updateSettings(
          currentSettings.copyWith(isDarkMode: !currentSettings.isDarkMode));
    }
  }

  Future<void> toggleAutoStartBreaks() async {
    final currentSettings = state.value;
    if (currentSettings != null) {
      await updateSettings(currentSettings.copyWith(
          autoStartBreaks: !currentSettings.autoStartBreaks));
    }
  }

  Future<void> toggleSound() async {
    final currentSettings = state.value;
    if (currentSettings != null) {
      await updateSettings(
          currentSettings.copyWith(soundEnabled: !currentSettings.soundEnabled));
    }
  }

  Future<void> toggleVibration() async {
    final currentSettings = state.value;
    if (currentSettings != null) {
      await updateSettings(currentSettings.copyWith(
          vibrationEnabled: !currentSettings.vibrationEnabled));
    }
  }

  Future<void> updateDailyGoal(int minutes) async {
    final currentSettings = state.value;
    if (currentSettings != null) {
      await updateSettings(currentSettings.copyWith(dailyGoalMinutes: minutes));
    }
  }
}
