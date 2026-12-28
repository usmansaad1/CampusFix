import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../models/complaint.dart';
import '../models/status_update.dart';
import '../utils/constants.dart';

/// All create, read, update and delete operations for complaints.
class ComplaintService {
  ComplaintService._();
  static final ComplaintService instance = ComplaintService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _complaints =>
      _db.collection(Collections.complaints);

  /// Newest complaints first.
  List<Complaint> _toList(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final list = snapshot.docs.map(Complaint.fromDoc).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  // ---------- READ ----------

  /// Every complaint on campus (Admin Dashboard and Home screen).
  Stream<List<Complaint>> watchAll() {
    return _complaints.snapshots().map(_toList);
  }

  /// Complaints reported by one user (My Complaints).
  Stream<List<Complaint>> watchReportedBy(String uid) {
    return _complaints
        .where('reportedBy', isEqualTo: uid)
        .snapshots()
        .map(_toList);
  }

  /// Complaints a user has supported with Me Too.
  Stream<List<Complaint>> watchSupportedBy(String uid) {
    return _complaints
        .where('supporters', arrayContains: uid)
        .snapshots()
        .map(_toList);
  }

  /// One complaint, updated live (Complaint Details).
  Stream<Complaint?> watchOne(String id) {
    return _complaints
        .doc(id)
        .snapshots()
        .map((doc) => doc.exists ? Complaint.fromDoc(doc) : null);
  }

  /// Status history of a complaint, oldest first.
  Stream<List<StatusUpdate>> watchHistory(String id) {
    return _complaints
        .doc(id)
        .collection(Collections.updates)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs.map(StatusUpdate.fromDoc).toList();
      list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return list;
    });
  }

  /// Open complaints in the same block and category as the new report.
  /// Complaints in the same room are shown first.
  Future<List<Complaint>> findSimilar(ComplaintDraft draft) async {
    final snapshot =
        await _complaints.where('block', isEqualTo: draft.block).get();
    final room = draft.room.trim().toLowerCase();

    final list = snapshot.docs
        .map(Complaint.fromDoc)
        .where((c) => c.category == draft.category && !c.isResolved)
        .toList();

    int roomRank(Complaint c) => c.room.trim().toLowerCase() == room ? 0 : 1;
    list.sort((a, b) {
      final byRoom = roomRank(a).compareTo(roomRank(b));
      if (byRoom != 0) return byRoom;
      return b.meTooCount.compareTo(a.meTooCount);
    });
    return list;
  }

  // ---------- CREATE ----------

  /// Saves a new complaint and its first status history entry.
  Future<String> create(ComplaintDraft draft, AppUser user) async {
    final ref = _complaints.doc();
    final batch = _db.batch();

    batch.set(ref, {
      ...draft.toMap(),
      'status': ComplaintStatus.pending,
      'isFaculty': user.isTeacher,
      'reportedBy': user.id,
      'reporterName': user.name,
      'supporters': <String>[],
      'meTooCount': 0,
      'adminRemark': '',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    batch.set(ref.collection(Collections.updates).doc(), {
      'oldStatus': '',
      'newStatus': ComplaintStatus.pending,
      'remark': 'Complaint submitted',
      'updatedBy': user.id,
      'updatedByName': user.name,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
    return ref.id;
  }

  // ---------- UPDATE ----------

  /// The reporter edits their complaint while it is still Pending.
  Future<void> updateDetails(String id, ComplaintDraft draft) {
    return _complaints.doc(id).update({
      ...draft.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Adds a Me Too. Returns false if the user had already supported it.
  Future<bool> addSupport(String id, String uid) {
    return _db.runTransaction<bool>((transaction) async {
      final ref = _complaints.doc(id);
      final snapshot = await transaction.get(ref);
      final supporters = List<String>.from(
        (snapshot.data()?['supporters'] as List?) ?? const [],
      );
      if (supporters.contains(uid)) return false;

      transaction.update(ref, {
        'supporters': FieldValue.arrayUnion([uid]),
        'meTooCount': FieldValue.increment(1),
      });
      return true;
    });
  }

  /// Removes the user's Me Too.
  Future<void> removeSupport(String id, String uid) {
    return _db.runTransaction<void>((transaction) async {
      final ref = _complaints.doc(id);
      final snapshot = await transaction.get(ref);
      final supporters = List<String>.from(
        (snapshot.data()?['supporters'] as List?) ?? const [],
      );
      if (!supporters.contains(uid)) return;

      transaction.update(ref, {
        'supporters': FieldValue.arrayRemove([uid]),
        'meTooCount': FieldValue.increment(-1),
      });
    });
  }

  /// Admin changes the status. Saves a history entry and notifies
  /// the reporter and everyone who supported the complaint.
  Future<void> updateStatus({
    required Complaint complaint,
    required String newStatus,
    required String remark,
    required AppUser admin,
  }) async {
    final ref = _complaints.doc(complaint.id);
    final batch = _db.batch();

    batch.update(ref, {
      'status': newStatus,
      'adminRemark': remark.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    batch.set(ref.collection(Collections.updates).doc(), {
      'oldStatus': complaint.status,
      'newStatus': newStatus,
      'remark': remark.trim(),
      'updatedBy': admin.id,
      'updatedByName': admin.name,
      'createdAt': FieldValue.serverTimestamp(),
    });

    final recipients = <String>{complaint.reportedBy, ...complaint.supporters}
      ..remove('');
    for (final uid in recipients) {
      batch.set(_db.collection(Collections.notifications).doc(), {
        'userId': uid,
        'complaintId': complaint.id,
        'title': 'Complaint $newStatus',
        'message':
            '"${complaint.title}" is now $newStatus. Remark: ${remark.trim()}',
        'status': newStatus,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }

  // ---------- DELETE ----------

  /// Deletes a complaint together with its status history.
  Future<void> delete(String id) async {
    final ref = _complaints.doc(id);
    final history = await ref.collection(Collections.updates).get();

    final batch = _db.batch();
    for (final doc in history.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(ref);
    await batch.commit();
  }
}
