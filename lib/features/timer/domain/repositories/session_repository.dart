import '../../domain/entities/session.dart';

abstract class SessionRepository {
  Future<Session> createSession(Session session);
  Future<Session> updateSession(Session session);
  Future<void> deleteSession(int id);
  Future<Session?> getSessionById(int id);
  Future<List<Session>> getAllSessions();
  Future<List<Session>> getSessionsByDateRange(DateTime start, DateTime end);
  Future<List<Session>> getCompletedSessions();
  Future<Session?> getActiveSession();
}
