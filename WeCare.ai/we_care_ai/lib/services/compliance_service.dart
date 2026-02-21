import 'package:flutter/foundation.dart';
import 'package:we_care_ai/models/ai_analysis_result.dart';
import 'package:we_care_ai/models/task.dart';
import 'package:we_care_ai/services/task_service.dart';

class ComplianceService {
  final TaskService _taskService;

  ComplianceService(this._taskService);

  /// Check compliance for a specific task
  Future<ComplianceResult> checkTaskCompliance(String taskId) async {
    try {
      final task = await _taskService.getTask(taskId);
      if (task == null) {
        throw Exception('Task not found');
      }

      // Get photos for this task
      final photos = await _taskService.getTaskPhotos(taskId);
      
      if (photos.isEmpty) {
        return ComplianceResult(
          complianceFlags: ['No photos uploaded for this task'],
          safetyIssues: [],
          overallCompliance: 0,
        );
      }

      // Analyze compliance based on photos
      return _analyzeTaskCompliance(task, photos);
    } catch (error) {
      print('Compliance check failed: $error');
      return ComplianceResult(
        complianceFlags: ['Compliance check failed'],
        safetyIssues: [],
        overallCompliance: 0,
      );
    }
  }

  /// Analyze compliance based on task and photos
  ComplianceResult _analyzeTaskCompliance(Task task, List<Photo> photos) {
    final complianceFlags = <String>[];
    final safetyIssues = <String>[];
    double complianceScore = 100.0;

    // Check if photos exist
    if (photos.isEmpty) {
      complianceFlags.add('No photo documentation');
      complianceScore -= 50;
    } else {
      // Analyze each photo's AI results
      final aiResults = photos
          .where((photo) => photo.aiAnalysis != null)
          .map((photo) => photo.aiAnalysis!)
          .toList();

      if (aiResults.isEmpty) {
        complianceFlags.add('No AI analysis available');
        complianceScore -= 30;
      } else {
        // Calculate average compliance score
        final avgCompliance = aiResults.fold(0.0, (sum, result) => sum + result.overallCompliance) / aiResults.length;
        complianceScore = avgCompliance;

        // Collect compliance flags and safety issues
        for (final result in aiResults) {
          complianceFlags.addAll(result.complianceFlags);
          safetyIssues.addAll(result.safetyIssues);
        }
      }
    }

    // Task-specific compliance checks
    complianceScore = _applyTaskSpecificRules(task, complianceFlags, safetyIssues, complianceScore);

    return ComplianceResult(
      complianceFlags: complianceFlags,
      safetyIssues: safetyIssues,
      overallCompliance: complianceScore.clamp(0, 100),
    );
  }

  /// Apply task-specific compliance rules
  double _applyTaskSpecificRules(
    Task task,
    List<String> complianceFlags,
    List<String> safetyIssues,
    double baseScore,
  ) {
    double score = baseScore;

    switch (task.type) {
      case 'medication':
        score = _checkMedicationCompliance(task, complianceFlags, safetyIssues, score);
        break;
      case 'hygiene':
        score = _checkHygieneCompliance(task, complianceFlags, safetyIssues, score);
        break;
      case 'meal':
        score = _checkMealCompliance(task, complianceFlags, safetyIssues, score);
        break;
      case 'exercise':
        score = _checkExerciseCompliance(task, complianceFlags, safetyIssues, score);
        break;
      case 'vitals':
        score = _checkVitalsCompliance(task, complianceFlags, safetyIssues, score);
        break;
      default:
        score = _checkGeneralCompliance(task, complianceFlags, safetyIssues, score);
    }

    return score;
  }

  /// Check medication task compliance
  double _checkMedicationCompliance(
    Task task,
    List<String> complianceFlags,
    List<String> safetyIssues,
    double score,
  ) {
    // Check if medication was properly documented
    if (!task.description.toLowerCase().contains('medication') && 
        !task.description.toLowerCase().contains('pill') &&
        !task.description.toLowerCase().contains('dose')) {
      complianceFlags.add('Task description unclear for medication administration');
      score -= 10;
    }

    // Check timing compliance (medication should be within reasonable time window)
    if (task.completedAt != null) {
      final timeDiff = task.completedAt!.difference(task.createdAt).inMinutes;
      if (timeDiff > 60) { // More than 1 hour late
        complianceFlags.add('Medication administration significantly delayed');
        score -= 15;
      } else if (timeDiff > 30) { // More than 30 minutes late
        complianceFlags.add('Medication administration delayed');
        score -= 5;
      }
    }

    return score;
  }

  /// Check hygiene task compliance
  double _checkHygieneCompliance(
    Task task,
    List<String> complianceFlags,
    List<String> safetyIssues,
    double score,
  ) {
    // Check if hygiene was properly documented
    if (!task.description.toLowerCase().contains('hygiene') && 
        !task.description.toLowerCase().contains('clean') &&
        !task.description.toLowerCase().contains('bath')) {
      complianceFlags.add('Task description unclear for hygiene task');
      score -= 10;
    }

    return score;
  }

  /// Check meal task compliance
  double _checkMealCompliance(
    Task task,
    List<String> complianceFlags,
    List<String> safetyIssues,
    double score,
  ) {
    // Check if meal was properly documented
    if (!task.description.toLowerCase().contains('meal') && 
        !task.description.toLowerCase().contains('food') &&
        !task.description.toLowerCase().contains('eat')) {
      complianceFlags.add('Task description unclear for meal task');
      score -= 10;
    }

    return score;
  }

  /// Check exercise task compliance
  double _checkExerciseCompliance(
    Task task,
    List<String> complianceFlags,
    List<String> safetyIssues,
    double score,
  ) {
    // Check if exercise was properly documented
    if (!task.description.toLowerCase().contains('exercise') && 
        !task.description.toLowerCase().contains('walk') &&
        !task.description.toLowerCase().contains('stretch')) {
      complianceFlags.add('Task description unclear for exercise task');
      score -= 10;
    }

    return score;
  }

  /// Check vitals task compliance
  double _checkVitalsCompliance(
    Task task,
    List<String> complianceFlags,
    List<String> safetyIssues,
    double score,
  ) {
    // Check if vitals were properly documented
    if (!task.description.toLowerCase().contains('vitals') && 
        !task.description.toLowerCase().contains('blood pressure') &&
        !task.description.toLowerCase().contains('temperature')) {
      complianceFlags.add('Task description unclear for vitals task');
      score -= 10;
    }

    return score;
  }

  /// Check general task compliance
  double _checkGeneralCompliance(
    Task task,
    List<String> complianceFlags,
    List<String> safetyIssues,
    double score,
  ) {
    // General compliance checks
    if (task.description.length < 10) {
      complianceFlags.add('Task description too brief');
      score -= 5;
    }

    return score;
  }

  /// Get compliance summary for a caregiver
  Future<Map<String, dynamic>> getCaregiverComplianceSummary(String caregiverId) async {
    try {
      final tasks = await _taskService.getCaregiverTasks(caregiverId);
      final completedTasks = tasks.where((task) => task.status == 'completed').toList();
      
      if (completedTasks.isEmpty) {
        return {
          'totalTasks': 0,
          'compliantTasks': 0,
          'nonCompliantTasks': 0,
          'complianceRate': 0.0,
          'averageComplianceScore': 0.0,
          'topIssues': [],
        };
      }

      final complianceResults = <ComplianceResult>[];
      for (final task in completedTasks) {
        final result = await checkTaskCompliance(task.id);
        complianceResults.add(result);
      }

      // Calculate statistics
      final compliantTasks = complianceResults.where((result) => result.isCompliant).length;
      final nonCompliantTasks = complianceResults.length - compliantTasks;
      final averageComplianceScore = complianceResults.fold(0.0, (sum, result) => sum + result.overallCompliance) / complianceResults.length;

      // Get top issues
      final allIssues = <String>[];
      for (final result in complianceResults) {
        allIssues.addAll(result.complianceFlags);
        allIssues.addAll(result.safetyIssues);
      }

      final issueCounts = <String, int>{};
      for (final issue in allIssues) {
        issueCounts[issue] = (issueCounts[issue] ?? 0) + 1;
      }

      final topIssues = issueCounts.entries
          .map((entry) => '${entry.key} (${entry.value})')
          .take(5)
          .toList();

      return {
        'totalTasks': completedTasks.length,
        'compliantTasks': compliantTasks,
        'nonCompliantTasks': nonCompliantTasks,
        'complianceRate': (compliantTasks / completedTasks.length) * 100,
        'averageComplianceScore': averageComplianceScore,
        'topIssues': topIssues,
      };
    } catch (error) {
      print('Failed to get caregiver compliance summary: $error');
      return {
        'totalTasks': 0,
        'compliantTasks': 0,
        'nonCompliantTasks': 0,
        'complianceRate': 0.0,
        'averageComplianceScore': 0.0,
        'topIssues': [],
      };
    }
  }

  /// Get compliance summary for a client
  Future<Map<String, dynamic>> getClientComplianceSummary(String clientId) async {
    try {
      final tasks = await _taskService.getClientTasks(clientId);
      final completedTasks = tasks.where((task) => task.status == 'completed').toList();
      
      if (completedTasks.isEmpty) {
        return {
          'totalTasks': 0,
          'compliantTasks': 0,
          'nonCompliantTasks': 0,
          'complianceRate': 0.0,
          'averageComplianceScore': 0.0,
          'taskTypeBreakdown': {},
        };
      }

      final complianceResults = <ComplianceResult>[];
      for (final task in completedTasks) {
        final result = await checkTaskCompliance(task.id);
        complianceResults.add(result);
      }

      // Calculate statistics
      final compliantTasks = complianceResults.where((result) => result.isCompliant).length;
      final nonCompliantTasks = complianceResults.length - compliantTasks;
      final averageComplianceScore = complianceResults.fold(0.0, (sum, result) => sum + result.overallCompliance) / complianceResults.length;

      // Breakdown by task type
      final taskTypeBreakdown = <String, Map<String, int>>{};
      for (final task in completedTasks) {
        if (!taskTypeBreakdown.containsKey(task.type)) {
          taskTypeBreakdown[task.type] = {'total': 0, 'compliant': 0, 'nonCompliant': 0};
        }
        
        final result = complianceResults[completedTasks.indexOf(task)];
        taskTypeBreakdown[task.type]!['total'] = (taskTypeBreakdown[task.type]!['total'] ?? 0) + 1;
        
        if (result.isCompliant) {
          taskTypeBreakdown[task.type]!['compliant'] = (taskTypeBreakdown[task.type]!['compliant'] ?? 0) + 1;
        } else {
          taskTypeBreakdown[task.type]!['nonCompliant'] = (taskTypeBreakdown[task.type]!['nonCompliant'] ?? 0) + 1;
        }
      }

      return {
        'totalTasks': completedTasks.length,
        'compliantTasks': compliantTasks,
        'nonCompliantTasks': nonCompliantTasks,
        'complianceRate': (compliantTasks / completedTasks.length) * 100,
        'averageComplianceScore': averageComplianceScore,
        'taskTypeBreakdown': taskTypeBreakdown,
      };
    } catch (error) {
      print('Failed to get client compliance summary: $error');
      return {
        'totalTasks': 0,
        'compliantTasks': 0,
        'nonCompliantTasks': 0,
        'complianceRate': 0.0,
        'averageComplianceScore': 0.0,
        'taskTypeBreakdown': {},
      };
    }
  }

  /// Generate compliance report
  Future<Map<String, dynamic>> generateComplianceReport({
    DateTime? startDate,
    DateTime? endDate,
    String? caregiverId,
    String? clientId,
  }) async {
    try {
      // Get tasks based on filters
      List<Task> tasks;
      if (caregiverId != null) {
        tasks = await _taskService.getCaregiverTasks(caregiverId);
      } else if (clientId != null) {
        tasks = await _taskService.getClientTasks(clientId);
      } else {
        tasks = await _taskService.getAllTasks();
      }

      // Filter by date range
      if (startDate != null) {
        tasks = tasks.where((task) => task.createdAt.isAfter(startDate)).toList();
      }
      if (endDate != null) {
        tasks = tasks.where((task) => task.createdAt.isBefore(endDate)).toList();
      }

      final completedTasks = tasks.where((task) => task.status == 'completed').toList();
      
      if (completedTasks.isEmpty) {
        return {
          'period': '${startDate?.toIso8601String() ?? 'N/A'} to ${endDate?.toIso8601String() ?? 'N/A'}',
          'totalTasks': 0,
          'compliantTasks': 0,
          'nonCompliantTasks': 0,
          'complianceRate': 0.0,
          'averageComplianceScore': 0.0,
          'summary': 'No completed tasks in the specified period',
        };
      }

      // Analyze compliance
      final complianceResults = <ComplianceResult>[];
      for (final task in completedTasks) {
        final result = await checkTaskCompliance(task.id);
        complianceResults.add(result);
      }

      final compliantTasks = complianceResults.where((result) => result.isCompliant).length;
      final nonCompliantTasks = complianceResults.length - compliantTasks;
      final averageComplianceScore = complianceResults.fold(0.0, (sum, result) => sum + result.overallCompliance) / complianceResults.length;

      // Generate summary
      String summary;
      if (averageComplianceScore >= 90) {
        summary = 'Excellent compliance rate. Continue maintaining high standards.';
      } else if (averageComplianceScore >= 75) {
        summary = 'Good compliance rate. Some areas for improvement identified.';
      } else if (averageComplianceScore >= 60) {
        summary = 'Moderate compliance rate. Significant improvement needed.';
      } else {
        summary = 'Poor compliance rate. Immediate attention required.';
      }

      return {
        'period': '${startDate?.toIso8601String() ?? 'N/A'} to ${endDate?.toIso8601String() ?? 'N/A'}',
        'totalTasks': completedTasks.length,
        'compliantTasks': compliantTasks,
        'nonCompliantTasks': nonCompliantTasks,
        'complianceRate': (compliantTasks / completedTasks.length) * 100,
        'averageComplianceScore': averageComplianceScore,
        'summary': summary,
      };
    } catch (error) {
      print('Failed to generate compliance report: $error');
      return {
        'period': '${startDate?.toIso8601String() ?? 'N/A'} to ${endDate?.toIso8601String() ?? 'N/A'}',
        'totalTasks': 0,
        'compliantTasks': 0,
        'nonCompliantTasks': 0,
        'complianceRate': 0.0,
        'averageComplianceScore': 0.0,
        'summary': 'Report generation failed',
      };
    }
  }
}