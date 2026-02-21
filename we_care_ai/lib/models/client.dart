import 'package:cloud_firestore/cloud_firestore.dart';

/// Client model representing elderly care recipients
class Client {
  final String id;
  final String companyId;
  final String name;
  final DateTime dateOfBirth;
  final String address;
  final String emergencyContact;
  final String medicalConditions;
  final String medications;
  final String dietaryRestrictions;
  final List<String> assignedCaregivers;
  final DateTime createdAt;
  final ClientStatus status;
  final String? primaryCaregiverId;
  final String? notes;
  final String? profilePictureUrl;

  Client({
    required this.id,
    required this.companyId,
    required this.name,
    required this.dateOfBirth,
    required this.address,
    required this.emergencyContact,
    required this.medicalConditions,
    required this.medications,
    required this.dietaryRestrictions,
    required this.assignedCaregivers,
    required this.createdAt,
    required this.status,
    this.primaryCaregiverId,
    this.notes,
    this.profilePictureUrl,
  });

  /// Factory constructor to create Client from Firestore document
  factory Client.fromMap(Map<String, dynamic> map, String id) {
    return Client(
      id: id,
      companyId: map['companyId'] ?? '',
      name: map['name'] ?? '',
      dateOfBirth: (map['dateOfBirth'] as Timestamp).toDate(),
      address: map['address'] ?? '',
      emergencyContact: map['emergencyContact'] ?? '',
      medicalConditions: map['medicalConditions'] ?? '',
      medications: map['medications'] ?? '',
      dietaryRestrictions: map['dietaryRestrictions'] ?? '',
      assignedCaregivers: List<String>.from(map['assignedCaregivers'] ?? []),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      status: ClientStatus.values.firstWhere(
        (status) => status.toString() == map['status'],
        orElse: () => ClientStatus.active,
      ),
      primaryCaregiverId: map['primaryCaregiverId'],
      notes: map['notes'],
      profilePictureUrl: map['profilePictureUrl'],
    );
  }

  /// Convert Client to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'companyId': companyId,
      'name': name,
      'dateOfBirth': dateOfBirth,
      'address': address,
      'emergencyContact': emergencyContact,
      'medicalConditions': medicalConditions,
      'medications': medications,
      'dietaryRestrictions': dietaryRestrictions,
      'assignedCaregivers': assignedCaregivers,
      'createdAt': createdAt,
      'status': status.toString(),
      'primaryCaregiverId': primaryCaregiverId,
      'notes': notes,
      'profilePictureUrl': profilePictureUrl,
    };
  }

  /// Get client's age
  int get age {
    final today = DateTime.now();
    final birthDate = dateOfBirth;
    int age = today.year - birthDate.year;
    final monthComparison = today.month - birthDate.month;
    if (monthComparison < 0 ||
        (monthComparison == 0 && today.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  /// Check if client has any assigned caregivers
  bool get hasCaregivers => assignedCaregivers.isNotEmpty;

  /// Get formatted medications list
  String get formattedMedications {
    if (medications.isEmpty) return 'No medications listed';
    return medications;
  }

  /// Get formatted medical conditions
  String get formattedMedicalConditions {
    if (medicalConditions.isEmpty) return 'No medical conditions listed';
    return medicalConditions;
  }

  /// Get formatted dietary restrictions
  String get formattedDietaryRestrictions {
    if (dietaryRestrictions.isEmpty) return 'No dietary restrictions';
    return dietaryRestrictions;
  }

  /// Check if client is currently active
  bool get isActive => status == ClientStatus.active;

  /// Get client's risk level based on medical conditions
  ClientRiskLevel get riskLevel {
    final conditionCount = medicalConditions.split(',').length;
    final medCount = medications.split(',').length;
    
    if (conditionCount > 3 || medCount > 5) {
      return ClientRiskLevel.high;
    } else if (conditionCount > 1 || medCount > 3) {
      return ClientRiskLevel.medium;
    } else {
      return ClientRiskLevel.low;
    }
  }
}

/// Client status enum
enum ClientStatus {
  active,
  inactive,
  discharged,
  pending,
}

/// Extension to get client status display name
extension ClientStatusExtension on ClientStatus {
  String get displayName {
    switch (this) {
      case ClientStatus.active:
        return 'Active';
      case ClientStatus.inactive:
        return 'Inactive';
      case ClientStatus.discharged:
        return 'Discharged';
      case ClientStatus.pending:
        return 'Pending';
    }
  }
}

/// Client risk level enum
enum ClientRiskLevel {
  low,
  medium,
  high,
}

/// Extension to get risk level display name
extension ClientRiskLevelExtension on ClientRiskLevel {
  String get displayName {
    switch (this) {
      case ClientRiskLevel.low:
        return 'Low Risk';
      case ClientRiskLevel.medium:
        return 'Medium Risk';
      case ClientRiskLevel.high:
        return 'High Risk';
    }
  }

  String get colorCode {
    switch (this) {
      case ClientRiskLevel.low:
        return '#4CAF50'; // Green
      case ClientRiskLevel.medium:
        return '#FF9800'; // Orange
      case ClientRiskLevel.high:
        return '#F44336'; // Red
    }
  }
}

/// Client task preferences and routines
class ClientPreferences {
  final String clientId;
  final Map<String, String> dailyRoutines; // e.g., {'morning': '7:00 AM', 'evening': '6:00 PM'}
  final List<String> preferredCaregivers;
  final Map<String, bool> taskPreferences; // e.g., {'medication_reminders': true, 'meal_prep': false}
  final String? specialInstructions;
  final DateTime? lastUpdated;

  ClientPreferences({
    required this.clientId,
    required this.dailyRoutines,
    required this.preferredCaregivers,
    required this.taskPreferences,
    this.specialInstructions,
    this.lastUpdated,
  });

  /// Factory constructor to create ClientPreferences from Map
  factory ClientPreferences.fromMap(Map<String, dynamic> map) {
    return ClientPreferences(
      clientId: map['clientId'] ?? '',
      dailyRoutines: Map<String, String>.from(map['dailyRoutines'] ?? {}),
      preferredCaregivers: List<String>.from(map['preferredCaregivers'] ?? []),
      taskPreferences: Map<String, bool>.from(map['taskPreferences'] ?? {}),
      specialInstructions: map['specialInstructions'],
      lastUpdated: map['lastUpdated'] != null
          ? (map['lastUpdated'] as Timestamp).toDate()
          : null,
    );
  }

  /// Convert ClientPreferences to Map
  Map<String, dynamic> toMap() {
    return {
      'clientId': clientId,
      'dailyRoutines': dailyRoutines,
      'preferredCaregivers': preferredCaregivers,
      'taskPreferences': taskPreferences,
      'specialInstructions': specialInstructions,
      'lastUpdated': lastUpdated,
    };
  }
}

/// Client health metrics and vitals
class ClientVitals {
  final String clientId;
  final DateTime measurementTime;
  final double? bloodPressureSystolic;
  final double? bloodPressureDiastolic;
  final double? heartRate;
  final double? temperature;
  final double? bloodSugar;
  final double? oxygenLevel;
  final String? notes;
  final String? recordedBy;

  ClientVitals({
    required this.clientId,
    required this.measurementTime,
    this.bloodPressureSystolic,
    this.bloodPressureDiastolic,
    this.heartRate,
    this.temperature,
    this.bloodSugar,
    this.oxygenLevel,
    this.notes,
    this.recordedBy,
  });

  /// Factory constructor to create ClientVitals from Map
  factory ClientVitals.fromMap(Map<String, dynamic> map) {
    return ClientVitals(
      clientId: map['clientId'] ?? '',
      measurementTime: (map['measurementTime'] as Timestamp).toDate(),
      bloodPressureSystolic: map['bloodPressureSystolic'],
      bloodPressureDiastolic: map['bloodPressureDiastolic'],
      heartRate: map['heartRate'],
      temperature: map['temperature'],
      bloodSugar: map['bloodSugar'],
      oxygenLevel: map['oxygenLevel'],
      notes: map['notes'],
      recordedBy: map['recordedBy'],
    );
  }

  /// Convert ClientVitals to Map
  Map<String, dynamic> toMap() {
    return {
      'clientId': clientId,
      'measurementTime': measurementTime,
      'bloodPressureSystolic': bloodPressureSystolic,
      'bloodPressureDiastolic': bloodPressureDiastolic,
      'heartRate': heartRate,
      'temperature': temperature,
      'bloodSugar': bloodSugar,
      'oxygenLevel': oxygenLevel,
      'notes': notes,
      'recordedBy': recordedBy,
    };
  }

  /// Get formatted blood pressure reading
  String get formattedBloodPressure {
    if (bloodPressureSystolic != null && bloodPressureDiastolic != null) {
      return '${bloodPressureSystolic!.toInt()}/${bloodPressureDiastolic!.toInt()} mmHg';
    }
    return 'Not recorded';
  }

  /// Check if vitals are within normal ranges
  bool get isVitalsNormal {
    // Basic normal range checks
    final bpNormal = (bloodPressureSystolic ?? 0) < 120 && 
                     (bloodPressureDiastolic ?? 0) < 80;
    final hrNormal = (heartRate ?? 0) >= 60 && (heartRate ?? 0) <= 100;
    final tempNormal = (temperature ?? 0) >= 97.0 && (temperature ?? 0) <= 99.0;
    
    return bpNormal && hrNormal && tempNormal;
  }
}