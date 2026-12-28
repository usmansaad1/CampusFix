import 'package:cloud_firestore/cloud_firestore.dart';

/// One change in a complaint's status, made by an admin.
/// Saved in `complaints/{id}/updates` and shown as the status history.
class StatusUpdate {
  final String id;
  final String oldStatus;
  final String newStatus;
  final String remark;
  final String updatedBy;
  final String updatedByName;
  final DateTime createdAt;

  const StatusUpdate({
    required this.id,
    required this.oldStatus,
    required this.newStatus,
    required this.remark,
    required this.updatedBy,
    required this.updatedByName,
    required this.createdAt,
  });

  factory StatusUpdate.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return StatusUpdate(
      id: doc.id,
      oldStatus: (data['oldStatus'] as String?) ?? '',
      newStatus: (data['newStatus'] as String?) ?? '',
      remark: (data['remark'] as String?) ?? '',
      updatedBy: (data['updatedBy'] as String?) ?? '',
      updatedByName: (data['updatedByName'] as String?) ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
