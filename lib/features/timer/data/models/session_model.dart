import 'package:isar/isar.dart';
import '../../domain/entities/session.dart';

part 'session_model.g.dart';

@collection
class SessionModel {
  Id id = Isar.autoIncrement;

  @enumerated
  late SessionType type;

  late int durationMinutes;

  late DateTime startTime;

  DateTime? endTime;

  late bool isCompleted;

  int? taskId;

  /// Converts model to domain entity
  Session toEntity() {
    return Session(
      id: id,
      type: type,
      durationMinutes: durationMinutes,
      startTime: startTime,
      endTime: endTime,
      isCompleted: isCompleted,
      taskId: taskId,
    );
  }

  /// Creates model from domain entity
  static SessionModel fromEntity(Session session) {
    return SessionModel()
      ..id = session.id ?? Isar.autoIncrement
      ..type = session.type
      ..durationMinutes = session.durationMinutes
      ..startTime = session.startTime
      ..endTime = session.endTime
      ..isCompleted = session.isCompleted
      ..taskId = session.taskId;
  }
}
