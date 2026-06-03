import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/user_model.dart';
import '../domain/role_request_model.dart';

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository(ref.read(firestoreProvider));
});

class AdminRepository {
  final FirebaseFirestore _firestore;

  AdminRepository(this._firestore);

  DocumentReference get _collegeRef =>
      _firestore.collection('colleges').doc('bmsce');

  // Fetch pending registration users
  Stream<List<UserModel>> getPendingRegistrations() {
    return _collegeRef
        .collection('users')
        .where('approvalStatus', isEqualTo: 'pending')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => UserModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // Action registrations
  Future<void> reviewRegistration(
    String userId,
    String status,
    String reviewerId,
  ) async {
    final batch = _firestore.batch();

    final userDocRef = _collegeRef.collection('users').doc(userId);
    batch.update(userDocRef, {
      'approvalStatus': status,
      'approvedBy': reviewerId,
      'approvedAt': FieldValue.serverTimestamp(),
    });

    // Create Audit Log
    final logDocRef = _collegeRef.collection('audit_logs').doc();
    batch.set(logDocRef, {
      'action': status == 'approved'
          ? 'approve_registration'
          : 'reject_registration',
      'actorId': reviewerId,
      'targetUserId': userId,
      'timestamp': FieldValue.serverTimestamp(),
      'details': {'status': status},
    });

    await batch.commit();
  }

  // Custom roles request handling
  Stream<List<RoleRequestModel>> getPendingRoleRequests() {
    return _collegeRef
        .collection('role_requests')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => RoleRequestModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> submitRoleRequest({
    required String userId,
    required String userName,
    required String role,
    required String justification,
  }) async {
    await _collegeRef.collection('role_requests').add({
      'userId': userId,
      'userName': userName,
      'requestedRole': role,
      'justification': justification,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> reviewRoleRequest(
    RoleRequestModel request,
    String status,
    String reviewerId,
    String? notes,
  ) async {
    final batch = _firestore.batch();

    final requestDocRef = _collegeRef
        .collection('role_requests')
        .doc(request.id);
    batch.update(requestDocRef, {
      'status': status,
      'reviewedBy': reviewerId,
      'reviewNotes': notes,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    if (status == 'approved') {
      final userDocRef = _collegeRef.collection('users').doc(request.userId);
      batch.update(userDocRef, {
        'assignedRoles': FieldValue.arrayUnion([request.requestedRole]),
      });
    }

    // Create Audit Log
    final logDocRef = _collegeRef.collection('audit_logs').doc();
    batch.set(logDocRef, {
      'action': status == 'approved' ? 'approve_role' : 'reject_role',
      'actorId': reviewerId,
      'targetUserId': request.userId,
      'timestamp': FieldValue.serverTimestamp(),
      'details': {
        'role': request.requestedRole,
        'request_id': request.id,
        'notes': notes,
      },
    });

    await batch.commit();
  }
}
