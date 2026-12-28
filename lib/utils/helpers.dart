import 'package:flutter/material.dart';

import 'constants.dart';

/// Small helper functions used by many screens.
class Helpers {
  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// Student emails look like a registration number (e.g. bcs233034@cust.pk).
  /// Any other university email is treated as a teacher.
  static String detectRole(String email) {
    final localPart = email.trim().toLowerCase().split('@').first;
    final isRegNo = RegExp(r'^[a-z]{2,5}\d{5,7}$').hasMatch(localPart);
    return isRegNo ? UserRole.student : UserRole.teacher;
  }

  static String formatDate(DateTime date) {
    return '${date.day} ${_months[date.month - 1]} ${date.year}';
  }

  static String formatDateTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour < 12 ? 'AM' : 'PM';
    return '${formatDate(date)}, $hour:$minute $period';
  }

  static String timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} h ago';
    if (diff.inDays < 7) return '${diff.inDays} d ago';
    return formatDate(date);
  }

  static String firstName(String fullName) {
    final parts = fullName.trim().split(' ');
    return parts.isEmpty ? fullName : parts.first;
  }

  static String initials(String fullName) {
    final parts = fullName
        .trim()
        .split(' ')
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  /// Makes sure a dropdown always contains its current value.
  static List<String> withCurrent(List<String> options, String? current) {
    final list = [...options];
    if (current != null && current.isNotEmpty && !list.contains(current)) {
      list.add(current);
    }
    return list;
  }

  static void showSnack(BuildContext context, String message,
      {bool error = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: error ? AppColors.danger : AppColors.textDark,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'Yes',
    bool danger = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: danger
                ? FilledButton.styleFrom(backgroundColor: AppColors.danger)
                : null,
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(confirmText),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
