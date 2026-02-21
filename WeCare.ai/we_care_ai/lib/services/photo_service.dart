import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:we_care_ai/models/photo.dart';
import 'package:we_care_ai/models/ai_analysis_result.dart';
import 'package:we_care_ai/services/auth_service.dart';
import 'package:we_care_ai/services/location_service.dart';
import 'package:we_care_ai/services/task_service.dart';
import 'package:we_care_ai/services/ai_photo_service.dart';

class PhotoService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final AuthService _authService;
  final LocationService _locationService;
  final TaskService _taskService;
  final AIPhotoService _aiPhotoService;

  PhotoService({
    required AuthService authService,
    required LocationService locationService,
    required TaskService taskService,
    required AIPhotoService aiPhotoService,
  })  : _authService = authService,
        _locationService = locationService,
        _taskService = taskService,
        _aiPhotoService = aiPhotoService;

  /// Upload photo with AI analysis
  Future<Photo> uploadPhoto({
    required File imageFile,
    required String taskId,
    required String clientId,
    String? description,
    String? taskType,
  }) async {
    try {
      // Get current user
      final user = _authService.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      // Get current location
      final location = await _locationService.getCurrentLocation();

      // Generate unique filename
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'photos/${user.uid}/$taskId/$timestamp.jpg';

      // Upload to Firebase Storage
      final ref = _storage.ref().child(fileName);
      final uploadTask = ref.putFile(imageFile);

      // Wait for upload completion
      final snapshot = await uploadTask.whenComplete(() => null);
      final downloadUrl = await snapshot.ref.getDownloadURL();

      // Perform AI analysis
      PhotoAnalysisResult? aiAnalysis;
      CaregiverFeedback? aiFeedback;
      
      try {
        // Create a temporary task object for AI analysis
        final tempTask = Task(
          id: taskId,
          title: 'Photo Analysis',
          description: description ?? '',
          type: taskType ?? 'general',
          priority: 'medium',
          assignedTo: user.uid,
          clientId: clientId,
          status: 'completed',
          createdAt: DateTime.now(),
          completedAt: DateTime.now(),
        );

        aiAnalysis = await _aiPhotoService.analyzePhoto(imageFile, tempTask);
        aiFeedback = _aiPhotoService.getCaregiverFeedback(aiAnalysis);
      } catch (error) {
        print('AI Analysis failed: $error');
        // Continue without AI analysis if it fails
      }

      // Create photo metadata
      final photo = Photo(
        id: snapshot.ref.name,
        url: downloadUrl,
        taskId: taskId,
        clientId: clientId,
        caregiverId: user.uid,
        description: description,
        location: location,
        timestamp: DateTime.now(),
        aiAnalysis: aiAnalysis,
        aiFeedback: aiFeedback,
      );

      // Store photo metadata in Firestore via TaskService
      await _taskService.addPhotoToTask(taskId, photo);

      return photo;
    } catch (error) {
      print('Photo upload failed: $error');
      rethrow;
    }
  }

  /// Get photos for a specific task
  Future<List<Photo>> getTaskPhotos(String taskId) async {
    try {
      return await _taskService.getTaskPhotos(taskId);
    } catch (error) {
      print('Failed to get task photos: $error');
      return [];
    }
  }

  /// Get photos for a specific client
  Future<List<Photo>> getClientPhotos(String clientId) async {
    try {
      return await _taskService.getClientPhotos(clientId);
    } catch (error) {
      print('Failed to get client photos: $error');
      return [];
    }
  }

  /// Delete photo
  Future<void> deletePhoto(String photoId, String taskId) async {
    try {
      // Delete from storage
      final ref = _storage.ref().child('photos/$photoId');
      await ref.delete();

      // Remove from Firestore
      await _taskService.removePhotoFromTask(taskId, photoId);
    } catch (error) {
      print('Failed to delete photo: $error');
      rethrow;
    }
  }

  /// Get photo statistics for dashboard
  Future<Map<String, dynamic>> getPhotoStatistics() async {
    try {
      final stats = await _taskService.getPhotoStatistics();
      return stats;
    } catch (error) {
      print('Failed to get photo statistics: $error');
      return {};
    }
  }

  /// Download photo for offline viewing
  Future<File> downloadPhoto(String photoUrl, String localPath) async {
    try {
      final ref = _storage.refFromURL(photoUrl);
      final file = File(localPath);
      await ref.writeToFile(file);
      return file;
    } catch (error) {
      print('Failed to download photo: $error');
      rethrow;
    }
  }

  /// Batch upload multiple photos
  Future<List<Photo>> uploadMultiplePhotos({
    required List<File> imageFiles,
    required String taskId,
    required String clientId,
    String? description,
    String? taskType,
  }) async {
    final photos = <Photo>[];
    
    for (final imageFile in imageFiles) {
      try {
        final photo = await uploadPhoto(
          imageFile: imageFile,
          taskId: taskId,
          clientId: clientId,
          description: description,
          taskType: taskType,
        );
        photos.add(photo);
      } catch (error) {
        print('Failed to upload photo: $error');
        // Continue with other photos
      }
    }

    return photos;
  }

  /// Get AI analysis summary for dashboard
  Future<AIAnalysisSummary> getAIAnalysisSummary() async {
    try {
      final photos = await _taskService.getAllPhotos();
      final analysisResults = photos
          .where((photo) => photo.aiAnalysis != null)
          .map((photo) => photo.aiAnalysis!)
          .toList();

      if (analysisResults.isEmpty) {
        return AIAnalysisSummary(
          totalPhotosAnalyzed: 0,
          averageQualityScore: 0,
          averageComplianceScore: 0,
          complianceIssuesCount: 0,
          safetyIssuesCount: 0,
          taskTypeCompliance: {},
          topComplianceIssues: [],
          topSafetyConcerns: [],
        );
      }

      // Calculate statistics
      final totalPhotosAnalyzed = analysisResults.length;
      final averageQualityScore = analysisResults.fold(0.0, (sum, result) => sum + result.qualityScore) / totalPhotosAnalyzed;
      final averageComplianceScore = analysisResults.fold(0.0, (sum, result) => sum + result.overallCompliance) / totalPhotosAnalyzed;
      
      final complianceIssuesCount = analysisResults.where((result) => result.hasComplianceIssues).length;
      final safetyIssuesCount = analysisResults.where((result) => result.hasSafetyIssues).length;

      // Group by task type
      final taskTypeCompliance = <String, int>{};
      final complianceIssues = <String>[];
      final safetyConcerns = <String>[];

      for (final result in analysisResults) {
        // This would need to be enhanced to track task types
        // For now, we'll use a simplified approach
      }

      return AIAnalysisSummary(
        totalPhotosAnalyzed: totalPhotosAnalyzed,
        averageQualityScore: averageQualityScore,
        averageComplianceScore: averageComplianceScore,
        complianceIssuesCount: complianceIssuesCount,
        safetyIssuesCount: safetyIssuesCount,
        taskTypeCompliance: taskTypeCompliance,
        topComplianceIssues: complianceIssues,
        topSafetyConcerns: safetyConcerns,
      );
    } catch (error) {
      print('Failed to get AI analysis summary: $error');
      return AIAnalysisSummary(
        totalPhotosAnalyzed: 0,
        averageQualityScore: 0,
        averageComplianceScore: 0,
        complianceIssuesCount: 0,
        safetyIssuesCount: 0,
        taskTypeCompliance: {},
        topComplianceIssues: [],
        topSafetyConcerns: [],
      );
    }
  }
}