import 'package:cloud_firestore/cloud_firestore.dart';

/// Task model for daily caregiver tasks
class Task {
  final String id;
  final String companyId;
  final String clientId;
  final String title;
  final String description;
  final TaskType type;
  final TaskPriority priority;
  final DateTime scheduledTime;
  final DateTime? completedTime;
  final String? completedBy;
  final TaskStatus status;
  final List<String> requiredPhotos;
  final String? notes;
  final bool requiresSignature;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? assignedTo;

  Task({
    required this.id,
    required this.companyId,
    required this.clientId,
    required this.title,
    required this.description,
    required this.type,
    required this.priority,
    required this.scheduledTime,
    this.completedTime,
    this.completedBy,
    required this.status,
    required this.requiredPhotos,
    this.notes,
    required this.requiresSignature,
    required this.createdAt,
    this.updatedAt,
    this.assignedTo,
  });

  /// Factory constructor to create Task from Firestore document
  factory Task.fromMap(Map<String, dynamic> map, String id) {
    return Task(
      id: id,
      companyId: map['companyId'] ?? '',
      clientId: map['clientId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      type: TaskType.values.firstWhere(
        (type) => type.toString() == map['type'],
        orElse: () => TaskType.general,
      ),
      priority: TaskPriority.values.firstWhere(
        (priority) => priority.toString() == map['priority'],
        orElse: () => TaskPriority.medium,
      ),
      scheduledTime: (map['scheduledTime'] as Timestamp).toDate(),
      completedTime: map['completedTime'] != null
          ? (map['completedTime'] as Timestamp).toDate()
          : null,
      completedBy: map['completedBy'],
      status: TaskStatus.values.firstWhere(
        (status) => status.toString() == map['status'],
        orElse: () => TaskStatus.pending,
      ),
      requiredPhotos: List<String>.from(map['requiredPhotos'] ?? []),
      notes: map['notes'],
      requiresSignature: map['requiresSignature'] ?? false,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] as Timestamp).toDate()
          : null,
      assignedTo: map['assignedTo'],
    );
  }

  /// Convert Task to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'companyId': companyId,
      'clientId': clientId,
      'title': title,
      'description': description,
      'type': type.toString(),
      'priority': priority.toString(),
      'scheduledTime': scheduledTime,
      'completedTime': completedTime,
      'completedBy': completedBy,
      'status': status.toString(),
      'requiredPhotos': requiredPhotos,
      'notes': notes,
      'requiresSignature': requiresSignature,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'assignedTo': assignedTo,
    };
  }

  /// Check if task is overdue
  bool get isOverdue {
    if (status == TaskStatus.completed) return false;
    return DateTime.now().isAfter(scheduledTime);
  }

  /// Get time remaining until scheduled time
  Duration? get timeRemaining {
    if (status == TaskStatus.completed) return null;
    return scheduledTime.difference(DateTime.now());
  }

  /// Check if task is due soon (within 30 minutes)
  bool get isDueSoon {
    if (status == TaskStatus.completed) return false;
    final timeDiff = scheduledTime.difference(DateTime.now());
    return timeDiff.isNegative || timeDiff.inMinutes <= 30;
  }

  /// Get task duration in minutes
  int get durationMinutes {
    if (completedTime == null) return 0;
    return completedTime!.difference(scheduledTime).inMinutes;
  }

  /// Get task color based on priority and status
  String get taskColor {
    if (status == TaskStatus.completed) return '#4CAF50'; // Green
    if (isOverdue) return '#F44336'; // Red
    
    switch (priority) {
      case TaskPriority.high:
        return '#FF5722'; // Orange-Red
      case TaskPriority.medium:
        return '#FF9800'; // Orange
      case TaskPriority.low:
        return '#2196F3'; // Blue
      case TaskPriority.general:
        return '#757575'; // Grey
    }
  }

  /// Get task icon name based on type
  String get iconName {
    switch (type) {
      case TaskType.medication:
        return 'pill';
      case TaskType.meal:
        return 'restaurant';
      case TaskType.hygiene:
        return 'shower';
      case TaskType.exercise:
        return 'fitness_center';
      case TaskType.companionship:
        return 'face';
      case TaskType.medical_appointment:
        return 'event';
      case TaskType.shopping:
        return 'shopping_cart';
      case TaskType.general:
      default:
        return 'task';
    }
  }
}

/// Task type enum
enum TaskType {
  medication,
  meal,
  hygiene,
  exercise,
  companionship,
  medical_appointment,
  shopping,
  general,
}

/// Extension to get task type display name
extension TaskTypeExtension on TaskType {
  String get displayName {
    switch (this) {
      case TaskType.medication:
        return 'Medication';
      case TaskType.meal:
        return 'Meal';
      case TaskType.hygiene:
        return 'Hygiene';
      case TaskType.exercise:
        return 'Exercise';
      case TaskType.companionship:
        return 'Companionship';
      case TaskType.medical_appointment:
        return 'Medical Appointment';
      case TaskType.shopping:
        return 'Shopping';
      case TaskType.general:
        return 'General';
    }
  }

  String get icon {
    switch (this) {
      case TaskType.medication:
        return 'pill';
      case TaskType.meal:
        return 'restaurant';
      case TaskType.hygiene:
        return 'shower';
      case TaskType.exercise:
        return 'fitness_center';
      case TaskType.companionship:
        return 'face';
      case TaskType.medical_appointment:
        return 'event';
      case TaskType.shopping:
        return 'shopping_cart';
      case TaskType.general:
        return 'task';
    }
  }
}

/// Task priority enum
enum TaskPriority {
  high,
  medium,
  low,
  general,
}

/// Extension to get task priority display name
extension TaskPriorityExtension on TaskPriority {
  String get displayName {
    switch (this) {
      case TaskPriority.high:
        return 'High';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.general:
        return 'General';
    }
  }
}

/// Task status enum
enum TaskStatus {
  pending,
  in_progress,
  completed,
  missed,
}

/// Extension to get task status display name
extension TaskStatusExtension on TaskStatus {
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

  String get color {
    switch (this) {
      case TaskStatus.pending:
        return '#757575'; // Grey
      case TaskStatus.in_progress:
        return '#FF9800'; // Orange
      case TaskStatus.completed:
        return '#4CAF50'; // Green
      case TaskStatus.missed:
        return '#F44336'; // Red
    }
  }
}

/// Task completion record with photo verification
class TaskCompletion {
  final String id;
  final String taskId;
  final String caregiverId;
  final String clientId;
  final DateTime startTime;
  final DateTime endTime;
  final List<String> photoUrls;
  final Map<String, dynamic> imageAnalysisResults;
  final String? locationData;
  final String? notes;
  final bool verified;
  final DateTime createdAt;
  final String? signatureUrl;

  TaskCompletion({
    required this.id,
    required this.taskId,
    required this.caregiverId,
    required this.clientId,
    required this.startTime,
    required this.endTime,
    required this.photoUrls,
    required this.imageAnalysisResults,
    this.locationData,
    this.notes,
    required this.verified,
    required this.createdAt,
    this.signatureUrl,
  });

  /// Factory constructor to create TaskCompletion from Map
  factory TaskCompletion.fromMap(Map<String, dynamic> map) {
    return TaskCompletion(
      id: map['id'] ?? '',
      taskId: map['taskId'] ?? '',
      caregiverId: map['caregiverId'] ?? '',
      clientId: map['clientId'] ?? '',
      startTime: (map['startTime'] as Timestamp).toDate(),
      endTime: (map['endTime'] as Timestamp).toDate(),
      photoUrls: List<String>.from(map['photoUrls'] ?? []),
      imageAnalysisResults: Map<String, dynamic>.from(map['imageAnalysisResults'] ?? {}),
      locationData: map['locationData'],
      notes: map['notes'],
      verified: map['verified'] ?? false,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      signatureUrl: map['signatureUrl'],
    );
  }

  /// Convert TaskCompletion to Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'taskId': taskId,
      'caregiverId': caregiverId,
      'clientId': clientId,
      'startTime': startTime,
      'endTime': endTime,
      'photoUrls': photoUrls,
      'imageAnalysisResults': imageAnalysisResults,
      'locationData': locationData,
      'notes': notes,
      'verified': verified,
      'createdAt': createdAt,
      'signatureUrl': signatureUrl,
    };
  }

  /// Get task duration in minutes
  int get durationMinutes {
    return endTime.difference(startTime).inMinutes;
  }

  /// Check if all required photos are present
  bool hasAllRequiredPhotos(List<String> requiredPhotos) {
    return requiredPhotos.every((photoType) => 
        photoUrls.any((url) => url.contains(photoType.toLowerCase())));
  }

  /// Get verification status
  TaskVerificationStatus get verificationStatus {
    if (verified) return TaskVerificationStatus.verified;
    if (imageAnalysisResults.isNotEmpty) return TaskVerificationStatus.pending;
    return TaskVerificationStatus.failed;
  }
}

/// Task verification status enum
enum TaskVerificationStatus {
  verified,
  pending,
  failed,
}

/// Extension to get verification status display name
extension TaskVerificationStatusExtension on TaskVerificationStatus {
  String get displayName {
    switch (this) {
      case TaskVerificationStatus.verified:
        return 'Verified';
      case TaskVerificationStatus.pending:
        return 'Pending Verification';
      case TaskVerificationStatus.failed:
        return 'Verification Failed';
    }
  }

  String get color {
    switch (this) {
      case TaskVerificationStatus.verified:
        return '#4CAF50'; // Green
      case TaskVerificationStatus.pending:
        return '#FF9800'; // Orange
      case TaskVerificationStatus.failed:
        return '#F44336'; // Red
    }
  }
}