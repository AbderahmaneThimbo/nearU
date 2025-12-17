import 'dart:io' as java_io;
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class ProfileProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  bool _isSaving = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;

  Future<void> loadUserProfile() async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = AuthService.currentUser;
      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        if (doc.exists) {
          _currentUser = UserModel.fromJson(doc.data()!);
        }
      }
    } catch (e) {
      debugPrint('Error loading profile: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile({
    required String displayName,
    required String bio,
    required bool isVisible,
  }) async {
    _isSaving = true;
    notifyListeners();

    try {
      final user = AuthService.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update({
          'displayName': displayName,
          'bio': bio,
          'isVisible': isVisible,
        });

        // Refresh local data
        await loadUserProfile();
      }
    } catch (e) {
      debugPrint('Error updating profile: $e');
      rethrow;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> updateProfilePicture(java_io.File imageFile) async {
    _isSaving = true;
    notifyListeners();

    try {
      final user = AuthService.currentUser;
      if (user != null) {
        // 1. Upload to Firebase Storage with unique name to avoid caching
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final ref = FirebaseStorage.instance
            .ref()
            .child('users')
            .child(user.uid)
            .child('profile_$timestamp.jpg');
            
        await ref.putFile(imageFile);
        final url = await ref.getDownloadURL();

        // 2. Update Firestore with timeout and merge
        debugPrint('Uploading image to Firestore: $url');
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set({
          'photoUrl': url,
        }, SetOptions(merge: true)).timeout(const Duration(seconds: 10));
        
        debugPrint('Firestore update successful');

        // 3. Refresh local data
        await loadUserProfile();
      }
    } catch (e) {
      debugPrint('Error updating profile picture: $e');
      rethrow;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await AuthService().signOut();
    _currentUser = null;
    notifyListeners();
  }
}
