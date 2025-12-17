import 'location_model.dart';

class UserModel {
  final String uid;
  final String? email;
  final String displayName;
  final String? photoUrl;
  final String? bio;
  final bool isVisible;
  final LocationModel? location;
  final String? fcmToken;

  const UserModel({
    required this.uid,
    this.email,
    required this.displayName,
    this.photoUrl,
    this.bio,
    this.isVisible = true,
    this.location,
    this.fcmToken,
  });

  UserModel copyWith({
    String? displayName,
    String? photoUrl,
    String? bio,
    bool? isVisible,
    LocationModel? location,
    String? fcmToken,
  }) {
    return UserModel(
      uid: uid,
      email: email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      bio: bio ?? this.bio,
      isVisible: isVisible ?? this.isVisible,
      location: location ?? this.location,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] as String,
      email: json['email'] as String?,
      displayName: (json['displayName'] as String?) ?? 'Utilisateur',
      photoUrl: json['photoUrl'] as String?,
      bio: json['bio'] as String?,
      isVisible: (json['isVisible'] as bool?) ?? true,
      location: json['location'] != null
          ? LocationModel.fromJson(
              Map<String, dynamic>.from(json['location'] as Map))
          : null,
      fcmToken: json['fcmToken'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'bio': bio,
      'isVisible': isVisible,
      'location': location?.toJson(),
      'fcmToken': fcmToken,
    };
  }
}
