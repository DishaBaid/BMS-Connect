import 'package:cloud_firestore/cloud_firestore.dart';

class LeaveApplication {
  final String id;
  final String studentId;
  final String studentName;
  final String department;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
  final String status; // 'pending', 'approved', 'rejected'
  final String? documentUrl;
  final String? reviewerId;
  final String? reviewerComments;
  final DateTime createdAt;

  LeaveApplication({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.department,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
    this.documentUrl,
    this.reviewerId,
    this.reviewerComments,
    required this.createdAt,
  });

  factory LeaveApplication.fromMap(Map<String, dynamic> map, String id) {
    return LeaveApplication(
      id: id,
      studentId: map['studentId'] ?? '',
      studentName: map['studentName'] ?? '',
      department: map['department'] ?? '',
      startDate: map['startDate'] != null
          ? (map['startDate'] as Timestamp).toDate()
          : DateTime.now(),
      endDate: map['endDate'] != null
          ? (map['endDate'] as Timestamp).toDate()
          : DateTime.now(),
      reason: map['reason'] ?? '',
      status: map['status'] ?? 'pending',
      documentUrl: map['documentUrl'],
      reviewerId: map['reviewerId'],
      reviewerComments: map['reviewerComments'],
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'studentId': studentId,
      'studentName': studentName,
      'department': department,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'reason': reason,
      'status': status,
      'documentUrl': documentUrl,
      'reviewerId': reviewerId,
      'reviewerComments': reviewerComments,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
