import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/app_user.dart';

/// Firestore shape of `users/{uid}`: displayName, email, createdAt.
class AppUserModel {
  const AppUserModel({
    required this.id,
    required this.email,
    required this.displayName,
  });

  factory AppUserModel.fromMap(String id, Map<String, dynamic> map) {
    return AppUserModel(
      id: id,
      email: map['email'] as String? ?? '',
      displayName: map['displayName'] as String? ?? '',
    );
  }

  final String id;
  final String email;
  final String displayName;

  /// Map written when the profile is created.
  Map<String, Object?> toMap() => {
    'displayName': displayName,
    'email': email,
    'createdAt': FieldValue.serverTimestamp(),
  };

  AppUser toEntity() => AppUser(id: id, email: email, displayName: displayName);
}
