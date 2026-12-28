import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/constants.dart';

/// A campus issue reported by a student or teacher.
/// Saved in the `complaints` collection.
class Complaint {
  final String id;
  final String title;
  final String category;
  final String block;
  final String room;
  final String description;
  final String? photoBase64;
  final String status;
  final bool isFaculty;
  final String reportedBy;
  final String reporterName;
  final List<String> supporters;
  final int meTooCount;
  final String adminRemark;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Complaint({
    required this.id,
    required this.title,
    required this.category,
    required this.block,
    required this.room,
    required this.description,
    required this.photoBase64,
    required this.status,
    required this.isFaculty,
    required this.reportedBy,
    required this.reporterName,
    required this.supporters,
    required this.meTooCount,
    required this.adminRemark,
    required this.createdAt,
    required this.updatedAt,
  });

  String get location => '$block, Room $room';
  bool get hasPhoto => photoBase64 != null && photoBase64!.isNotEmpty;
  bool get isPending => status == ComplaintStatus.pending;
  bool get isResolved => status == ComplaintStatus.resolved;
  bool isSupportedBy(String uid) => supporters.contains(uid);

  factory Complaint.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return Complaint(
      id: doc.id,
      title: (data['title'] as String?) ?? '',
      category: (data['category'] as String?) ?? 'Other',
      block: (data['block'] as String?) ?? '',
      room: (data['room'] as String?) ?? '',
      description: (data['description'] as String?) ?? '',
      photoBase64: data['photoBase64'] as String?,
      status: (data['status'] as String?) ?? ComplaintStatus.pending,
      isFaculty: (data['isFaculty'] as bool?) ?? false,
      reportedBy: (data['reportedBy'] as String?) ?? '',
      reporterName: (data['reporterName'] as String?) ?? '',
      supporters: List<String>.from((data['supporters'] as List?) ?? const []),
      meTooCount: (data['meTooCount'] as num?)?.toInt() ?? 0,
      adminRemark: (data['adminRemark'] as String?) ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Turns an existing complaint back into editable form data.
  ComplaintDraft toDraft() {
    return ComplaintDraft(
      title: title,
      category: category,
      block: block,
      room: room,
      description: description,
      photoBase64: photoBase64,
    );
  }
}

/// The form data a user fills in on the Report Issue screen,
/// before it is saved as a [Complaint].
class ComplaintDraft {
  final String title;
  final String category;
  final String block;
  final String room;
  final String description;
  final String? photoBase64;

  const ComplaintDraft({
    required this.title,
    required this.category,
    required this.block,
    required this.room,
    required this.description,
    this.photoBase64,
  });

  String get location => '$block, Room $room';

  Map<String, dynamic> toMap() {
    return {
      'title': title.trim(),
      'category': category,
      'block': block,
      'room': room.trim(),
      'description': description.trim(),
      'photoBase64': photoBase64,
    };
  }
}
