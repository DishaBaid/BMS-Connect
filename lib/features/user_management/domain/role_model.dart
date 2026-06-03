class RoleModel {
  final String id;
  final String name;
  final bool isCustom;
  final String description;
  final List<String> permissions;

  RoleModel({
    required this.id,
    required this.name,
    required this.isCustom,
    required this.description,
    required this.permissions,
  });

  factory RoleModel.fromMap(Map<String, dynamic> map, String id) {
    return RoleModel(
      id: id,
      name: map['name'] ?? '',
      isCustom: map['isCustom'] ?? false,
      description: map['description'] ?? '',
      permissions: List<String>.from(map['permissions'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'isCustom': isCustom,
      'description': description,
      'permissions': permissions,
    };
  }
}
