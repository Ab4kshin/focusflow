import 'package:isar/isar.dart';
import '../../domain/entities/settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../models/settings_model.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final Isar isar;

  SettingsRepositoryImpl(this.isar);

  @override
  Future<Settings> getSettings() async {
    final model = await isar.settingsModels.get(1);
    if (model == null) {
      // Return default settings if not found
      final defaultSettings = Settings.defaultSettings();
      await updateSettings(defaultSettings);
      return defaultSettings;
    }
    return model.toEntity();
  }

  @override
  Future<void> updateSettings(Settings settings) async {
    final model = SettingsModel.fromEntity(settings);
    await isar.writeTxn(() async {
      await isar.settingsModels.put(model);
    });
  }
}
