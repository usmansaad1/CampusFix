import 'package:flutter/material.dart';

import '../models/complaint.dart';
import '../routes.dart';
import '../services/auth_service.dart';
import '../services/complaint_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/common_widgets.dart';
import '../widgets/complaint_card.dart';
import '../widgets/notification_bell.dart';
import '../widgets/status_chip.dart';

/// Screen 4: User Home for students and teachers.
class UserHomeScreen extends StatelessWidget {
  const UserHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser!;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const Row(
          children: [
            AppLogo(size: 32),
            SizedBox(width: 10),
            Text(
              AppConfig.appName,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          NotificationBell(userId: user.id),
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => Navigator.pushNamed(context, Routes.profile),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, Routes.reportIssue),
        icon: const Icon(Icons.add),
        label: const Text('Report Issue'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          _GreetingCard(
            name: Helpers.firstName(user.name),
            roleLabel: user.roleLabel,
            isTeacher: user.isTeacher,
          ),
          const SizedBox(height: 16),
          StreamBuilder<List<Complaint>>(
            stream: ComplaintService.instance.watchReportedBy(user.id),
            builder: (context, snapshot) {
              final mine = snapshot.data ?? const <Complaint>[];
              final open = mine.where((c) => !c.isResolved).length;
              final resolved = mine.where((c) => c.isResolved).length;
              return Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Reported',
                      value: mine.length,
                      color: AppColors.primary,
                      icon: Icons.assignment_outlined,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatCard(
                      label: 'Open',
                      value: open,
                      color: AppColors.pending,
                      icon: Icons.schedule,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatCard(
                      label: 'Resolved',
                      value: resolved,
                      color: AppColors.resolved,
                      icon: Icons.check_circle_outline,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: AppColors.border),
            ),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              leading: const CircleAvatar(
                backgroundColor: AppColors.background,
                child: Icon(Icons.list_alt, color: AppColors.primary),
              ),
              title: const Text(
                'My Complaints',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text('Track issues you reported or supported'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pushNamed(context, Routes.myComplaints),
            ),
          ),
          const SizedBox(height: 12),
          const SectionTitle('Recent campus issues'),
          StreamBuilder<List<Complaint>>(
            stream: ComplaintService.instance.watchAll(),
            builder: (context, snapshot) {
              if (snapshot.hasError) return ErrorView(error: snapshot.error);
              if (!snapshot.hasData) return const LoadingView();

              final recent = snapshot.data!.take(10).toList();
              if (recent.isEmpty) {
                return const EmptyState(
                  icon: Icons.celebration_outlined,
                  title: 'No issues reported yet',
                  message: 'Spotted a problem? Tap Report Issue to add it.',
                );
              }
              return Column(
                children: recent
                    .map((c) => ComplaintCard(
                          complaint: c,
                          onTap: () => Navigator.pushNamed(
                            context,
                            Routes.complaintDetails,
                            arguments: c.id,
                          ),
                        ))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _GreetingCard extends StatelessWidget {
  final String name;
  final String roleLabel;
  final bool isTeacher;

  const _GreetingCard({
    required this.name,
    required this.roleLabel,
    required this.isTeacher,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Hi, $name 👋',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (isTeacher)
                const FacultyTag()
              else
                Text(
                  roleLabel,
                  style: const TextStyle(color: Colors.white70),
                ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Spotted a problem on campus? Report it and track it until it is fixed.',
            style: TextStyle(color: Colors.white, height: 1.4),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primary,
            ),
            onPressed: () => Navigator.pushNamed(context, Routes.reportIssue),
            icon: const Icon(Icons.campaign_outlined),
            label: const Text('Report an Issue'),
          ),
        ],
      ),
    );
  }
}
