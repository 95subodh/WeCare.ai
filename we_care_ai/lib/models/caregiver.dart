import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:we_care_ai/models/user.dart';

/// Caregiver model extending User with caregiver-specific properties
class Caregiver extends User {
  final String? phoneNumber;
  final String? address;
  final DateTime? dateOfBirth;
  final String? emergencyContact;
  final String? certifications;
  final List<String> assignedClients;
  final WorkSchedule? schedule;
  final List<String> completedTasks;
  final DateTime? lastLogin;
  final String? profilePictureUrl;

  Caregiver({
    required String id,
    required String email,
    required String name,
    required String companyId,
    required UserRole role,
    required DateTime createdAt,
    required DateTime updatedAt,
    required bool isActive,
    this.phoneNumber,
    this.address,
    this.dateOfBirth,
    this.emergencyContact,
    this.certifications,
    required this.assignedClients,
    this.schedule,
    required this.completedTasks,
    this.lastLogin,
    this.profilePictureUrl,
  }) : super(
          id: id,
          email: email,
          name: name,
          companyId: companyId,
          role: role,
          createdAt: createdAt,
          updatedAt: updatedAt,
          isActive: isActive,
        );

  /// Factory constructor to create Caregiver from Firestore document
  factory Caregiver.fromMap(Map<String, dynamic> map, String id) {
    return Caregiver(
      id: id,
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      companyId: map['companyId'] ?? '',
      role: UserRole.caregiver, // Caregivers always have caregiver role
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
      isActive: map['isActive'] ?? true,
      phoneNumber: map['phoneNumber'],
      address: map['address'],
      dateOfBirth: map['dateOfBirth'] != null
          ? (map['dateOfBirth'] as Timestamp).toDate()
          : null,
      emergencyContact: map['emergencyContact'],
      certifications: map['certifications'],
      assignedClients: List<String>.from(map['assignedClients'] ?? []),
      schedule: map['schedule'] != null
          ? WorkSchedule.fromMap(map['schedule'])
          : null,
      completedTasks: List<String>.from(map['completedTasks'] ?? []),
      lastLogin: map['lastLogin'] != null
          ? (map['lastLogin'] as Timestamp).toDate()
          : null,
      profilePictureUrl: map['profilePictureUrl'],
    );
  }

  /// Convert Caregiver to Map for Firestore
  @override
  Map<String, dynamic> toMap() {
    return {
      ...super.toMap(),
      'phoneNumber': phoneNumber,
      'address': address,
      'dateOfBirth': dateOfBirth,
      'emergencyContact': emergencyContact,
      'certifications': certifications,
      'assignedClients': assignedClients,
      'schedule': schedule?.toMap(),
      'completedTasks': completedTasks,
      'lastLogin': lastLogin,
      'profilePictureUrl': profilePictureUrl,
    };
  }

  /// Get the number of assigned clients
  int get clientCount => assignedClients.length;

  /// Check if caregiver has any assigned clients
  bool get hasClients => assignedClients.isNotEmpty;

  /// Get formatted phone number
  String get formattedPhone {
    if (phoneNumber == null || phoneNumber!.isEmpty) return 'Not provided';
    return phoneNumber!;
  }

  /// Get formatted emergency contact
  String get formattedEmergencyContact {
    if (emergencyContact == null || emergencyContact!.isEmpty) {
      return 'Not provided';
    }
    return emergencyContact!;
  }

  /// Check if caregiver has required certifications
  bool get hasCertifications {
    return certifications != null && certifications!.isNotEmpty;
  }
}

/// Work schedule model for caregivers
class WorkSchedule {
  final List<WorkDay> workDays;
  final DateTime? startTime;
  final DateTime? endTime;

  WorkSchedule({
    required this.workDays,
    this.startTime,
    this.endTime,
  });

  /// Factory constructor to create WorkSchedule from Map
  factory WorkSchedule.fromMap(Map<String, dynamic> map) {
    return WorkSchedule(
      workDays: (map['workDays'] as List)
          .map((day) => WorkDay.values.firstWhere(
                (d) => d.toString() == day,
                orElse: () => WorkDay.monday,
              ))
          .toList(),
      startTime: map['startTime'] != null
          ? (map['startTime'] as Timestamp).toDate()
          : null,
      endTime: map['endTime'] != null
          ? (map['endTime'] as Timestamp).toDate()
          : null,
    );
  }

  /// Convert WorkSchedule to Map
  Map<String, dynamic> toMap() {
    return {
      'workDays': workDays.map((day) => day.toString()).toList(),
      'startTime': startTime,
      'endTime': endTime,
    };
  }

  /// Check if caregiver is scheduled to work on a specific day
  bool isWorkingOn(DateTime date) {
    final dayOfWeek = date.weekday;
    return workDays.contains(WorkDay.values[dayOfWeek - 1]);
  }

  /// Get working days as string
  String get workingDaysString {
    return workDays.map((day) => day.name).join(', ');
  }
}

/// Work days enum
enum WorkDay {
  monday,
  tuesday,
  wednesday,
  thursday,
  friday,
  saturday,
  sunday,
}

/// Extension to get day name
extension WorkDayExtension on WorkDay {
  String get name {
    switch (this) {
      case WorkDay.monday:
        return 'Monday';
      case WorkDay.tuesday:
        return 'Tuesday';
      case WorkDay.wednesday:
        return 'Wednesday';
      case WorkDay.thursday:
        return 'Thursday';
      case WorkDay.friday:
        return 'Friday';
      case WorkDay.saturday:
        return 'Saturday';
      case WorkDay.sunday:
        return 'Sunday';
    }
  }

  int get value {
    return this.index + 1;
  }
}

/// Caregiver performance metrics
class CaregiverMetrics {
  final String caregiverId;
  final int totalTasks;
  final int completedTasks;
  final int missedTasks;
  final double completionRate;
  final double punctualityRate;
  final DateTime? lastActivity;
  final int totalHoursWorked;

  CaregiverMetrics({
    required this.caregiverId,
    required this.totalTasks,
    required this.completedTasks,
    required this.missedTasks,
    required this.completionRate,
    required this.punctualityRate,
    this.lastActivity,
    required this.totalHoursWorked,
  });

  /// Calculate performance score (0-100)
  int get performanceScore {
    final completionScore = completionRate * 50;
    final punctualityScore = punctualityRate * 50;
    return (completionScore + punctualityScore).round();
  }

  /// Get performance level
  String get performanceLevel {
    final score = performanceScore;
    if (score >= 90) return 'Excellent';
    if (score >= 80) return 'Good';
    if (score >= 70) return 'Average';
    if (score >= 60) return 'Below Average';
    return 'Poor';
  }
}