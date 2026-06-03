import 'package:cloud_firestore/cloud_firestore.dart';

class NoticeModel {
  final String id;
  final String title;
  final String content;
  final String category; // 'college', 'department', 'urgent'
  final String? department;
  final List<String> attachments;
  final String authorName;
  final DateTime createdAt;
  final List<String> readBy;

  NoticeModel({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    this.department,
    required this.attachments,
    required this.authorName,
    required this.createdAt,
    required this.readBy,
  });

  factory NoticeModel.fromMap(Map<String, dynamic> map, String id) {
    return NoticeModel(
      id: id,
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      category: map['category'] ?? 'college',
      department: map['department'],
      attachments: List<String>.from(map['attachments'] ?? []),
      authorName: map['authorName'] ?? 'Admin',
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      readBy: List<String>.from(map['readBy'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'category': category,
      'department': department,
      'attachments': attachments,
      'authorName': authorName,
      'createdAt': Timestamp.fromDate(createdAt),
      'readBy': readBy,
    };
  }
}
