import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String fullName;
  final String role;
  final DateTime? createdAt;
  final bool hasPortfolio;
  final String? bio;
  final String? specialization;
  final String? experience;
  final String? qualification;
  final String? profileImageUrl;
  final int points;
  final List<String> badges;
  final int streak;
  final DateTime? lastLogin;

  UserModel({
    required this.uid,
    required this.email,
    required this.fullName,
    required this.role,
    this.createdAt,
    this.hasPortfolio = false,
    this.bio,
    this.specialization,
    this.experience,
    this.qualification,
    this.profileImageUrl,
    this.points = 0,
    this.badges = const [],
    this.streak = 0,
    this.lastLogin,
  });

  factory UserModel.fromMap(Map<String, dynamic> data) {
    return UserModel(
      uid: data['uid'] ?? '',
      email: data['email'] ?? '',
      fullName: data['fullName'] ?? '',
      role: data['role'] ?? 'Student',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      hasPortfolio: data['hasPortfolio'] ?? false,
      bio: data['bio'],
      specialization: data['specialization'],
      experience: data['experience'],
      qualification: data['qualification'],
      profileImageUrl: data['profileImageUrl'],
      points: data['points'] ?? 0,
      badges: List<String>.from(data['badges'] ?? []),
      streak: data['streak'] ?? 0,
      lastLogin: (data['lastLogin'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'fullName': fullName,
      'role': role,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      'hasPortfolio': hasPortfolio,
      'bio': bio,
      'specialization': specialization,
      'experience': experience,
      'qualification': qualification,
      'profileImageUrl': profileImageUrl,
      'points': points,
      'badges': badges,
      'streak': streak,
      'lastLogin': lastLogin != null ? Timestamp.fromDate(lastLogin!) : null,
    };
  }
}
