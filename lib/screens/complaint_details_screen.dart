import 'package:flutter/material.dart';

import '../models/complaint.dart';
import '../models/status_update.dart';
import '../routes.dart';
import '../services/auth_service.dart';
import '../services/complaint_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/common_widgets.dart';
import '../widgets/primary_button.dart';
import '../widgets/status_chip.dart';

/// Screen 8: Complaint Details. Shared by all users.
/// - Reporter: can edit or delete while the complaint is Pending.
/// - Other students/teachers: can add or remove their Me Too.
/// - Admin: can update the status or delete the complaint.
class ComplaintDetailsScreen extends StatefulWidget {
  final String complaintId;

  const ComplaintDetailsScreen({super.key, required this.complaintId});

  @override
  State<ComplaintDetailsScreen> createState() => _ComplaintDetailsScreenState();
}

class _ComplaintDetailsScreenState extends State<ComplaintDetailsScreen> {
  bool _busy = false;
  bool _deleting = false;

  Future<void> _toggleMeToo(Complaint complaint, String uid) async {
    setState(() => _busy = true);
    try {
      if (complaint.isSupportedBy(uid)) {
        await ComplaintService.instance.removeSupport(complaint.id, uid);
        if (!mounted) return;
        Helpers.showSnack(context, 'Your support was removed');
      } else {
        await ComplaintService.instance.addSupport(complaint.id, uid);
        if (!mounted) return;
        Helpers.showSnack(context, 'Thanks for your support!');
      }
    } catch (e) {
      if (!mounted) return;
      Helpers.showSnack(context, 'Something went wrong. Try again.',
          error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(Complaint complaint) async {
    final ok = await Helpers.confirm(
      context,
      title: 'Delete complaint?',
      message: 'This will permanently remove "${complaint.title}".',
      confirmText: 'Delete',
      danger: true,
    );
    if (!ok || !mounted) return;

    setState(() => _deleting = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await ComplaintService.instance.delete(complaint.id);
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Complaint deleted'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _deleting = false);
      Helpers.showSnack(context, 'Could not delete. Try again.', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser!;

    return StreamBuilder<Complaint?>(
      stream: ComplaintService.instance.watchOne(widget.complaintId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Complaint Details')),
            body: ErrorView(error: snapshot.error),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: const Text('Complaint Details')),
            body: const LoadingView(),
          );
        }

        final complaint = snapshot.data;
        if (complaint == null || _deleting) {
          return Scaffold(
            appBar: AppBar(title: const Text('Complaint Details')),
            body: _deleting
                ? const LoadingView()
                : const Center(
                    child: EmptyState(
                      icon: Icons.delete_outline,
                      title: 'Complaint not found',
                      message: 'This complaint may have been deleted.',
                    ),
                  ),
          );
        }

        final isOwner = complaint.reportedBy == user.id;
        final canEdit = isOwner && complaint.isPending;
        final canDelete = canEdit || user.isAdmin;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Complaint Details'),
            actions: [
              if (canEdit)
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => Navigator.pushNamed(
                    context,
                    Routes.reportIssue,
                    arguments: complaint,
                  ),
                ),
              if (canDelete)
                IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(complaint),
                ),
            ],
          ),
          bottomNavigationBar: _buildBottomAction(complaint, user.id,
              isOwner: isOwner, isAdmin: user.isAdmin),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (complaint.hasPhoto) ...[
                Base64Photo(base64Data: complaint.photoBase64!, height: 220),
                const SizedBox(height: 14),
              ],
              Text(
                complaint.title,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  StatusChip(status: complaint.status, large: true),
                  if (complaint.isFaculty) ...[
                    const SizedBox(width: 8),
                    const FacultyTag(),
                  ],
                  const Spacer(),
                  const Icon(Icons.thumb_up_alt,
                      size: 18, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    '${complaint.meTooCount} Me Too',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              InfoCard(
                child: Column(
                  children: [
                    InfoRow(
                      icon: Categories.icon(complaint.category),
                      label: 'Category',
                      value: complaint.category,
                    ),
                    InfoRow(
                      icon: Icons.place_outlined,
                      label: 'Location',
                      value: complaint.location,
                    ),
                    InfoRow(
                      icon: Icons.person_outline,
                      label: 'Reported by',
                      value: isOwner ? 'You' : complaint.reporterName,
                    ),
                    InfoRow(
                      icon: Icons.event_outlined,
                      label: 'Reported on',
                      value: Helpers.formatDateTime(complaint.createdAt),
                    ),
                  ],
                ),
              ),
              InfoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      complaint.description,
                      style: const TextStyle(height: 1.45),
                    ),
                  ],
                ),
              ),
              if (complaint.adminRemark.isNotEmpty)
                InfoCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.support_agent,
                          color: AppColors.inProgress),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Admin remark',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(complaint.adminRemark),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              if (isOwner && !complaint.isPending)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'You can edit or delete a complaint only while it is Pending.',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
                  ),
                ),
              const SectionTitle('Status history'),
              _StatusHistory(complaintId: complaint.id),
            ],
          ),
        );
      },
    );
  }

  Widget? _buildBottomAction(Complaint complaint, String uid,
      {required bool isOwner, required bool isAdmin}) {
    Widget? button;
    if (isAdmin) {
      button = PrimaryButton(
        label: 'Update Status',
        icon: Icons.published_with_changes,
        onPressed: () => Navigator.pushNamed(
          context,
          Routes.updateStatus,
          arguments: complaint,
        ),
      );
    } else if (!isOwner && !complaint.isResolved) {
      final supported = complaint.isSupportedBy(uid);
      button = PrimaryButton(
        label: supported ? 'Remove my Me Too' : 'Me Too',
        icon: supported ? Icons.thumb_down_alt_outlined : Icons.thumb_up_alt_outlined,
        outlined: supported,
        isLoading: _busy,
        onPressed: () => _toggleMeToo(complaint, uid),
      );
    }
    if (button == null) return null;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: button,
      ),
    );
  }
}

/// Timeline of status changes for one complaint.
class _StatusHistory extends StatelessWidget {
  final String complaintId;

  const _StatusHistory({required this.complaintId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<StatusUpdate>>(
      stream: ComplaintService.instance.watchHistory(complaintId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const LoadingView();
        final history = snapshot.data!;
        if (history.isEmpty) {
          return const Text(
            'No updates yet.',
            style: TextStyle(color: AppColors.textMuted),
          );
        }

        return InfoCard(
          child: Column(
            children: [
              for (var i = 0; i < history.length; i++)
                _HistoryItem(
                  update: history[i],
                  isLast: i == history.length - 1,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final StatusUpdate update;
  final bool isLast;

  const _HistoryItem({required this.update, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final color = ComplaintStatus.color(update.newStatus);
    final title = update.oldStatus.isEmpty
        ? 'Reported as ${update.newStatus}'
        : '${update.oldStatus} → ${update.newStatus}';

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Icon(ComplaintStatus.icon(update.newStatus),
                  color: color, size: 22),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    color: AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontWeight: FontWeight.w600, color: color),
                  ),
                  if (update.remark.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(update.remark),
                  ],
                  const SizedBox(height: 2),
                  Text(
                    '${update.updatedByName} • ${Helpers.formatDateTime(update.createdAt)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
