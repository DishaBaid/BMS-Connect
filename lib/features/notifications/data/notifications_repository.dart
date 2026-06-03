import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/data/auth_repository.dart';
import '../domain/system_notification.dart';

final notificationsRepositoryProvider = Provider<NotificationsRepository>((
  ref,
) {
  return NotificationsRepository(ref.read(firestoreProvider));
});

class NotificationsRepository {
  final FirebaseFirestore _firestore;

  NotificationsRepository(this._firestore);

  DocumentReference get _collegeRef =>
      _firestore.collection('colleges').doc('bmsce');

  // Stream notifications
  Stream<List<SystemNotification>> getNotifications(String userId) {
    return _collegeRef
        .collection('notifications')
        .where('targetUserId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => SystemNotification.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // Stream unread count
  Stream<int> getUnreadCount(String userId) {
    return _collegeRef
        .collection('notifications')
        .where('targetUserId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // Mark single read
  Future<void> markAsRead(String notificationId) async {
    await _collegeRef.collection('notifications').doc(notificationId).update({
      'isRead': true,
    });
  }

  // Mark all read
  Future<void> markAllAsRead(String userId) async {
    final snapshot = await _collegeRef
        .collection('notifications')
        .where('targetUserId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .get();

    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }
}
