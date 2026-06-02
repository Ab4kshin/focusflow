enum SessionType {
  focus,
  shortBreak,
  longBreak,
}

class Session {
  final int? id;
  final SessionType type;
  final int durationMinutes;
  final DateTime startTime;
  final DateTime? endTime;
  final bool isCompleted;
  final int? taskId;

  Session({
    this.id,
    required this.type,
    required this.durationMinutes,
    required this.startTime,
    this.endTime,
    required this.isCompleted,
    this.taskId,
  });

  /// Creates a copy with updated fields
  Session copyWith({
    int? id,
    SessionType? type,
    int? durationMinutes,
    DateTime? startTime,
    DateTime? endTime,
    bool? isCompleted,
    int? taskId,
  }) {
    return Session(
      id: id ?? this.id,
      type: type ?? this.type,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isCompleted: isCompleted ?? this.isCompleted,
      taskId: taskId ?? this.taskId,
    );
  }

  /// Gets actual duration in minutes (if completed)
  int? get actualDurationMinutes {
    if (endTime == null) return null;
    return endTime!.difference(startTime).inMinutes;
  }

  /// Gets actual duration in seconds (if completed)
  int? get actualDurationSeconds {
    if (endTime == null) return null;
    return endTime!.difference(startTime).inSeconds;
  }

  /// Checks if session is currently active
  bool get isActive {
    return !isCompleted && endTime == null;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Session &&
        other.id == id &&
        other.type == type &&
        other.durationMinutes == durationMinutes &&
        other.startTime == startTime &&
        other.endTime == endTime &&
        other.isCompleted == isCompleted &&
        other.taskId == taskId;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      type,
      durationMinutes,
      startTime,
      endTime,
      isCompleted,
      taskId,
    );
  }

  @override
  String toString() {
    return 'Session(id: $id, type: $type, duration: $durationMinutes min, '
        'startTime: $startTime, endTime: $endTime, isCompleted: $isCompleted, taskId: $taskId)';
  }
}
