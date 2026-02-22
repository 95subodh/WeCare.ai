import 'package:we_care_ai/models/task.dart';

/// Extension methods for TaskStatus enum
extension TaskStatusExt on TaskStatus {
  /// Get human-readable display name for task status
  String get displayName {
    switch (this) {
      case TaskStatus.pending:
        return 'Pending';
      case TaskStatus.in_progress:
        return 'In Progress';
      case TaskStatus.completed:
        return 'Completed';
      case TaskStatus.missed:
        return 'Missed';
    }
  }

  /// Get color representation for task status
  /// Returns a color code as string (can be converted to Color in UI)
  String get colorCode {
    switch (this) {
      case TaskStatus.pending:
        return '#FFA500'; // Orange
      case TaskStatus.in_progress:
        return '#4CAF50'; // Green
      case TaskStatus.completed:
        return '#2196F3'; // Blue
      case TaskStatus.missed:
        return '#F44336'; // Red
    }
  }

  /// Check if task is active (not completed or missed)
  bool get isActive {
    return this == TaskStatus.pending || this == TaskStatus.in_progress;
  }

  /// Check if task is complete
  bool get isComplete {
    return this == TaskStatus.completed;
  }

  /// Check if task needs attention
  bool get needsAttention {
    return this == TaskStatus.missed || this == TaskStatus.pending;
  }
}
