import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/data/auth_repository.dart';
import '../domain/notice_model.dart';

final noticesRepositoryProvider = Provider<NoticesRepository>((ref) {
  return NoticesRepository(ref.read(firestoreProvider));
});

class NoticesRepository {
  final FirebaseFirestore _firestore;

  NoticesRepository(this._firestore);

  DocumentReference get _collegeRef =>
      _firestore.collection('colleges').doc('bmsce');

  // Stream college notices (and optional department notices)
  Stream<List<NoticeModel>> getNotices({String? department}) {
    var query = _collegeRef
        .collection('notices')
        .orderBy('createdAt', descending: true);
    return query.snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => NoticeModel.fromMap(doc.data(), doc.id))
          .toList();
      if (department != null) {
        // Filter department-specific or general college notices
        return list
            .where((n) => n.department == null || n.department == department)
            .toList();
      }
      return list;
    });
  }

  // Create notice
  Future<void> createNotice({
    required String title,
    required String content,
    required String category,
    String? department,
    required String authorName,
    List<String> attachments = const [],
  }) async {
    await _collegeRef.collection('notices').add({
      'title': title,
      'content': content,
      'category': category,
      'department': department,
      'attachments': attachments,
      'authorName': authorName,
      'createdAt': FieldValue.serverTimestamp(),
      'readBy': [],
    });
  }

  // Mark notice as read (Read Receipt tracker)
  Future<void> markAsRead(String noticeId, String userId) async {
    await _collegeRef.collection('notices').doc(noticeId).update({
      'readBy': FieldValue.arrayUnion([userId]),
    });
  }
}
