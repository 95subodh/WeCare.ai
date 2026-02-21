import 'package:cloud_firestore/cloud_firestore.dart';

/// Base user model for the multi-tenant system
class User {
  final String id;
  final String email;
  final String name;
  final String companyId;
  final UserRole role;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.companyId,
    required this.role,
    required this.createdAt,
    required this.updatedAt,
    required this.isActive,
  });

  /// Factory constructor to create User from Firestore document
  factory User.fromMap(Map<String, dynamic> map, String id) {
    return User(
      id: id,
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      companyId: map['companyId'] ?? '',
      role: UserRole.values.firstWhere(
        (role) => role.toString() == map['role'],
        orElse: () => UserRole.caregiver,
      ),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
      isActive: map['isActive'] ?? true,
    );
  }

  /// Convert User to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'companyId': companyId,
      'role': role.toString(),
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'isActive': isActive,
    };
  }
}

/// User roles in the system
enum UserRole {
  caregiver,
  manager,
  admin,
}

/// Extension to get string representation of UserRole
extension UserRoleExtension on UserRole {
  String get name {
    switch (this) {
      case UserRole.caregiver:
        return 'Caregiver';
      case UserRole.manager:
        return 'Manager';
      case UserRole.admin:
        return 'Admin';
    }
  }

  String get value {
    return this.toString().split('.').last;
  }
}