class Activity {
  final String id;
  final String type; // expense_created, group_created, friend_added, payment_made, etc.
  final String title;
  final String description;
  final String userId;
  final String userName;
  final String userEmail;
  final Map<String, dynamic> metadata; // Additional data specific to activity type
  final DateTime createdAt;

  const Activity({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.metadata,
    required this.createdAt,
  });

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id'] as String,
      type: json['type'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      userId: json['user_id'] as String,
      userName: json['user_name'] ?? '',
      userEmail: json['user_email'] ?? '',
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'description': description,
      'user_id': userId,
      'user_name': userName,
      'user_email': userEmail,
      'metadata': metadata,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Helper methods for different activity types
  bool get isExpenseActivity => type.startsWith('expense_');
  bool get isGroupActivity => type.startsWith('group_');
  bool get isFriendActivity => type.startsWith('friend_');
  bool get isPaymentActivity => type.startsWith('payment_');

  String get iconName {
    switch (type) {
      case 'expense_created':
        return 'receipt_long';
      case 'expense_updated':
        return 'edit';
      case 'expense_deleted':
        return 'delete';
      case 'group_created':
        return 'group_add';
      case 'group_updated':
        return 'edit';
      case 'group_member_added':
        return 'person_add';
      case 'group_member_removed':
        return 'person_remove';
      case 'friend_added':
        return 'person_add';
      case 'friend_removed':
        return 'person_remove';
      case 'payment_made':
        return 'payment';
      case 'payment_received':
        return 'account_balance_wallet';
      default:
        return 'notifications';
    }
  }

  String get colorCode {
    switch (type) {
      case 'expense_created':
      case 'expense_updated':
        return '#20B2AA'; // Teal
      case 'expense_deleted':
        return '#FF6B6B'; // Red
      case 'group_created':
      case 'group_updated':
      case 'group_member_added':
        return '#51CF66'; // Green
      case 'group_member_removed':
        return '#FF8C42'; // Orange
      case 'friend_added':
        return '#4299E1'; // Blue
      case 'friend_removed':
        return '#FF6B6B'; // Red
      case 'payment_made':
      case 'payment_received':
        return '#9F7AEA'; // Purple
      default:
        return '#8E8E93'; // Gray
    }
  }

  // Factory methods for creating specific activity types
  static Activity expenseCreated({
    required String id,
    required String userId,
    required String userName,
    required String userEmail,
    required String expenseId,
    required String expenseDescription,
    required double amount,
    required String? groupName,
    required DateTime createdAt,
  }) {
    return Activity(
      id: id,
      type: 'expense_created',
      title: 'Expense Added',
      description: groupName != null 
          ? '$userName added "$expenseDescription" (\$${amount.toStringAsFixed(2)}) to $groupName'
          : '$userName added "$expenseDescription" (\$${amount.toStringAsFixed(2)})',
      userId: userId,
      userName: userName,
      userEmail: userEmail,
      metadata: {
        'expense_id': expenseId,
        'expense_description': expenseDescription,
        'amount': amount,
        'group_name': groupName,
      },
      createdAt: createdAt,
    );
  }

  static Activity groupCreated({
    required String id,
    required String userId,
    required String userName,
    required String userEmail,
    required String groupId,
    required String groupName,
    required int memberCount,
    required DateTime createdAt,
  }) {
    return Activity(
      id: id,
      type: 'group_created',
      title: 'Group Created',
      description: '$userName created group "$groupName" with $memberCount members',
      userId: userId,
      userName: userName,
      userEmail: userEmail,
      metadata: {
        'group_id': groupId,
        'group_name': groupName,
        'member_count': memberCount,
      },
      createdAt: createdAt,
    );
  }

  static Activity friendAdded({
    required String id,
    required String userId,
    required String userName,
    required String userEmail,
    required String friendId,
    required String friendName,
    required DateTime createdAt,
  }) {
    return Activity(
      id: id,
      type: 'friend_added',
      title: 'Friend Added',
      description: '$userName and $friendName are now friends',
      userId: userId,
      userName: userName,
      userEmail: userEmail,
      metadata: {
        'friend_id': friendId,
        'friend_name': friendName,
      },
      createdAt: createdAt,
    );
  }

  static Activity paymentMade({
    required String id,
    required String userId,
    required String userName,
    required String userEmail,
    required String expenseId,
    required String expenseDescription,
    required double amount,
    required DateTime createdAt,
  }) {
    return Activity(
      id: id,
      type: 'payment_made',
      title: 'Payment Made',
      description: '$userName paid \$${amount.toStringAsFixed(2)} for "$expenseDescription"',
      userId: userId,
      userName: userName,
      userEmail: userEmail,
      metadata: {
        'expense_id': expenseId,
        'expense_description': expenseDescription,
        'amount': amount,
      },
      createdAt: createdAt,
    );
  }
}
