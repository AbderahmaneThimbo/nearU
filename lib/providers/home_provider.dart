import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';
import '../models/user_model.dart';
import '../models/location_model.dart';
import '../services/location_service.dart';
import '../services/auth_service.dart';

class HomeProvider extends ChangeNotifier {
  LatLng? _currentPosition;
  List<UserModel> _nearbyUsers = [];
  bool _isLoading = false;

  LatLng? get currentPosition => _currentPosition;
  List<UserModel> get nearbyUsers => _nearbyUsers;
  bool get isLoading => _isLoading;
  User? get currentUser => AuthService.currentUser;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      // 1. Get current location
      final position = await LocationService.getCurrentPosition();
      _currentPosition = LatLng(position.latitude, position.longitude);

      // 2. Update user location in Firestore
      await _updateUserLocation();

      // 3. Load nearby users
      await loadNearbyUsers();
    } catch (e) {
      debugPrint('Error initializing HomeProvider: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _updateUserLocation() async {
    final user = AuthService.currentUser;
    if (user != null && _currentPosition != null) {
      final locationData = LocationModel(
        latitude: _currentPosition!.latitude,
        longitude: _currentPosition!.longitude,
        updatedAt: DateTime.now(),
      );

      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'location': locationData.toJson(),
        'lastSeen': DateTime.now(),
      }, SetOptions(merge: true));
    }
  }

  Future<void> loadNearbyUsers() async {
    try {
      final user = AuthService.currentUser;
      final snapshot = await FirebaseFirestore.instance.collection('users').get();

      _nearbyUsers = snapshot.docs
          .map((doc) {
            try {
              return UserModel.fromJson(doc.data());
            } catch (e) {
              debugPrint('Error parsing user ${doc.id}: $e');
              return null;
            }
          })
          .whereType<UserModel>() // Filter out nulls
          .where((u) => u.uid != user?.uid) // Exclude current user
          .where((u) => u.location != null && u.isVisible) // Only visible users with location
          .toList();
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading nearby users: $e');
    }
  }
}
