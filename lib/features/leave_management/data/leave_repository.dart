import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/data/auth_repository.dart';
import '../domain/leave_application.dart';

final leaveRepositoryProvider = Provider<LeaveRepository>((ref) {
  return LeaveRepository(ref.read(firestoreProvider));
});

class LeaveRepository {
  final FirebaseFirestore _firestore;

  LeaveRepository(this._firestore);

  DocumentReference get _collegeRef =>
      _firestore.collection('colleges').doc('bmsce');

  // Submit new leave application
  Future<void> applyLeave({
    required String studentId,
    required String studentName,
    required String department,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
    String? documentUrl,
  }) async {
    await _collegeRef.collection('leave_applications').add({
      'studentId': studentId,
      'studentName': studentName,
      'department': department,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'reason': reason,
      'status': 'pending',
      'documentUrl': documentUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Stream student's own leaves history
  Stream<List<LeaveApplication>> getLeavesForStudent(String studentId) {
    return _collegeRef
        .collection('leave_applications')
        .where('studentId', isEqualTo: studentId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => LeaveApplication.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // Stream pending leaves for HOD / reviewers
  Stream<List<LeaveApplication>> getPendingLeavesForDept(String department) {
    return _collegeRef
        .collection('leave_applications')
        .where('department', isEqualTo: department)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => LeaveApplication.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // Review leave application
  Future<void> reviewLeave({
    required String leaveId,
    required String studentId,
    required String status, // 'approved', 'rejected'
    required String reviewerId,
    required String comments,
  }) async {
    final batch = _firestore.batch();

    final leaveRef = _collegeRef.collection('leave_applications').doc(leaveId);
    batch.update(leaveRef, {
      'status': status,
      'reviewerId': reviewerId,
      'reviewerComments': comments,
    });

    // Notify student
    final notifRef = _collegeRef.collection('notifications').doc();
    batch.set(notifRef, {
      'targetUserId': studentId,
      'title': 'Leave Request Updated',
      'message':
          'Your leave application has been ${status.toUpperCase()}. Comments: "$comments"',
      'type': 'leave',
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }
}
