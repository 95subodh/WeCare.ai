import 'package:cloud_firestore/cloud_firestore.dart';

/// Model for task completion data
class TaskCompletion {
  final String id;
  final String taskId;
  final String caregiverId;
  final List<String> photoUrls;
  final String? signature;
  final String? notes;
  final DateTime completedAt;
  final Map<String, dynamic>? metadata;

  TaskCompletion({
    required this.id,
    required this.taskId,
    required this.caregiverId,
    required this.photoUrls,
    this.signature,
    this.notes,
    required this.completedAt,
    this.metadata,
  });

  /// Factory constructor to create TaskCompletion from Firestore document
  factory TaskCompletion.fromMap(Map<String, dynamic> map, String id) {
    return TaskCompletion(
      id: id,
      taskId: map['taskId'] ?? '',
      caregiverId: map['caregiverId'] ?? '',
      photoUrls: List<String>.from(map['photoUrls'] ?? []),
      signature: map['signature'],
      notes: map['notes'],
      completedAt: (map['completedAt'] as Timestamp).toDate(),
      metadata: map['metadata'],
    );
  }

  /// Convert TaskCompletion to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'taskId': taskId,
      'caregiverId': caregiverId,
      'photoUrls': photoUrls,
      'signature': signature,
      'notes': notes,
      'completedAt': completedAt,
      'metadata': metadata,
    };
  }
}
