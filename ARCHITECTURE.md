# WeCare.ai Architecture Documentation

## Overview

WeCare.ai is a multi-tenant SaaS platform designed for caregiver company management. This document outlines the technical architecture, data models, and system design principles.

## System Architecture

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        Client Layer                             │
├─────────────────────────────────────────────────────────────────┤
│  Caregiver Mobile App (Flutter)  │  Manager Web Dashboard (Future)│
├─────────────────────────────────────────────────────────────────┤
│                        API Gateway                              │
│                    (Firebase Authentication)                    │
├─────────────────────────────────────────────────────────────────┤
│                    Application Layer                            │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐   │
│  │  Auth Service   │  │  Task Service   │  │  Image Service  │   │
│  └─────────────────┘  └─────────────────┘  └─────────────────┘   │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐   │
│  │  Location Svc   │  │  Analytics Svc  │  │  Notification  │   │
│  └─────────────────┘  └─────────────────┘  └─────────────────┘   │
├─────────────────────────────────────────────────────────────────┤
│                      Data Layer                                 │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐   │
│  │   Firestore     │  │   Cloud Storage │  │   Cloud Functions│   │
│  │   (Multi-tenant)│  │   (Images)      │  │   (Business Logic)│   │
│  └─────────────────┘  └─────────────────┘  └─────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
```

## Data Models

### User Model
```dart
class User {
  String id;
  String email;
  String name;
  String companyId;
  UserRole role; // Caregiver, Manager, Admin
  DateTime createdAt;
  DateTime updatedAt;
  bool isActive;
}
```

### Company Model
```dart
class Company {
  String id;
  String name;
  String logoUrl;
  String primaryColor;
  String secondaryColor;
  SubscriptionPlan plan;
  DateTime createdAt;
  int maxCaregivers;
  int currentCaregivers;
  BillingInfo billingInfo;
}
```

### Caregiver Model
```dart
class Caregiver extends User {
  String phoneNumber;
  String address;
  DateTime dateOfBirth;
  String emergencyContact;
  String certifications;
  List<String> assignedClients;
  WorkSchedule schedule;
  List<String> completedTasks;
}
```

### Client Model
```dart
class Client {
  String id;
  String companyId;
  String name;
  DateTime dateOfBirth;
  String address;
  String emergencyContact;
  String medicalConditions;
  String medications;
  String dietaryRestrictions;
  List<String> assignedCaregivers;
  DateTime createdAt;
  ClientStatus status; // Active, Inactive, Discharged
}
```

### Task Model
```dart
class Task {
  String id;
  String companyId;
  String clientId;
  String title;
  String description;
  TaskType type; // Medication, Meal, Hygiene, etc.
  TaskPriority priority;
  DateTime scheduledTime;
  DateTime? completedTime;
  String? completedBy;
  TaskStatus status; // Pending, InProgress, Completed, Missed
  List<String> requiredPhotos; // Photo types needed for verification
  String? notes;
  bool requiresSignature;
}
```

### Service Record Model
```dart
class ServiceRecord {
  String id;
  String taskId;
  String caregiverId;
  String clientId;
  DateTime startTime;
  DateTime endTime;
  List<String> photoUrls;
  Map<String, dynamic> imageAnalysisResults;
  String? locationData;
  String? notes;
  bool verified;
  DateTime createdAt;
}
```

## Multi-Tenant Data Isolation

### Firestore Security Rules Structure

```javascript
// Multi-tenant security rules
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Users collection - tenant isolation
    match /users/{userId} {
      allow read, write: if request.auth != null && 
                          request.auth.uid == userId &&
                          isUserInCompany(userId, request.auth.token.company_id);
    }
    
    // Companies collection - admin only
    match /companies/{companyId} {
      allow read: if request.auth != null && 
                     request.auth.token.role == 'admin';
      allow write: if false; // Only system can modify
    }
    
    // Tasks collection - tenant isolation
    match /tasks/{taskId} {
      allow read, write: if request.auth != null && 
                          isUserInCompany(request.auth.uid, request.auth.token.company_id) &&
                          hasTaskAccess(request.auth.uid, taskId);
    }
    
    // Service records - tenant isolation
    match /service_records/{recordId} {
      allow read, write: if request.auth != null && 
                          isUserInCompany(request.auth.uid, request.auth.token.company_id) &&
                          hasRecordAccess(request.auth.uid, recordId);
    }
  }
}
```

### Data Access Patterns

1. **Tenant Isolation**: All queries include `companyId` filter
2. **Role-Based Access**: Different permissions for caregivers vs managers
3. **Audit Trail**: All data changes are logged with user and timestamp
4. **Soft Deletes**: Records are marked as deleted rather than removed

## Authentication & Authorization

### Multi-Tenant Authentication Flow

1. **User Registration**: Company admin creates user accounts
2. **Tenant Assignment**: Users are assigned to specific companies
3. **Role Assignment**: Users get specific roles (Caregiver, Manager)
4. **Token Generation**: Firebase tokens include company_id and role
5. **Access Control**: All API calls validated against tenant and role

### Security Implementation

```dart
class MultiTenantAuthService {
  Future<User> signIn(String email, String password) async {
    // 1. Authenticate with Firebase
    final userCredential = await FirebaseAuth.instance
        .signInWithEmailAndPassword(email: email, password: password);
    
    // 2. Get user's company information
    final userData = await _firestore
        .collection('users')
        .doc(userCredential.user!.uid)
        .get();
    
    final companyData = await _firestore
        .collection('companies')
        .doc(userData['companyId'])
        .get();
    
    // 3. Create custom token with tenant info
    final customToken = await _createCustomToken(
      userCredential.user!.uid,
      userData['companyId'],
      userData['role'],
      companyData['plan']
    );
    
    return User.fromMap(userData.data()!);
  }
}
```

## Image Processing Architecture

### On-Device Processing

```dart
class ImageRecognitionService {
  Future<ImageAnalysisResult> analyzeMedicationImage(File image) async {
    // 1. Preprocess image (resize, normalize)
    final processedImage = await _preprocessImage(image);
    
    // 2. Run ML model for medication detection
    final modelResult = await _runMedicationModel(processedImage);
    
    // 3. Extract medication information
    final medicationInfo = _extractMedicationInfo(modelResult);
    
    // 4. Validate against client's medication list
    final validation = await _validateMedication(medicationInfo);
    
    return ImageAnalysisResult(
      success: validation.isValid,
      medicationName: medicationInfo.name,
      dosage: medicationInfo.dosage,
      confidence: modelResult.confidence,
      errors: validation.errors
    );
  }
}
```

### Cloud Processing Pipeline

```
Image Upload → Cloud Storage → Cloud Function → ML API → Database
     ↓              ↓              ↓              ↓         ↓
  Caregiver    Temporary    Image Analysis   Validation  Service
   App         Storage      & Recognition    & Storage   Record
```

## Real-Time Features

### Task Status Updates

```dart
class TaskService {
  Stream<List<Task>> getTasksForCaregiver(String caregiverId) {
    return _firestore
        .collection('tasks')
        .where('assignedTo', arrayContains: caregiverId)
        .where('status', whereIn: ['Pending', 'InProgress'])
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Task.fromMap(doc.data()))
            .toList());
  }
  
  Future<void> updateTaskStatus(String taskId, TaskStatus status) async {
    await _firestore.collection('tasks').doc(taskId).update({
      'status': status.toString(),
      'completedTime': status == TaskStatus.Completed ? FieldValue.serverTimestamp() : null,
      'completedBy': status == TaskStatus.Completed ? FirebaseAuth.instance.currentUser!.uid : null
    });
    
    // Send notification to manager
    await _notificationService.sendTaskUpdateNotification(taskId, status);
  }
}
```

## Performance Considerations

### Database Optimization

1. **Indexing**: Strategic indexes on frequently queried fields
2. **Pagination**: Cursor-based pagination for large datasets
3. **Caching**: Local caching for frequently accessed data
4. **Batch Operations**: Bulk operations for efficiency

### Mobile App Optimization

1. **Image Compression**: Optimize images before upload
2. **Offline Support**: Local storage for offline functionality
3. **Background Sync**: Automatic sync when connection restored
4. **Memory Management**: Efficient image processing and caching

## Scalability Design

### Horizontal Scaling

1. **Firestore**: Automatic scaling with collection sharding
2. **Cloud Functions**: Automatic scaling based on demand
3. **Cloud Storage**: Global CDN for image delivery
4. **Load Balancing**: Automatic load distribution

### Tenant Scaling Strategy

1. **Small Tenants**: Shared resources with resource limits
2. **Medium Tenants**: Dedicated resources with monitoring
3. **Large Tenants**: Dedicated infrastructure with SLA

## Security Measures

### Data Protection

1. **Encryption**: AES-256 encryption for sensitive data
2. **Access Control**: Role-based access with least privilege
3. **Audit Logs**: Complete audit trail for compliance
4. **Data Backup**: Automated backups with encryption

### Compliance

1. **HIPAA**: Healthcare data protection compliance
2. **GDPR**: Data protection for EU users
3. **SOC 2**: Security controls and procedures
4. **Regular Audits**: Security assessments and penetration testing

## Deployment Strategy

### Development Environment

- Local development with Firebase Emulator Suite
- Feature branches with automated testing
- Continuous integration with GitHub Actions

### Staging Environment

- Mirror of production for testing
- Automated deployment from main branch
- Integration testing and performance validation

### Production Environment

- Multi-region deployment for high availability
- Blue-green deployment strategy
- Monitoring and alerting with comprehensive metrics

This architecture provides a solid foundation for a scalable, secure, and maintainable SaaS platform that can grow with your business needs.