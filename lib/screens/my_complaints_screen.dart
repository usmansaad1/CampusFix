import 'package:flutter/material.dart';

import '../models/complaint.dart';
import '../routes.dart';
import '../services/auth_service.dart';
import '../services/complaint_service.dart';
import '../widgets/common_widgets.dart';
import '../widgets/complaint_card.dart';

/// Screen 7: My Complaints. Two tabs: complaints the user reported
/// and complaints they supported with Me Too.
class MyComplaintsScreen extends StatelessWidget {
  const MyComplaintsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.instance.currentUser!.id;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Complaints'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Reported by me'),
              Tab(text: 'Supported'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Navigator.pushNamed(context, Routes.reportIssue),
          icon: const Icon(Icons.add),
          label: const Text('Report Issue'),
        ),
        body: TabBarView(
          children: [
            _ComplaintList(
              stream: ComplaintService.instance.watchReportedBy(uid),
              emptyTitle: 'No complaints yet',
              emptyMessage: 'Complaints you report will appear here.',
            ),
            _ComplaintList(
              stream: ComplaintService.instance.watchSupportedBy(uid),
              emptyTitle: 'Nothing supported yet',
              emptyMessage:
                  'Tap Me Too on someone else\'s complaint to support it.',
            ),
          ],
        ),
      ),
    );
  }
}

class _ComplaintList extends StatelessWidget {
  final Stream<List<Complaint>> stream;
  final String emptyTitle;
  final String emptyMessage;

  const _ComplaintList({
    required this.stream,
    required this.emptyTitle,
    required this.emptyMessage,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Complaint>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) return ErrorView(error: snapshot.error);
        if (!snapshot.hasData) return const LoadingView();

        final complaints = snapshot.data!;
        if (complaints.isEmpty) {
          return Center(
            child: EmptyState(
              icon: Icons.inbox_outlined,
              title: emptyTitle,
              message: emptyMessage,
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          itemCount: complaints.length,
          itemBuilder: (context, index) {
            final complaint = complaints[index];
            return ComplaintCard(
              complaint: complaint,
              onTap: () => Navigator.pushNamed(
                context,
                Routes.complaintDetails,
                arguments: complaint.id,
              ),
            );
          },
        );
      },
    );
  }
}
