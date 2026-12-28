import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/constants.dart';

/// A CampusFix user (student, teacher or admin).
/// Saved in the `users` collection with the Firebase Auth UID as document ID.
class AppUser {
  final String id;
  final String name;
  final String email;
  final String role;
  final String department;
  final String phone;
  final DateTime createdAt;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.department,
    required this.phone,
    required this.createdAt,
  });

  bool get isAdmin => role == UserRole.admin;
  bool get isTeacher => role == UserRole.teacher;
  bool get isStudent => role == UserRole.student;
  String get roleLabel => UserRole.label(role);

  factory AppUser.fromMap(String id, Map<String, dynamic> data) {
    return AppUser(
      id: id,
      name: (data['name'] as String?) ?? '',
      email: (data['email'] as String?) ?? '',
      role: (data['role'] as String?) ?? UserRole.student,
      department: (data['department'] as String?) ?? '',
      phone: (data['phone'] as String?) ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role,
      'department': department,
      'phone': phone,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  AppUser copyWith({String? name, String? department, String? phone}) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      email: email,
      role: role,
      department: department ?? this.department,
      phone: phone ?? this.phone,
      createdAt: createdAt,
    );
  }
}
