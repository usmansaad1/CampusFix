import 'package:flutter/material.dart';

import '../routes.dart';
import '../services/notification_service.dart';

/// Bell icon in the app bar with the number of unread notifications.
class NotificationBell extends StatelessWidget {
  final String userId;

  const NotificationBell({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: NotificationService.instance.watchUnreadCount(userId),
      builder: (context, snapshot) {
        final unread = snapshot.data ?? 0;
        return IconButton(
          tooltip: 'Notifications',
          onPressed: () => Navigator.pushNamed(context, Routes.notifications),
          icon: Badge(
            isLabelVisible: unread > 0,
            label: Text(unread > 9 ? '9+' : '$unread'),
            child: const Icon(Icons.notifications_outlined),
          ),
        );
      },
    );
  }
}
