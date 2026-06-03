import 'package:cloud_firestore/cloud_firestore.dart';

class RoleRequestModel {
  final String id;
  final String userId;
  final String userName;
  final String requestedRole;
  final String justification;
  final String status; // 'pending', 'approved', 'rejected'
  final String? reviewedBy;
  final String? reviewNotes;
  final DateTime createdAt;
  final DateTime updatedAt;

  RoleRequestModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.requestedRole,
    required this.justification,
    required this.status,
    this.reviewedBy,
    this.reviewNotes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RoleRequestModel.fromMap(Map<String, dynamic> map, String id) {
    return RoleRequestModel(
      id: id,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      requestedRole: map['requestedRole'] ?? '',
      justification: map['justification'] ?? '',
      status: map['status'] ?? 'pending',
      reviewedBy: map['reviewedBy'],
      reviewNotes: map['reviewNotes'],
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'requestedRole': requestedRole,
      'justification': justification,
      'status': status,
      'reviewedBy': reviewedBy,
      'reviewNotes': reviewNotes,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
