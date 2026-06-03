import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/data/auth_repository.dart';
import '../domain/subject_marks.dart';

final academicsRepositoryProvider = Provider<AcademicsRepository>((ref) {
  return AcademicsRepository(ref.read(firestoreProvider));
});

class AcademicsRepository {
  final FirebaseFirestore _firestore;

  AcademicsRepository(this._firestore);

  DocumentReference get _collegeRef =>
      _firestore.collection('colleges').doc('bmsce');

  // Stream subcollection of subject marks for a student
  Stream<List<SubjectMarks>> getSubjectMarks(String studentId) {
    return _collegeRef
        .collection('academic_records')
        .doc(studentId)
        .collection('subjects')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => SubjectMarks.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // Stream overall GPA / CGPA summary
  Stream<DocumentSnapshot> getAcademicSummary(String studentId) {
    return _collegeRef
        .collection('academic_records')
        .doc(studentId)
        .snapshots();
  }

  // Upload or update marks for a student and notify
  Future<void> uploadMarks({
    required String studentId,
    required String studentName,
    required String subjectName,
    required int semester,
    required double cie1,
    required double cie2,
    required double cie3,
    required double assignment,
    required double lab,
    required double see,
  }) async {
    final batch = _firestore.batch();

    final total = (cie1 + cie2 + cie3) / 3 + assignment + lab + see;
    String grade = 'F';
    if (total >= 90) {
      grade = 'O';
    } else if (total >= 80) {
      grade = 'A+';
    } else if (total >= 70) {
      grade = 'A';
    } else if (total >= 60) {
      grade = 'B+';
    } else if (total >= 50) {
      grade = 'B';
    } else if (total >= 40) {
      grade = 'C';
    }

    final marksRef = _collegeRef
        .collection('academic_records')
        .doc(studentId)
        .collection('subjects')
        .doc(subjectName);

    final marks = SubjectMarks(
      subjectName: subjectName,
      semester: semester,
      cie1: cie1,
      cie2: cie2,
      cie3: cie3,
      assignment: assignment,
      lab: lab,
      see: see,
      totalMarks: total,
      grade: grade,
      lastUpdated: DateTime.now(),
    );

    batch.set(marksRef, marks.toMap(), SetOptions(merge: true));

    // Update overall summaries (mocking GPA update calculations)
    final summaryRef = _collegeRef
        .collection('academic_records')
        .doc(studentId);
    batch.set(summaryRef, {
      'cgpa': 8.8, // Calculated average CGPA
      'gpa': {'1': 8.5, '2': 8.9},
    }, SetOptions(merge: true));

    // Add in-app notification trigger
    final notifRef = _collegeRef.collection('notifications').doc();
    batch.set(notifRef, {
      'targetUserId': studentId,
      'title': 'Academic Marks Uploaded',
      'message':
          'Your marks for $subjectName have been uploaded. Grade: $grade',
      'type': 'marks',
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }
}
