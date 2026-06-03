import 'package:cloud_firestore/cloud_firestore.dart';

class SystemNotification {
  final String id;
  final String targetUserId;
  final String title;
  final String message;
  final String type; // 'attendance', 'marks', 'leave', etc.
  final bool isRead;
  final DateTime createdAt;

  SystemNotification({
    required this.id,
    required this.targetUserId,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
  });

  factory SystemNotification.fromMap(Map<String, dynamic> map, String id) {
    return SystemNotification(
      id: id,
      targetUserId: map['targetUserId'] ?? '',
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      type: map['type'] ?? 'general',
      isRead: map['isRead'] ?? false,
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}
