import 'package:cloud_firestore/cloud_firestore.dart';

class SubjectMarks {
  final String subjectName;
  final int semester;
  final double cie1;
  final double cie2;
  final double cie3;
  final double assignment;
  final double lab;
  final double see;
  final double totalMarks;
  final String grade;
  final DateTime lastUpdated;

  SubjectMarks({
    required this.subjectName,
    required this.semester,
    required this.cie1,
    required this.cie2,
    required this.cie3,
    required this.assignment,
    required this.lab,
    required this.see,
    required this.totalMarks,
    required this.grade,
    required this.lastUpdated,
  });

  factory SubjectMarks.fromMap(Map<String, dynamic> map, String id) {
    return SubjectMarks(
      subjectName: id,
      semester: map['semester'] ?? 1,
      cie1: (map['cie1'] ?? 0.0) as double,
      cie2: (map['cie2'] ?? 0.0) as double,
      cie3: (map['cie3'] ?? 0.0) as double,
      assignment: (map['assignment'] ?? 0.0) as double,
      lab: (map['lab'] ?? 0.0) as double,
      see: (map['see'] ?? 0.0) as double,
      totalMarks: (map['totalMarks'] ?? 0.0) as double,
      grade: map['grade'] ?? 'F',
      lastUpdated: map['lastUpdated'] != null
          ? (map['lastUpdated'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'semester': semester,
      'cie1': cie1,
      'cie2': cie2,
      'cie3': cie3,
      'assignment': assignment,
      'lab': lab,
      'see': see,
      'totalMarks': totalMarks,
      'grade': grade,
      'lastUpdated': Timestamp.fromDate(lastUpdated),
    };
  }
}
