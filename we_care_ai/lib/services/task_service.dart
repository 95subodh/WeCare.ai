import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:we_care_ai/models/task.dart';
import 'package:we_care_ai/models/task_completion.dart';

/// Service for managing tasks in the caregiver app
class TaskService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get tasks for a specific caregiver
  Stream<List<Task>> getTasksForCaregiver(String caregiverId) {
    return _firestore
        .collection('tasks')
        .where('assignedTo', isEqualTo: caregiverId)
        .where('status', whereIn: ['pending', 'in_progress'])
        .orderBy('scheduledTime', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Task.fromMap(doc.data(), doc.id))
            .toList());
  }

  /// Get completed tasks for a caregiver within a date range
  Stream<List<Task>> getCompletedTasksForCaregiver(
    String caregiverId,
    DateTime startDate,
    DateTime endDate,
  ) {
    return _firestore
        .collection('tasks')
        .where('assignedTo', isEqualTo: caregiverId)
        .where('status', isEqualTo: 'completed')
        .where('completedTime', isGreaterThanOrEqualTo: startDate)
        .where('completedTime', isLessThanOrEqualTo: endDate)
        .orderBy('completedTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Task.fromMap(doc.data(), doc.id))
            .toList());
  }

  /// Get tasks for a specific client
  Stream<List<Task>> getTasksForClient(String clientId) {
    return _firestore
        .collection('tasks')
        .where('clientId', isEqualTo: clientId)
        .where('status', whereIn: ['pending', 'in_progress'])
        .orderBy('scheduledTime', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Task.fromMap(doc.data(), doc.id))
            .toList());
  }

  /// Update task status
  Future<void> updateTaskStatus(
    String taskId,
    TaskStatus status,
    String? completedBy,
  ) async {
    final updateData = <String, dynamic>{
      'status': status.toString(),
      'updatedAt': DateTime.now(),
    };

    if (status == TaskStatus.completed) {
      updateData['completedTime'] = DateTime.now();
      if (completedBy != null) {
        updateData['completedBy'] = completedBy;
      }
    }

    await _firestore.collection('tasks').doc(taskId).update(updateData);
  }

  /// Start a task (change status to in_progress)
  Future<void> startTask(String taskId, String caregiverId) async {
    await _firestore.collection('tasks').doc(taskId).update({
      'status': TaskStatus.in_progress.toString(),
      'completedBy': caregiverId,
      'updatedAt': DateTime.now(),
    });
  }

  /// Complete a task with photo verification
  Future<void> completeTaskWithVerification(
    String taskId,
    String caregiverId,
    String clientId,
    List<String> photoUrls,
    Map<String, dynamic> imageAnalysisResults,
    String? locationData,
    String? notes,
  ) async {
    // Create task completion record
    final completion = TaskCompletion(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      taskId: taskId,
      caregiverId: caregiverId,
      clientId: clientId,
      startTime: DateTime.now().subtract(Duration(minutes: 30)), // Assume 30 min task
      endTime: DateTime.now(),
      photoUrls: photoUrls,
      imageAnalysisResults: imageAnalysisResults,
      locationData: locationData,
      notes: notes,
      verified: imageAnalysisResults.isNotEmpty,
      createdAt: DateTime.now(),
    );

    // Save completion record
    await _firestore
        .collection('task_completions')
        .doc(completion.id)
        .set(completion.toMap());

    // Update task status
    await updateTaskStatus(taskId, TaskStatus.completed, caregiverId);
  }

  /// Get task by ID
  Future<Task?> getTaskById(String taskId) async {
    try {
      final doc = await _firestore.collection('tasks').doc(taskId).get();
      if (doc.exists) {
        return Task.fromMap(doc.data()!, doc.id);
      }
    } catch (e) {
      print('Error fetching task: $e');
    }
    return null;
  }

  /// Create a new task
  Future<String> createTask(Task task) async {
    final docRef = await _firestore.collection('tasks').add(task.toMap());
    return docRef.id;
  }

  /// Update an existing task
  Future<void> updateTask(Task task) async {
    await _firestore.collection('tasks').doc(task.id).update(task.toMap());
  }

  /// Delete a task
  Future<void> deleteTask(String taskId) async {
    await _firestore.collection('tasks').doc(taskId).delete();
  }

  /// Get overdue tasks for a caregiver
  Stream<List<Task>> getOverdueTasks(String caregiverId) {
    final now = DateTime.now();
    return _firestore
        .collection('tasks')
        .where('assignedTo', isEqualTo: caregiverId)
        .where('status', isEqualTo: 'pending')
        .where('scheduledTime', isLessThan: now)
        .orderBy('scheduledTime', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Task.fromMap(doc.data(), doc.id))
            .toList());
  }

  /// Get tasks due soon (within 30 minutes)
  Stream<List<Task>> getTasksDueSoon(String caregiverId) {
    final now = DateTime.now();
    final soon = now.add(Duration(minutes: 30));
    return _firestore
        .collection('tasks')
        .where('assignedTo', isEqualTo: caregiverId)
        .where('status', isEqualTo: 'pending')
        .where('scheduledTime', isGreaterThanOrEqualTo: now)
        .where('scheduledTime', isLessThanOrEqualTo: soon)
        .orderBy('scheduledTime', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Task.fromMap(doc.data(), doc.id))
            .toList());
  }

  /// Get task completion history
  Stream<List<TaskCompletion>> getTaskCompletionHistory(
    String taskId,
    int limit,
  ) {
    return _firestore
        .collection('task_completions')
        .where('taskId', isEqualTo: taskId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TaskCompletion.fromMap(doc.data()))
            .toList());
  }

  /// Get task statistics for a caregiver
  Future<Map<String, dynamic>> getTaskStatistics(String caregiverId) async {
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = startOfDay.add(Duration(hours: 24));

      // Get today's tasks
      final todayTasksSnapshot = await _firestore
          .collection('tasks')
          .where('assignedTo', isEqualTo: caregiverId)
          .where('scheduledTime', isGreaterThanOrEqualTo: startOfDay)
          .where('scheduledTime', isLessThan: endOfDay)
          .get();

      final todayTasks = todayTasksSnapshot.docs
          .map((doc) => Task.fromMap(doc.data(), doc.id))
          .toList();

      // Calculate statistics
      final totalTasks = todayTasks.length;
      final completedTasks = todayTasks
          .where((task) => task.status == TaskStatus.completed)
          .length;
      final pendingTasks = todayTasks
          .where((task) => task.status == TaskStatus.pending)
          .length;
      final inProgressTasks = todayTasks
          .where((task) => task.status == TaskStatus.in_progress)
          .length;
      final missedTasks = todayTasks
          .where((task) => task.isOverdue && task.status == TaskStatus.pending)
          .length;

      final completionRate = totalTasks > 0
          ? (completedTasks / totalTasks) * 100
          : 0.0;

      return {
        'totalTasks': totalTasks,
        'completedTasks': completedTasks,
        'pendingTasks': pendingTasks,
        'inProgressTasks': inProgressTasks,
        'missedTasks': missedTasks,
        'completionRate': completionRate,
      };
    } catch (e) {
      print('Error getting task statistics: $e');
      return {
        'totalTasks': 0,
        'completedTasks': 0,
        'pendingTasks': 0,
        'inProgressTasks': 0,
        'missedTasks': 0,
        'completionRate': 0.0,
      };
    }
  }
}