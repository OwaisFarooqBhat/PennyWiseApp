class Group {
  final String id;
  final String name;
  final String? description;
  final String creatorId;
  final String creatorName;
  final List<GroupMember> members;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Group({
    required this.id,
    required this.name,
    this.description,
    required this.creatorId,
    required this.creatorName,
    required this.members,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Group.fromJson(Map<String, dynamic> json) {
    return Group(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      creatorId: json['creatorId'] as String,
      creatorName: (json['creatorName'] as String?) ?? '',
      members: (json['members'] as List?)
          ?.map((m) => GroupMember.fromJson(m))
          .toList() ?? [],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'creator_id': creatorId,
      'creator_name': creatorName,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  int get memberCount => members.length;
}

class GroupMember {
  final String id;
  final String groupId;
  final String userId;
  final String userEmail;
  final String userName;
  final DateTime joinedAt;

  const GroupMember({
    required this.id,
    required this.groupId,
    required this.userId,
    required this.userEmail,
    required this.userName,
    required this.joinedAt,
  });

  factory GroupMember.fromJson(Map<String, dynamic> json) {
    return GroupMember(
      id: json['id'] ?? json['userId'] ?? '',
      groupId: json['groupId'] ?? '',
      userId: json['userId'] as String,
      userEmail: (json['userEmail'] as String?) ?? '',
      userName: (json['userName'] as String?) ?? '',
      joinedAt: json['joinedAt'] != null ? DateTime.parse(json['joinedAt']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'group_id': groupId,
      'user_id': userId,
      'user_email': userEmail,
      'user_name': userName,
      'joined_at': joinedAt.toIso8601String(),
    };
  }
}
