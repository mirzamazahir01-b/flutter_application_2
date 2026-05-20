import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Handles user profile operations like image uploads and profile updates.
class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Uploads a profile image to Firebase Storage and returns the download URL.
  Future<String> uploadProfileImage(String userId, File file) async {
    try {
      // Create a reference to the profile image location
      final ref = _storage.ref().child('users').child(userId).child('profile.jpg');
      
      // Upload the file
      final uploadTask = await ref.putFile(
        file,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      
      // Get the download URL
      final downloadUrl = await uploadTask.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload profile image: $e');
    }
  }

  /// Updates the profile image URL in the user's Firestore document.
  Future<void> updateProfileImageUrl(String userId, String imageUrl) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'profileImageUrl': imageUrl,
      });
    } catch (e) {
      throw Exception('Failed to update profile image URL: $e');
    }
  }

  /// Updates the user's name in Firestore.
  Future<void> updateProfileName(String userId, String name) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'name': name,
      });
    } catch (e) {
      throw Exception('Failed to update name: $e');
    }
  }

  /// Combined method to upload and update profile image.
  Future<String> changeProfileImage(String userId, File file) async {
    final imageUrl = await uploadProfileImage(userId, file);
    await updateProfileImageUrl(userId, imageUrl);
    return imageUrl;
  }

  /// Updates the user's language and currency preferences in Firestore.
  Future<void> updateUserPreferences(String userId, {String? language, String? currency}) async {
    try {
      final updates = <String, dynamic>{};
      if (language != null) updates['language'] = language;
      if (currency != null) updates['currency'] = currency;
      
      if (updates.isNotEmpty) {
        await _firestore.collection('users').doc(userId).update(updates);
      }
    } catch (e) {
      throw Exception('Failed to update preferences: $e');
    }
  }
}
