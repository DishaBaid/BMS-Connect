class UserModel {
  final String uid;
  final String name;
  final String email;
  final String photoUrl;
  final String department;
  final int? semester;
  final String? section;
  final String primaryRole;
  final List<String> assignedRoles;
  final String approvalStatus; // 'pending', 'approved', 'rejected'
  final String? approvedBy;
  final DateTime? approvedAt;
  final DateTime createdAt;
  final String? fcmToken;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.photoUrl,
    required this.department,
    this.semester,
    this.section,
    required this.primaryRole,
    required this.assignedRoles,
    required this.approvalStatus,
    this.approvedBy,
    this.approvedAt,
    required this.createdAt,
    this.fcmToken,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      uid: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      department: map['department'] ?? '',
      semester: map['semester'],
      section: map['section'],
      primaryRole: map['primaryRole'] ?? 'student',
      assignedRoles: List<String>.from(map['assignedRoles'] ?? []),
      approvalStatus: map['approvalStatus'] ?? 'pending',
      approvedBy: map['approvedBy'],
      approvedAt: map['approvedAt'] != null
          ? (map['approvedAt'] as dynamic).toDate()
          : null,
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as dynamic).toDate()
          : DateTime.now(),
      fcmToken: map['fcmToken'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'department': department,
      'semester': semester,
      'section': section,
      'primaryRole': primaryRole,
      'assignedRoles': assignedRoles,
      'approvalStatus': approvalStatus,
      'approvedBy': approvedBy,
      'approvedAt': approvedAt,
      'createdAt': createdAt,
      'fcmToken': fcmToken,
    };
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? photoUrl,
    String? department,
    int? semester,
    String? section,
    String? primaryRole,
    List<String>? assignedRoles,
    String? approvalStatus,
    String? approvedBy,
    DateTime? approvedAt,
    DateTime? createdAt,
    String? fcmToken,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      department: department ?? this.department,
      semester: semester ?? this.semester,
      section: section ?? this.section,
      primaryRole: primaryRole ?? this.primaryRole,
      assignedRoles: assignedRoles ?? this.assignedRoles,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      approvedBy: approvedBy ?? this.approvedBy,
      approvedAt: approvedAt ?? this.approvedAt,
      createdAt: createdAt ?? this.createdAt,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }
}
