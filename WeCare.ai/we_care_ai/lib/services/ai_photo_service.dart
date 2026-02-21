import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:we_care_ai/models/ai_analysis_result.dart';
import 'package:we_care_ai/models/task.dart';

class AIPhotoService {
  final String _googleVisionApiKey;
  final String _googleVisionApiUrl = 
    'https://vision.googleapis.com/v1/images:annotate?key=';

  AIPhotoService(this._googleVisionApiKey);

  /// Analyze a photo using Google Cloud Vision API
  Future<PhotoAnalysisResult> analyzePhoto(File photo, Task task) async {
    try {
      // Convert photo to base64
      final bytes = await photo.readAsBytes();
      final base64Image = base64Encode(bytes);

      // Prepare API request
      final requestBody = {
        'requests': [
          {
            'image': {
              'content': base64Image,
            },
            'features': [
              {'type': 'LABEL_DETECTION', 'maxResults': 10},
              {'type': 'FACE_DETECTION', 'maxResults': 5},
              {'type': 'TEXT_DETECTION', 'maxResults': 5},
              {'type': 'SAFE_SEARCH_DETECTION'},
              {'type': 'IMAGE_PROPERTIES'},
            ],
          }
        ]
      };

      // Make API request
      final response = await http.post(
        Uri.parse('$_googleVisionApiUrl$_googleVisionApiKey'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        return _parseAnalysisResponse(jsonResponse, task);
      } else {
        throw Exception('Failed to analyze photo: ${response.statusCode}');
      }
    } catch (error) {
      print('AI Photo Analysis Error: $error');
      return PhotoAnalysisResult(
        qualityScore: 0,
        detectedObjects: [],
        facesDetected: 0,
        textExtracted: '',
        complianceFlags: [],
        safetyIssues: [],
        analysisError: error.toString(),
      );
    }
  }

  /// Parse Google Vision API response
  PhotoAnalysisResult _parseAnalysisResponse(Map<String, dynamic> response, Task task) {
    final responses = response['responses']?.first ?? {};
    
    // Extract labels (objects)
    final labels = responses['labelAnnotations']?.map<DetectedObject>((label) {
      return DetectedObject(
        description: label['description'],
        score: label['score'],
        confidence: label['confidence'],
      );
    }).toList() ?? [];

    // Extract faces
    final faces = responses['faceAnnotations']?.length ?? 0;

    // Extract text
    final textAnnotations = responses['textAnnotations'];
    final extractedText = textAnnotations?.isNotEmpty == true 
        ? textAnnotations[0]['description'] 
        : '';

    // Extract image properties (quality assessment)
    final imageProperties = responses['imagePropertiesAnnotation'];
    final dominantColors = imageProperties?['dominantColors']?['colors'] ?? [];
    
    // Extract safe search results
    final safeSearch = responses['safeSearchAnnotation'] ?? {};
    final safeSearchResults = SafeSearchResults(
      adult: safeSearch['adult'] ?? 'UNKNOWN',
      spoof: safeSearch['spoof'] ?? 'UNKNOWN',
      medical: safeSearch['medical'] ?? 'UNKNOWN',
      violence: safeSearch['violence'] ?? 'UNKNOWN',
      racy: safeSearch['racy'] ?? 'UNKNOWN',
    );

    // Analyze compliance based on task type
    final complianceResult = _analyzeCompliance(labels, faces, extractedText, task, safeSearchResults);

    // Calculate quality score
    final qualityScore = _calculateQualityScore(imageProperties, safeSearchResults);

    return PhotoAnalysisResult(
      qualityScore: qualityScore,
      detectedObjects: labels,
      facesDetected: faces,
      textExtracted: extractedText,
      complianceFlags: complianceResult.complianceFlags,
      safetyIssues: complianceResult.safetyIssues,
      overallCompliance: complianceResult.overallCompliance,
      analysisError: null,
    );
  }

  /// Calculate image quality score
  double _calculateQualityScore(Map<String, dynamic>? imageProperties, SafeSearchResults safeSearch) {
    double score = 100.0;

    // Check image properties
    if (imageProperties != null) {
      final colors = imageProperties['dominantColors']?['colors'] ?? [];
      if (colors.isEmpty) {
        score -= 20; // Poor color quality
      }

      // Check for appropriate content
      if (safeSearch.adult == 'LIKELY' || safeSearch.adult == 'VERY_LIKELY') {
        score -= 50; // Inappropriate content
      }
      if (safeSearch.medical == 'LIKELY' || safeSearch.medical == 'VERY_LIKELY') {
        score -= 10; // Medical content (may be appropriate but flagged)
      }
    }

    return score.clamp(0, 100);
  }

  /// Analyze compliance based on task type and detected content
  ComplianceResult _analyzeCompliance(
    List<DetectedObject> labels,
    int facesDetected,
    String extractedText,
    Task task,
    SafeSearchResults safeSearch,
  ) {
    final complianceFlags = <String>[];
    final safetyIssues = <String>[];
    double complianceScore = 100.0;

    // Task-specific compliance checks
    switch (task.type) {
      case 'medication':
        complianceScore = _checkMedicationCompliance(labels, extractedText, complianceFlags, safetyIssues);
        break;
      case 'hygiene':
        complianceScore = _checkHygieneCompliance(labels, complianceFlags, safetyIssues);
        break;
      case 'meal':
        complianceScore = _checkMealCompliance(labels, complianceFlags, safetyIssues);
        break;
      case 'exercise':
        complianceScore = _checkExerciseCompliance(labels, complianceFlags, safetyIssues);
        break;
      default:
        complianceScore = _checkGeneralCompliance(labels, facesDetected, complianceFlags, safetyIssues);
    }

    // Safety checks
    _checkSafetyIssues(labels, safeSearch, safetyIssues);

    return ComplianceResult(
      complianceFlags: complianceFlags,
      safetyIssues: safetyIssues,
      overallCompliance: complianceScore.clamp(0, 100),
    );
  }

  /// Check medication task compliance
  double _checkMedicationCompliance(
    List<DetectedObject> labels,
    String extractedText,
    List<String> complianceFlags,
    List<String> safetyIssues,
  ) {
    double score = 100.0;

    // Check for medication-related objects
    final medicationKeywords = ['pill', 'tablet', 'medicine', 'medication', 'prescription', 'bottle', 'capsule'];
    final hasMedication = labels.any((label) => 
      medicationKeywords.any((keyword) => 
        label.description.toLowerCase().contains(keyword)
      )
    );

    if (!hasMedication) {
      complianceFlags.add('No medication detected in photo');
      score -= 30;
    }

    // Check for proper handling
    final handlingKeywords = ['hand', 'glove', 'gloves'];
    final hasProperHandling = labels.any((label) => 
      handlingKeywords.any((keyword) => 
        label.description.toLowerCase().contains(keyword)
      )
    );

    if (!hasProperHandling) {
      complianceFlags.add('No evidence of proper handling (gloves/hands)');
      score -= 20;
    }

    // Check for client presence
    if (extractedText.isNotEmpty) {
      // Text might contain client information or instructions
      score += 5;
    }

    return score;
  }

  /// Check hygiene task compliance
  double _checkHygieneCompliance(
    List<DetectedObject> labels,
    List<String> complianceFlags,
    List<String> safetyIssues,
  ) {
    double score = 100.0;

    // Check for hygiene-related objects
    final hygieneKeywords = ['soap', 'water', 'towel', 'clean', 'sanitizer', 'wipe', 'cloth'];
    final hasHygieneItems = labels.any((label) => 
      hygieneKeywords.any((keyword) => 
        label.description.toLowerCase().contains(keyword)
      )
    );

    if (!hasHygieneItems) {
      complianceFlags.add('No hygiene items detected');
      score -= 25;
    }

    // Check for cleanliness indicators
    final cleanlinessKeywords = ['clean', 'fresh', 'tidy'];
    final isClean = labels.any((label) => 
      cleanlinessKeywords.any((keyword) => 
        label.description.toLowerCase().contains(keyword)
      )
    );

    if (!isClean) {
      complianceFlags.add('No evidence of cleanliness');
      score -= 15;
    }

    return score;
  }

  /// Check meal task compliance
  double _checkMealCompliance(
    List<DetectedObject> labels,
    List<String> complianceFlags,
    List<String> safetyIssues,
  ) {
    double score = 100.0;

    // Check for food-related objects
    final foodKeywords = ['food', 'meal', 'plate', 'bowl', 'cup', 'glass', 'spoon', 'fork', 'eating'];
    final hasFood = labels.any((label) => 
      foodKeywords.any((keyword) => 
        label.description.toLowerCase().contains(keyword)
      )
    );

    if (!hasFood) {
      complianceFlags.add('No food items detected');
      score -= 30;
    }

    // Check for proper serving
    final servingKeywords = ['plate', 'bowl', 'cup'];
    final hasProperServing = labels.any((label) => 
      servingKeywords.any((keyword) => 
        label.description.toLowerCase().contains(keyword)
      )
    );

    if (!hasProperServing) {
      complianceFlags.add('No proper serving items detected');
      score -= 15;
    }

    return score;
  }

  /// Check exercise task compliance
  double _checkExerciseCompliance(
    List<DetectedObject> labels,
    List<String> complianceFlags,
    List<String> safetyIssues,
  ) {
    double score = 100.0;

    // Check for exercise-related objects
    final exerciseKeywords = ['exercise', 'walk', 'stretch', 'chair', 'walker', 'cane', 'therapy'];
    final hasExercise = labels.any((label) => 
      exerciseKeywords.any((keyword) => 
        label.description.toLowerCase().contains(keyword)
      )
    );

    if (!hasExercise) {
      complianceFlags.add('No exercise activity detected');
      score -= 30;
    }

    // Check for safety equipment
    final safetyKeywords = ['walker', 'cane', 'support', 'balance'];
    final hasSafety = labels.any((label) => 
      safetyKeywords.any((keyword) => 
        label.description.toLowerCase().contains(keyword)
      )
    );

    if (!hasSafety) {
      complianceFlags.add('No safety equipment detected');
      score -= 15;
    }

    return score;
  }

  /// Check general task compliance
  double _checkGeneralCompliance(
    List<DetectedObject> labels,
    int facesDetected,
    List<String> complianceFlags,
    List<String> safetyIssues,
  ) {
    double score = 80.0; // Base score for general tasks

    // Check for human presence
    if (facesDetected == 0) {
      complianceFlags.add('No human faces detected');
      score -= 20;
    } else if (facesDetected > 2) {
      complianceFlags.add('Multiple faces detected (verify appropriate)');
      score -= 5;
    }

    // Check for task-related objects
    if (labels.isEmpty) {
      complianceFlags.add('No objects detected in photo');
      score -= 20;
    }

    return score;
  }

  /// Check for safety issues
  void _checkSafetyIssues(
    List<DetectedObject> labels,
    SafeSearchResults safeSearch,
    List<String> safetyIssues,
  ) {
    // Check for hazardous objects
    final hazardKeywords = ['knife', 'scissors', 'sharp', 'danger', 'hazard'];
    final hasHazards = labels.any((label) => 
      hazardKeywords.any((keyword) => 
        label.description.toLowerCase().contains(keyword)
      )
    );

    if (hasHazards) {
      safetyIssues.add('Hazardous objects detected');
    }

    // Check for inappropriate content
    if (safeSearch.adult == 'LIKELY' || safeSearch.adult == 'VERY_LIKELY') {
      safetyIssues.add('Inappropriate content detected');
    }

    if (safeSearch.violence == 'LIKELY' || safeSearch.violence == 'VERY_LIKELY') {
      safetyIssues.add('Violent content detected');
    }
  }

  /// Get real-time feedback for caregivers
  CaregiverFeedback getCaregiverFeedback(PhotoAnalysisResult result) {
    final feedback = <String>[];
    final suggestions = <String>[];

    // Quality feedback
    if (result.qualityScore < 60) {
      feedback.add('Photo quality is low. Please retake with better lighting and focus.');
      suggestions.add('Ensure good lighting and hold camera steady');
    }

    // Compliance feedback
    if (result.complianceFlags.isNotEmpty) {
      feedback.add('Compliance issues detected: ${result.complianceFlags.join(', ')}');
      suggestions.add('Review care protocols and ensure all requirements are met');
    }

    // Safety feedback
    if (result.safetyIssues.isNotEmpty) {
      feedback.add('Safety concerns: ${result.safetyIssues.join(', ')}');
      suggestions.add('Address safety issues immediately');
    }

    // Positive reinforcement
    if (result.overallCompliance > 80) {
      feedback.add('Excellent compliance! Task completed successfully.');
    } else if (result.overallCompliance > 60) {
      feedback.add('Good effort. Some improvements needed.');
    } else {
      feedback.add('Task needs significant improvement. Please review protocols.');
    }

    return CaregiverFeedback(
      feedback: feedback,
      suggestions: suggestions,
      qualityScore: result.qualityScore,
      complianceScore: result.overallCompliance,
    );
  }
}