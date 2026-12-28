import 'package:cloud_firestore/cloud_firestore.dart';

/// A notification sent to a user when a complaint they reported
/// or supported changes status. Saved in the `notifications` collection.
class AppNotification {
  final String id;
  final String userId;
  final String complaintId;
  final String title;
  final String message;
  final String status;
  final bool isRead;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.userId,
    required this.complaintId,
    required this.title,
    required this.message,
    required this.status,
    required this.isRead,
    required this.createdAt,
  });

  factory AppNotification.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return AppNotification(
      id: doc.id,
      userId: (data['userId'] as String?) ?? '',
      complaintId: (data['complaintId'] as String?) ?? '',
      title: (data['title'] as String?) ?? '',
      message: (data['message'] as String?) ?? '',
      status: (data['status'] as String?) ?? '',
      isRead: (data['isRead'] as bool?) ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
