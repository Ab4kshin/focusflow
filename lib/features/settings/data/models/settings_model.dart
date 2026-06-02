import 'package:isar/isar.dart';
import '../../domain/entities/settings.dart';

part 'settings_model.g.dart';

@collection
class SettingsModel {
  Id id = 1; // Singleton - always ID 1

  late int focusDuration;

  late int shortBreakDuration;

  late int longBreakDuration;

  late bool autoStartBreaks;

  late bool soundEnabled;

  late bool vibrationEnabled;

  late int dailyGoalMinutes;

  late bool isDarkMode;

  /// Converts model to domain entity
  Settings toEntity() {
    return Settings(
      focusDuration: focusDuration,
      shortBreakDuration: shortBreakDuration,
      longBreakDuration: longBreakDuration,
      autoStartBreaks: autoStartBreaks,
      soundEnabled: soundEnabled,
      vibrationEnabled: vibrationEnabled,
      dailyGoalMinutes: dailyGoalMinutes,
      isDarkMode: isDarkMode,
    );
  }

  /// Creates model from domain entity
  static SettingsModel fromEntity(Settings settings) {
    return SettingsModel()
      ..id = 1
      ..focusDuration = settings.focusDuration
      ..shortBreakDuration = settings.shortBreakDuration
      ..longBreakDuration = settings.longBreakDuration
      ..autoStartBreaks = settings.autoStartBreaks
      ..soundEnabled = settings.soundEnabled
      ..vibrationEnabled = settings.vibrationEnabled
      ..dailyGoalMinutes = settings.dailyGoalMinutes
      ..isDarkMode = settings.isDarkMode;
  }

  /// Creates default settings model
  static SettingsModel defaultSettings() {
    return SettingsModel()
      ..id = 1
      ..focusDuration = 25
      ..shortBreakDuration = 5
      ..longBreakDuration = 15
      ..autoStartBreaks = false
      ..soundEnabled = true
      ..vibrationEnabled = true
      ..dailyGoalMinutes = 120
      ..isDarkMode = false;
  }
}
