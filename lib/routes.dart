import 'package:flutter/material.dart';

import 'models/complaint.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/complaint_details_screen.dart';
import 'screens/login_screen.dart';
import 'screens/my_complaints_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/report_issue_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/similar_issues_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/update_status_screen.dart';
import 'screens/user_home_screen.dart';

/// Named routes for all 12 screens (see the Assignment 2 screen flow).
class Routes {
  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String userHome = '/home';
  static const String reportIssue = '/report-issue';
  static const String similarIssues = '/similar-issues';
  static const String myComplaints = '/my-complaints';
  static const String complaintDetails = '/complaint-details';
  static const String adminDashboard = '/admin';
  static const String updateStatus = '/update-status';
  static const String notifications = '/notifications';
  static const String profile = '/profile';

  static Route<dynamic> generate(RouteSettings settings) {
    final args = settings.arguments;

    final Widget page;
    switch (settings.name) {
      case login:
        page = const LoginScreen();
      case signup:
        page = const SignUpScreen();
      case userHome:
        page = const UserHomeScreen();
      case reportIssue:
        // Pass a Complaint to open the screen in edit mode.
        page = ReportIssueScreen(existing: args is Complaint ? args : null);
      case similarIssues:
        page = SimilarIssuesScreen(draft: args as ComplaintDraft);
      case myComplaints:
        page = const MyComplaintsScreen();
      case complaintDetails:
        page = ComplaintDetailsScreen(complaintId: args as String);
      case adminDashboard:
        page = const AdminDashboardScreen();
      case updateStatus:
        page = UpdateStatusScreen(complaint: args as Complaint);
      case notifications:
        page = const NotificationsScreen();
      case profile:
        page = const ProfileScreen();
      default:
        page = const SplashScreen();
    }

    return MaterialPageRoute(builder: (_) => page, settings: settings);
  }
}
