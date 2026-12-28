import 'package:flutter/material.dart';

/// App-wide settings.
class AppConfig {
  static const String appName = 'CampusFix';
  static const String tagline = 'Report it. Track it. Get it fixed.';

  /// Only emails ending with this domain can sign up.
  static const String universityDomain = 'cust,pk';

  /// Students and teachers must verify their email before logging in.
  /// Admin accounts are created by the team and skip this check.
  static const bool requireEmailVerification = false;
}

/// Colours used across the app.
class AppColors {
  static const Color primary = Color(0xFF1E3A8A);
  static const Color primaryLight = Color(0xFF3B5BDB);
  static const Color background = Color(0xFFF4F6FB);
  static const Color card = Colors.white;
  static const Color border = Color(0xFFE2E8F0);
  static const Color textDark = Color(0xFF1F2937);
  static const Color textMuted = Color(0xFF6B7280);
  static const Color danger = Color(0xFFE03131);

  static const Color pending = Color(0xFFE67700);
  static const Color inProgress = Color(0xFF1971C2);
  static const Color resolved = Color(0xFF2F9E44);
  static const Color faculty = Color(0xFF7048E8);
}

/// User roles saved in the `users` collection.
class UserRole {
  static const String student = 'student';
  static const String teacher = 'teacher';
  static const String admin = 'admin';

  static String label(String role) {
    switch (role) {
      case teacher:
        return 'Teacher';
      case admin:
        return 'Admin';
      default:
        return 'Student';
    }
  }
}

/// Complaint statuses: Pending -> In Progress -> Resolved.
class ComplaintStatus {
  static const String pending = 'Pending';
  static const String inProgress = 'In Progress';
  static const String resolved = 'Resolved';

  static const List<String> all = [pending, inProgress, resolved];

  static Color color(String status) {
    switch (status) {
      case inProgress:
        return AppColors.inProgress;
      case resolved:
        return AppColors.resolved;
      default:
        return AppColors.pending;
    }
  }

  static IconData icon(String status) {
    switch (status) {
      case inProgress:
        return Icons.build_circle_outlined;
      case resolved:
        return Icons.check_circle_outline;
      default:
        return Icons.schedule;
    }
  }
}

/// Complaint categories from Assignment 1.
class Categories {
  static const List<String> all = [
    'WiFi',
    'Classroom',
    'Lab',
    'Washroom',
    'Furniture',
    'Electricity',
    'AC',
    'Other',
  ];

  static IconData icon(String category) {
    switch (category) {
      case 'WiFi':
        return Icons.wifi;
      case 'Classroom':
        return Icons.meeting_room_outlined;
      case 'Lab':
        return Icons.computer;
      case 'Washroom':
        return Icons.wc;
      case 'Furniture':
        return Icons.chair_outlined;
      case 'Electricity':
        return Icons.bolt;
      case 'AC':
        return Icons.ac_unit;
      default:
        return Icons.report_problem_outlined;
    }
  }
}

/// Campus locations (blocks). Edit this list to match your campus.
class CampusBlocks {
  static const List<String> all = [
    'A Block',
    'B Block',
    'C Block',
    'D Block',
    'Library',
    'Cafeteria',
    'Auditorium',
    'Sports Ground',
  ];
}

/// Departments shown on the Sign Up and Profile screens.
class Departments {
  static const List<String> all = [
    'Computer Science',
    'Software Engineering',
    'Electrical Engineering',
    'Mechanical Engineering',
    'Civil Engineering',
    'Management Sciences',
    'Bioinformatics',
    'Psychology',
    'Maintenance',
    'IT Department',
    'Other',
  ];
}

/// Firestore collection names.
class Collections {
  static const String users = 'users';
  static const String complaints = 'complaints';
  static const String updates = 'updates';
  static const String notifications = 'notifications';
}
