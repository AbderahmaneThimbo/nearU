import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../models/location_model.dart';

class UserService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Future<void> createOrUpdateUser({
    String? displayName,
    String? photoUrl,
    String? bio,
    bool? isVisible,
    LocationModel? location,
    String? fcmToken,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final userRef = _firestore.collection('users').doc(user.uid);

    final userData = UserModel(
      uid: user.uid,
      email: user.email,
      displayName: displayName ?? user.displayName ?? 'Utilisateur',
      photoUrl: photoUrl ?? user.photoURL,
      bio: bio,
      isVisible: isVisible ?? true,
      location: location,
      fcmToken: fcmToken,
    ).toJson();

    await userRef.set(userData, SetOptions(merge: true));
  }

  Future<UserModel?> getUserData(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromJson(doc.data()!);
  }

  Future<void> updateUserLocation(LocationModel location) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore.collection('users').doc(user.uid).update({
      'location': location.toJson(),
    });
  }
}
