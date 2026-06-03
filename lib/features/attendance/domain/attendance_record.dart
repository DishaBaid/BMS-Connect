import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceRecord {
  final String id;
  final String department;
  final int semester;
  final String section;
  final String subject;
  final DateTime date;
  final String markedBy;
  final List<String> presentStudents;
  final List<String> absentStudents;

  AttendanceRecord({
    required this.id,
    required this.department,
    required this.semester,
    required this.section,
    required this.subject,
    required this.date,
    required this.markedBy,
    required this.presentStudents,
    required this.absentStudents,
  });

  factory AttendanceRecord.fromMap(Map<String, dynamic> map, String id) {
    return AttendanceRecord(
      id: id,
      department: map['department'] ?? '',
      semester: map['semester'] ?? 1,
      section: map['section'] ?? '',
      subject: map['subject'] ?? '',
      date: map['date'] != null
          ? (map['date'] as Timestamp).toDate()
          : DateTime.now(),
      markedBy: map['markedBy'] ?? '',
      presentStudents: List<String>.from(map['presentStudents'] ?? []),
      absentStudents: List<String>.from(map['absentStudents'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'department': department,
      'semester': semester,
      'section': section,
      'subject': subject,
      'date': Timestamp.fromDate(date),
      'markedBy': markedBy,
      'presentStudents': presentStudents,
      'absentStudents': absentStudents,
    };
  }
}
