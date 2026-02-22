import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:we_care_ai/models/user.dart';
import 'package:we_care_ai/models/company.dart';

/// Authentication service for multi-tenant SaaS platform
class AuthService {
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Stream to listen to authentication state changes
  Stream<User?> get user {
    return _auth.authStateChanges().asyncMap(_getUserFromFirebase);
  }

  /// Get current authenticated user
  User? get currentUser {
    final firebaseUser = _auth.currentUser;
    return firebaseUser != null ? User.fromMap({}, firebaseUser.uid) : null;
  }

  /// Sign in with email and password
  Future<User?> signInWithEmailAndPassword(String email, String password) async {
    try {
      final firebase_auth.UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      return await _getUserFromFirebase(userCredential.user);
    } catch (e) {
      print('Sign in error: $e');
      return null;
    }
  }

  /// Register new user (for caregiver companies)
  Future<User?> registerWithEmailAndPassword(
    String email,
    String password,
    String name,
    String companyId,
    UserRole role,
  ) async {
    try {
      final firebase_auth.UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User newUser = User(
        id: userCredential.user!.uid,
        email: email,
        name: name,
        companyId: companyId,
        role: role,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isActive: true,
      );

      // Save user to Firestore
      await _firestore.collection('users').doc(userCredential.user!.uid).set(newUser.toMap());

      return newUser;
    } catch (e) {
      print('Registration error: $e');
      return null;
    }
  }

  /// Sign out user
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      print('Sign out error: $e');
    }
  }

  /// Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      print('Password reset error: $e');
      throw e;
    }
  }

  /// Update user profile
  Future<void> updateUserProfile(String name, String? phoneNumber) async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await user.updateDisplayName(name);
        
        // Update Firestore document
        await _firestore.collection('users').doc(user.uid).update({
          'name': name,
          'phoneNumber': phoneNumber,
          'updatedAt': DateTime.now(),
        });
      }
    } catch (e) {
      print('Update profile error: $e');
      throw e;
    }
  }

  /// Get user from Firebase and Firestore
  Future<User?> _getUserFromFirebase(firebase_auth.User? firebaseUser) async {
    if (firebaseUser == null) return null;

    try {
      final DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .get();

      if (userDoc.exists) {
        return User.fromMap(userDoc.data() as Map<String, dynamic>, userDoc.id);
      }
    } catch (e) {
      print('Error fetching user: $e');
    }

    return null;
  }

  /// Get company information for user
  Future<Company?> getCompanyForUser(String userId) async {
    try {
      final DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(userId)
          .get();

      if (userDoc.exists) {
        final String companyId = userDoc['companyId'];
        final DocumentSnapshot companyDoc = await _firestore
            .collection('companies')
            .doc(companyId)
            .get();

        if (companyDoc.exists) {
          return Company.fromMap(companyDoc.data() as Map<String, dynamic>, companyDoc.id);
        }
      }
    } catch (e) {
      print('Error fetching company: $e');
    }

    return null;
  }

  /// Check if user has access to company resources
  Future<bool> hasCompanyAccess(String userId, String companyId) async {
    try {
      final DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(userId)
          .get();

      if (userDoc.exists) {
        final String userCompanyId = userDoc['companyId'];
        return userCompanyId == companyId;
      }
    } catch (e) {
      print('Error checking company access: $e');
    }

    return false;
  }

  /// Get user role
  UserRole getUserRole(String userId) {
    // This would typically be cached or retrieved from user data
    // For now, return a default role
    return UserRole.caregiver;
  }

  /// Check if user is manager or admin
  bool isManagerOrAdmin(UserRole role) {
    return role == UserRole.manager || role == UserRole.admin;
  }

  /// Check if user is admin
  bool isAdmin(UserRole role) {
    return role == UserRole.admin;
  }
}

