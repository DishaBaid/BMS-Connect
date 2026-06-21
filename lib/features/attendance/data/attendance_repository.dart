import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/user_model.dart';
import '../domain/attendance_record.dart';

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepository(ref.read(firestoreProvider));
});

class AttendanceRepository {
  final FirebaseFirestore _firestore;

  AttendanceRepository(this._firestore);

  DocumentReference get _collegeRef =>
      _firestore.collection('colleges').doc('bmsce');

  Future<List<UserModel>> getStudentsByClass({
    required String department,
    required int semester,
    required String section,
  }) async {
    try {
      final querySnapshot = await _collegeRef
          .collection('users')
          .where('primaryRole', isEqualTo: 'student')
          .where('department', isEqualTo: department)
          .where('semester', isEqualTo: semester)
          .where('section', isEqualTo: section)
          .where('approvalStatus', isEqualTo: 'approved')
          .get();

      if (querySnapshot.docs.isEmpty) {
        // Return realistic mock student data for BMS College of Engineering if Firestore is not yet populated
        print('DEBUG: No student records found in Firestore. Loading fallback mock demo data.');
        return [
          UserModel(
            uid: 'student_daksh',
            name: 'Daksh Singh',
            email: 'daksh.singh@bmsce.ac.in',
            photoUrl: '',
            department: 'CSE',
            semester: 4,
            section: 'CSE-A',
            primaryRole: 'student',
            assignedRoles: ['student'],
            approvalStatus: 'approved',
            createdAt: DateTime.now(),
          ),
          UserModel(
            uid: 'student_disha',
            name: 'Disha Baid',
            email: 'disha.baid@bmsce.ac.in',
            photoUrl: '',
            department: 'ISE',
            semester: 4,
            section: 'ISE-A',
            primaryRole: 'student',
            assignedRoles: ['student'],
            approvalStatus: 'approved',
            createdAt: DateTime.now(),
          ),
          UserModel(
            uid: 'student_chinmayi',
            name: 'Chinmayi L C',
            email: 'chinmayi.lc@bmsce.ac.in',
            photoUrl: '',
            department: 'ECE',
            semester: 4,
            section: 'ECE-A',
            primaryRole: 'student',
            assignedRoles: ['student'],
            approvalStatus: 'approved',
            createdAt: DateTime.now(),
          ),
          UserModel(
            uid: 'student_dhruv',
            name: 'Dhruv Kumar Sharma',
            email: 'dhruv.sharma@bmsce.ac.in',
            photoUrl: '',
            department: 'CSE',
            semester: 4,
            section: 'CSE-B',
            primaryRole: 'student',
            assignedRoles: ['student'],
            approvalStatus: 'approved',
            createdAt: DateTime.now(),
          ),
        ].where((student) => 
          student.department == department && 
          student.section == section
        ).toList();
      }

      return querySnapshot.docs
          .map((doc) => UserModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      print('ERROR: getStudentsByClass failed: $e');
      return [];
    }
  }

  // Submit attendance and trigger notifications instantly
  Future<void> submitAttendance({
    required String department,
    required int semester,
    required String section,
    required String subject,
    required String teacherId,
    required List<String> presentStudentIds,
    required List<String> absentStudentIds,
  }) async {
    final batch = _firestore.batch();

    final attendanceDocId =
        '${department}_${semester}_${section}_${subject.replaceAll(" ", "_")}_${DateTime.now().millisecondsSinceEpoch}';
    final attendanceRef = _collegeRef
        .collection('attendance')
        .doc(attendanceDocId);

    final record = AttendanceRecord(
      id: attendanceDocId,
      department: department,
      semester: semester,
      section: section,
      subject: subject,
      date: DateTime.now(),
      markedBy: teacherId,
      presentStudents: presentStudentIds,
      absentStudents: absentStudentIds,
    );

    batch.set(attendanceRef, record.toMap());

    // Setup direct notification triggers in batch
    for (final studentId in presentStudentIds) {
      final notifRef = _collegeRef.collection('notifications').doc();
      batch.set(notifRef, {
        'targetUserId': studentId,
        'title': 'Attendance Marked',
        'message': 'You were marked PRESENT in $subject.',
        'type': 'attendance',
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    for (final studentId in absentStudentIds) {
      final notifRef = _collegeRef.collection('notifications').doc();
      batch.set(notifRef, {
        'targetUserId': studentId,
        'title': 'Attendance Marked',
        'message': 'You were marked ABSENT in $subject.',
        'type': 'attendance',
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }

  // Query subject-wise attendance logs for a student
  Stream<List<AttendanceRecord>> getAttendanceForStudent(String studentId) {
    return _collegeRef
        .collection('attendance')
        .where('presentStudents', arrayContains: studentId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AttendanceRecord.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // Helper to also fetch general logs where student was absent
  Stream<List<AttendanceRecord>> getAbsencesForStudent(String studentId) {
    return _collegeRef
        .collection('attendance')
        .where('absentStudents', arrayContains: studentId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AttendanceRecord.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }
}
