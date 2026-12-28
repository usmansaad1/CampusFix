import 'package:flutter/material.dart';

import '../models/app_notification.dart';
import '../routes.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/common_widgets.dart';

/// Screen 11: Notifications. Tap to open the complaint,
/// swipe left to delete.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.instance.currentUser!.id;
    final service = NotificationService.instance;

    return StreamBuilder<List<AppNotification>>(
      stream: service.watchForUser(uid),
      builder: (context, snapshot) {
        final notifications = snapshot.data ?? const <AppNotification>[];
        final hasUnread = notifications.any((n) => !n.isRead);

        Widget body;
        if (snapshot.hasError) {
          body = ErrorView(error: snapshot.error);
        } else if (!snapshot.hasData) {
          body = const LoadingView();
        } else if (notifications.isEmpty) {
          body = const Center(
            child: EmptyState(
              icon: Icons.notifications_none,
              title: 'No notifications',
              message:
                  'You will be notified here when a complaint you reported or supported changes status.',
            ),
          );
        } else {
          body = ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: notifications.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final n = notifications[index];
              return Dismissible(
                key: ValueKey(n.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: AppColors.danger,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 24),
                  child: const Icon(Icons.delete_outline, color: Colors.white),
                ),
                onDismissed: (_) {
                  service.delete(n.id);
                  Helpers.showSnack(context, 'Notification deleted');
                },
                child: _NotificationTile(notification: n),
              );
            },
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Notifications'),
            actions: [
              if (hasUnread)
                TextButton(
                  onPressed: () => service.markAllRead(notifications),
                  child: const Text('Mark all read'),
                ),
            ],
          ),
          body: body,
        );
      },
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification notification;

  const _NotificationTile({required this.notification});

  @override
  Widget build(BuildContext context) {
    final n = notification;
    final color = ComplaintStatus.color(n.status);

    return Material(
      color: n.isRead ? Colors.transparent : AppColors.primary.withValues(alpha: 0.05),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(ComplaintStatus.icon(n.status), color: color),
        ),
        title: Text(
          n.title,
          style: TextStyle(
            fontWeight: n.isRead ? FontWeight.w500 : FontWeight.bold,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            '${n.message}\n${Helpers.timeAgo(n.createdAt)}',
            style: const TextStyle(height: 1.35),
          ),
        ),
        isThreeLine: true,
        trailing: n.isRead
            ? null
            : const Icon(Icons.circle, size: 10, color: AppColors.primary),
        onTap: () {
          if (!n.isRead) NotificationService.instance.markRead(n.id);
          Navigator.pushNamed(
            context,
            Routes.complaintDetails,
            arguments: n.complaintId,
          );
        },
      ),
    );
  }
}
