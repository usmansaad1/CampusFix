import 'package:flutter/material.dart';

import '../utils/constants.dart';

/// Coloured label showing Pending, In Progress or Resolved.
class StatusChip extends StatelessWidget {
  final String status;
  final bool large;

  const StatusChip({super.key, required this.status, this.large = false});

  @override
  Widget build(BuildContext context) {
    final color = ComplaintStatus.color(status);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 12 : 8,
        vertical: large ? 6 : 3,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ComplaintStatus.icon(status), size: large ? 16 : 13, color: color),
          const SizedBox(width: 4),
          Text(
            status,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: large ? 13 : 11.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Purple "Faculty" tag for complaints reported by teachers.
class FacultyTag extends StatelessWidget {
  const FacultyTag({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.faculty.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        'Faculty',
        style: TextStyle(
          color: AppColors.faculty,
          fontWeight: FontWeight.w600,
          fontSize: 11.5,
        ),
      ),
    );
  }
}
