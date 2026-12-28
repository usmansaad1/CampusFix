import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_notification.dart';
import '../utils/constants.dart';

/// Reads, marks and deletes the logged-in user's notifications.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _notifications =>
      _db.collection(Collections.notifications);

  /// Newest first.
  Stream<List<AppNotification>> watchForUser(String uid) {
    return _notifications
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs.map(AppNotification.fromDoc).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  /// Number shown on the bell icon.
  Stream<int> watchUnreadCount(String uid) {
    return watchForUser(uid)
        .map((list) => list.where((n) => !n.isRead).length);
  }

  Future<void> markRead(String id) {
    return _notifications.doc(id).update({'isRead': true});
  }

  Future<void> markAllRead(List<AppNotification> notifications) async {
    final unread = notifications.where((n) => !n.isRead).toList();
    if (unread.isEmpty) return;

    final batch = _db.batch();
    for (final n in unread) {
      batch.update(_notifications.doc(n.id), {'isRead': true});
    }
    await batch.commit();
  }

  Future<void> delete(String id) {
    return _notifications.doc(id).delete();
  }
}
