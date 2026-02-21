import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as path;

/// Service for handling photo capture and upload
class PhotoService {
  final ImagePicker _picker = ImagePicker();
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Capture a photo using the device camera
  Future<File?> capturePhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80, // Balance between quality and file size
      );

      if (photo != null) {
        return File(photo.path);
      }
    } catch (e) {
      print('Error capturing photo: $e');
    }
    return null;
  }

  /// Capture multiple photos for a task
  Future<List<File>> captureMultiplePhotos(int maxPhotos) async {
    final List<File> photos = [];
    
    for (int i = 0; i < maxPhotos; i++) {
      final photo = await capturePhoto();
      if (photo != null) {
        photos.add(photo);
      } else {
        break; // User cancelled or error occurred
      }
    }
    
    return photos;
  }

  /// Upload photo to Firebase Storage
  Future<String> uploadPhoto(
    File photo,
    String companyId,
    String caregiverId,
    String taskId,
  ) async {
    try {
      final fileName = _generateFileName(companyId, caregiverId, taskId);
      final storageRef = _storage.ref().child('task_photos/$fileName');
      
      final uploadTask = storageRef.putFile(
        photo,
        SettableMetadata(
          contentType: 'image/jpeg',
          customMetadata: {
            'uploadedBy': caregiverId,
            'taskId': taskId,
            'timestamp': DateTime.now().toIso8601String(),
          },
        ),
      );

      final snapshot = await uploadTask.whenComplete(() {});
      final downloadUrl = await snapshot.ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      print('Error uploading photo: $e');
      throw Exception('Failed to upload photo: $e');
    }
  }

  /// Upload multiple photos and return their URLs
  Future<List<String>> uploadMultiplePhotos(
    List<File> photos,
    String companyId,
    String caregiverId,
    String taskId,
  ) async {
    final List<String> urls = [];
    
    for (int i = 0; i < photos.length; i++) {
      try {
        final url = await uploadPhoto(photos[i], companyId, caregiverId, taskId);
        urls.add(url);
      } catch (e) {
        print('Error uploading photo $i: $e');
        // Continue with other photos even if one fails
      }
    }
    
    return urls;
  }

  /// Generate a unique filename for the photo
  String _generateFileName(
    String companyId,
    String caregiverId,
    String taskId,
  ) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = DateTime.now().microsecondsSinceEpoch % 1000;
    return 'company_$companyId/caregiver_$caregiverId/task_$taskId/photo_$timestamp\_$random.jpg';
  }

  /// Compress and optimize image before upload
  Future<File> optimizeImage(File imageFile) async {
    // In a real implementation, you would use an image compression library
    // For now, we'll return the original file
    return imageFile;
  }

  /// Validate photo quality and size
  bool validatePhoto(File photo) {
    try {
      final sizeInBytes = photo.lengthSync();
      final maxSize = 5 * 1024 * 1024; // 5MB limit
      
      if (sizeInBytes > maxSize) {
        return false;
      }
      
      // Additional validation could include:
      // - Checking image dimensions
      // - Verifying image format
      // - Basic image quality checks
      
      return true;
    } catch (e) {
      print('Error validating photo: $e');
      return false;
    }
  }

  /// Get photo preview widget
  Widget buildPhotoPreview(File photo) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!, width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.file(
          photo,
          fit: BoxFit.cover,
          width: 120,
          height: 120,
        ),
      ),
    );
  }

  /// Delete a photo from storage
  Future<void> deletePhoto(String photoUrl) async {
    try {
      final ref = _storage.refFromURL(photoUrl);
      await ref.delete();
    } catch (e) {
      print('Error deleting photo: $e');
    }
  }

  /// Get photo metadata
  Future<Map<String, dynamic>?> getPhotoMetadata(String photoUrl) async {
    try {
      final ref = _storage.refFromURL(photoUrl);
      final metadata = await ref.getMetadata();
      return metadata.customMetadata;
    } catch (e) {
      print('Error getting photo metadata: $e');
      return null;
    }
  }

  /// Check if photo exists
  Future<bool> photoExists(String photoUrl) async {
    try {
      final ref = _storage.refFromURL(photoUrl);
      await ref.getMetadata();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Get download URL for a photo
  Future<String> getDownloadUrl(String photoPath) async {
    try {
      final ref = _storage.ref(photoPath);
      return await ref.getDownloadURL();
    } catch (e) {
      print('Error getting download URL: $e');
      throw Exception('Failed to get photo URL');
    }
  }
}