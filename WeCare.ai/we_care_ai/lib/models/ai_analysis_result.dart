import 'package:flutter/foundation.dart';

/// Result of AI photo analysis
class PhotoAnalysisResult {
  final double qualityScore;
  final List<DetectedObject> detectedObjects;
  final int facesDetected;
  final String textExtracted;
  final List<String> complianceFlags;
  final List<String> safetyIssues;
  final double overallCompliance;
  final String? analysisError;

  PhotoAnalysisResult({
    required this.qualityScore,
    required this.detectedObjects,
    required this.facesDetected,
    required this.textExtracted,
    required this.complianceFlags,
    required this.safetyIssues,
    required this.overallCompliance,
    this.analysisError,
  });

  bool get hasAnalysisError => analysisError != null && analysisError!.isNotEmpty;
  
  bool get isHighQuality => qualityScore >= 80;
  bool get isGoodQuality => qualityScore >= 60;
  bool get hasComplianceIssues => complianceFlags.isNotEmpty;
  bool get hasSafetyIssues => safetyIssues.isNotEmpty;
  bool get isFullyCompliant => overallCompliance >= 90;
  bool get isPartiallyCompliant => overallCompliance >= 60 && overallCompliance < 90;

  Map<String, dynamic> toJson() {
    return {
      'qualityScore': qualityScore,
      'detectedObjects': detectedObjects.map((obj) => obj.toJson()).toList(),
      'facesDetected': facesDetected,
      'textExtracted': textExtracted,
      'complianceFlags': complianceFlags,
      'safetyIssues': safetyIssues,
      'overallCompliance': overallCompliance,
      'analysisError': analysisError,
    };
  }

  factory PhotoAnalysisResult.fromJson(Map<String, dynamic> json) {
    return PhotoAnalysisResult(
      qualityScore: json['qualityScore'] ?? 0.0,
      detectedObjects: (json['detectedObjects'] as List?)
              ?.map((obj) => DetectedObject.fromJson(obj))
              .toList() ??
          [],
      facesDetected: json['facesDetected'] ?? 0,
      textExtracted: json['textExtracted'] ?? '',
      complianceFlags: List<String>.from(json['complianceFlags'] ?? []),
      safetyIssues: List<String>.from(json['safetyIssues'] ?? []),
      overallCompliance: json['overallCompliance'] ?? 0.0,
      analysisError: json['analysisError'],
    );
  }
}

/// Detected object from image analysis
class DetectedObject {
  final String description;
  final double score;
  final double confidence;

  DetectedObject({
    required this.description,
    required this.score,
    required this.confidence,
  });

  bool get isHighConfidence => confidence >= 0.8;
  bool get isMediumConfidence => confidence >= 0.5 && confidence < 0.8;
  bool get isLowConfidence => confidence < 0.5;

  Map<String, dynamic> toJson() {
    return {
      'description': description,
      'score': score,
      'confidence': confidence,
    };
  }

  factory DetectedObject.fromJson(Map<String, dynamic> json) {
    return DetectedObject(
      description: json['description'] ?? '',
      score: json['score'] ?? 0.0,
      confidence: json['confidence'] ?? 0.0,
    );
  }
}

/// Safe search results from image analysis
class SafeSearchResults {
  final String adult;
  final String spoof;
  final String medical;
  final String violence;
  final String racy;

  SafeSearchResults({
    required this.adult,
    required this.spoof,
    required this.medical,
    required this.violence,
    required this.racy,
  });

  bool get isAdultContent => adult == 'LIKELY' || adult == 'VERY_LIKELY';
  bool get isViolentContent => violence == 'LIKELY' || violence == 'VERY_LIKELY';
  bool get isMedicalContent => medical == 'LIKELY' || medical == 'VERY_LIKELY';
  bool get isRacyContent => racy == 'LIKELY' || racy == 'VERY_LIKELY';
  bool get isSpoofContent => spoof == 'LIKELY' || spoof == 'VERY_LIKELY';

  bool get isSafe => !isAdultContent && !isViolentContent && !isRacyContent;

  Map<String, dynamic> toJson() {
    return {
      'adult': adult,
      'spoof': spoof,
      'medical': medical,
      'violence': violence,
      'racy': racy,
    };
  }

  factory SafeSearchResults.fromJson(Map<String, dynamic> json) {
    return SafeSearchResults(
      adult: json['adult'] ?? 'UNKNOWN',
      spoof: json['spoof'] ?? 'UNKNOWN',
      medical: json['medical'] ?? 'UNKNOWN',
      violence: json['violence'] ?? 'UNKNOWN',
      racy: json['racy'] ?? 'UNKNOWN',
    );
  }
}

/// Compliance analysis result
class ComplianceResult {
  final List<String> complianceFlags;
  final List<String> safetyIssues;
  final double overallCompliance;

  ComplianceResult({
    required this.complianceFlags,
    required this.safetyIssues,
    required this.overallCompliance,
  });

  bool get hasIssues => complianceFlags.isNotEmpty || safetyIssues.isNotEmpty;
  bool get isCompliant => overallCompliance >= 80;
  bool get needsImprovement => overallCompliance >= 60 && overallCompliance < 80;
  bool get needsMajorImprovement => overallCompliance < 60;

  Map<String, dynamic> toJson() {
    return {
      'complianceFlags': complianceFlags,
      'safetyIssues': safetyIssues,
      'overallCompliance': overallCompliance,
    };
  }

  factory ComplianceResult.fromJson(Map<String, dynamic> json) {
    return ComplianceResult(
      complianceFlags: List<String>.from(json['complianceFlags'] ?? []),
      safetyIssues: List<String>.from(json['safetyIssues'] ?? []),
      overallCompliance: json['overallCompliance'] ?? 0.0,
    );
  }
}

/// Caregiver feedback based on AI analysis
class CaregiverFeedback {
  final List<String> feedback;
  final List<String> suggestions;
  final double qualityScore;
  final double complianceScore;

  CaregiverFeedback({
    required this.feedback,
    required this.suggestions,
    required this.qualityScore,
    required this.complianceScore,
  });

  bool get hasPositiveFeedback => feedback.any((f) => f.contains('Excellent') || f.contains('Good'));
  bool get hasImprovementNeeded => feedback.any((f) => f.contains('improvement') || f.contains('issues'));
  bool get hasCriticalIssues => feedback.any((f) => f.contains('significant') || f.contains('safety'));

  String get overallFeedback {
    if (complianceScore >= 90) return 'Excellent';
    if (complianceScore >= 70) return 'Good';
    if (complianceScore >= 50) return 'Needs Improvement';
    return 'Poor';
  }

  Map<String, dynamic> toJson() {
    return {
      'feedback': feedback,
      'suggestions': suggestions,
      'qualityScore': qualityScore,
      'complianceScore': complianceScore,
    };
  }

  factory CaregiverFeedback.fromJson(Map<String, dynamic> json) {
    return CaregiverFeedback(
      feedback: List<String>.from(json['feedback'] ?? []),
      suggestions: List<String>.from(json['suggestions'] ?? []),
      qualityScore: json['qualityScore'] ?? 0.0,
      complianceScore: json['complianceScore'] ?? 0.0,
    );
  }
}

/// AI analysis summary for dashboard
class AIAnalysisSummary {
  final int totalPhotosAnalyzed;
  final double averageQualityScore;
  final double averageComplianceScore;
  final int complianceIssuesCount;
  final int safetyIssuesCount;
  final Map<String, int> taskTypeCompliance;
  final List<String> topComplianceIssues;
  final List<String> topSafetyConcerns;

  AIAnalysisSummary({
    required this.totalPhotosAnalyzed,
    required this.averageQualityScore,
    required this.averageComplianceScore,
    required this.complianceIssuesCount,
    required this.safetyIssuesCount,
    required this.taskTypeCompliance,
    required this.topComplianceIssues,
    required this.topSafetyConcerns,
  });

  double get complianceRate => totalPhotosAnalyzed > 0 
      ? ((totalPhotosAnalyzed - complianceIssuesCount) / totalPhotosAnalyzed) * 100 
      : 0;

  double get safetyRate => totalPhotosAnalyzed > 0 
      ? ((totalPhotosAnalyzed - safetyIssuesCount) / totalPhotosAnalyzed) * 100 
      : 0;

  Map<String, dynamic> toJson() {
    return {
      'totalPhotosAnalyzed': totalPhotosAnalyzed,
      'averageQualityScore': averageQualityScore,
      'averageComplianceScore': averageComplianceScore,
      'complianceIssuesCount': complianceIssuesCount,
      'safetyIssuesCount': safetyIssuesCount,
      'taskTypeCompliance': taskTypeCompliance,
      'topComplianceIssues': topComplianceIssues,
      'topSafetyConcerns': topSafetyConcerns,
    };
  }

  factory AIAnalysisSummary.fromJson(Map<String, dynamic> json) {
    return AIAnalysisSummary(
      totalPhotosAnalyzed: json['totalPhotosAnalyzed'] ?? 0,
      averageQualityScore: json['averageQualityScore'] ?? 0.0,
      averageComplianceScore: json['averageComplianceScore'] ?? 0.0,
      complianceIssuesCount: json['complianceIssuesCount'] ?? 0,
      safetyIssuesCount: json['safetyIssuesCount'] ?? 0,
      taskTypeCompliance: Map<String, int>.from(json['taskTypeCompliance'] ?? {}),
      topComplianceIssues: List<String>.from(json['topComplianceIssues'] ?? []),
      topSafetyConcerns: List<String>.from(json['topSafetyConcerns'] ?? []),
    );
  }
}

/// Real-time analysis result for immediate feedback
class RealTimeAnalysis {
  final bool isProcessing;
  final PhotoAnalysisResult? result;
  final String? errorMessage;
  final DateTime timestamp;

  RealTimeAnalysis({
    required this.isProcessing,
    this.result,
    this.errorMessage,
    required this.timestamp,
  });

  bool get hasResult => result != null;
  bool get hasError => errorMessage != null && errorMessage!.isNotEmpty;
  bool get isComplete => !isProcessing && (hasResult || hasError);

  Map<String, dynamic> toJson() {
    return {
      'isProcessing': isProcessing,
      'result': result?.toJson(),
      'errorMessage': errorMessage,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory RealTimeAnalysis.fromJson(Map<String, dynamic> json) {
    return RealTimeAnalysis(
      isProcessing: json['isProcessing'] ?? false,
      result: json['result'] != null 
          ? PhotoAnalysisResult.fromJson(json['result'])
          : null,
      errorMessage: json['errorMessage'],
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
    );
  }
}