import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole {
  student,
  startup,
  admin;

  static UserRole? fromString(String? v) {
    return switch (v) {
      'student' => UserRole.student,
      'startup' => UserRole.startup,
      'admin' => UserRole.admin,
      _ => null,
    };
  }
}

class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.role,
    this.location,
    this.skills = const [],
    this.interests = const [],
    this.bookmarks = const [],
    this.createdAt,
    this.updatedAt,
  });

  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final UserRole? role;
  final String? location;
  final List<String> skills;
  final List<String> interests;
  final List<String> bookmarks;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get hasRole => role != null;
  bool get isStudent => role == UserRole.student;
  bool get isStartup => role == UserRole.startup;
  bool get isAdmin => role == UserRole.admin;

  factory AppUser.fromMap(String uid, Map<String, dynamic> data) {
    return AppUser(
      uid: uid,
      email: (data['email'] ?? '') as String,
      displayName: (data['displayName'] ?? '') as String,
      photoUrl: data['photoUrl'] as String?,
      role: UserRole.fromString(data['role'] as String?),
      location: data['location'] as String?,
      skills: List<String>.from(data['skills'] as List? ?? const []),
      interests: List<String>.from(data['interests'] as List? ?? const []),
      bookmarks: List<String>.from(data['bookmarks'] as List? ?? const []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}
