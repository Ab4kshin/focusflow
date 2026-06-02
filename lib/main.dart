import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'core/services/notification_service.dart';
import 'features/timer/data/models/session_model.dart';
import 'features/tasks/data/models/task_model.dart';
import 'features/settings/data/models/settings_model.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Isar database
  final dir = await getApplicationDocumentsDirectory();
  final isar = await Isar.open(
    [SessionModelSchema, TaskModelSchema, SettingsModelSchema],
    directory: dir.path,
  );

  // Initialize default settings if not exists
  final existingSettings = await isar.settingsModels.get(1);
  if (existingSettings == null) {
    await isar.writeTxn(() async {
      await isar.settingsModels.put(SettingsModel.defaultSettings());
    });
  }

  // Initialize notifications (requests permissions on iOS/Android).
  final notificationService = NotificationService();
  await notificationService.init();

  runApp(
    ProviderScope(
      overrides: [
        isarProvider.overrideWithValue(isar),
        notificationServiceProvider.overrideWithValue(notificationService),
      ],
      child: const FocusFlowApp(),
    ),
  );
}

// Provider for Isar instance
final isarProvider = Provider<Isar>((ref) {
  throw UnimplementedError('Isar instance must be overridden');
});

// Provider for the notification service (overridden in main).
final notificationServiceProvider = Provider<NotificationService>((ref) {
  throw UnimplementedError('NotificationService must be overridden');
});
