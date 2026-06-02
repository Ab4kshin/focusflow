import 'package:isar/isar.dart';
import '../../domain/entities/session.dart';
import '../../domain/repositories/session_repository.dart';
import '../models/session_model.dart';

class SessionRepositoryImpl implements SessionRepository {
  final Isar isar;

  SessionRepositoryImpl(this.isar);

  @override
  Future<Session> createSession(Session session) async {
    final model = SessionModel.fromEntity(session);
    await isar.writeTxn(() async {
      await isar.sessionModels.put(model);
    });
    return model.toEntity();
  }

  @override
  Future<Session> updateSession(Session session) async {
    if (session.id == null) {
      throw ArgumentError('Session ID cannot be null for update');
    }
    final model = SessionModel.fromEntity(session);
    await isar.writeTxn(() async {
      await isar.sessionModels.put(model);
    });
    return model.toEntity();
  }

  @override
  Future<void> deleteSession(int id) async {
    await isar.writeTxn(() async {
      await isar.sessionModels.delete(id);
    });
  }

  @override
  Future<Session?> getSessionById(int id) async {
    final model = await isar.sessionModels.get(id);
    return model?.toEntity();
  }

  @override
  Future<List<Session>> getAllSessions() async {
    final models = await isar.sessionModels.where().findAll();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<Session>> getSessionsByDateRange(
      DateTime start, DateTime end) async {
    final models = await isar.sessionModels
        .filter()
        .startTimeBetween(start, end)
        .findAll();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<Session>> getCompletedSessions() async {
    final models = await isar.sessionModels
        .filter()
        .isCompletedEqualTo(true)
        .sortByStartTimeDesc()
        .findAll();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<Session?> getActiveSession() async {
    final model = await isar.sessionModels
        .filter()
        .isCompletedEqualTo(false)
        .findFirst();
    return model?.toEntity();
  }
}
