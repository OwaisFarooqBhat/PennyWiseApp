enum ExpenseCategory {
  food('Food & Dining', '🍽️'),
  transportation('Transportation', '🚗'),
  shopping('Shopping', '🛍️'),
  entertainment('Entertainment', '🎬'),
  bills('Bills & Utilities', '💡'),
  travel('Travel', '✈️'),
  healthcare('Healthcare', '🏥'),
  education('Education', '📚'),
  groceries('Groceries', '🛒'),
  other('Other', '📝');

  const ExpenseCategory(this.displayName, this.icon);
  final String displayName;
  final String icon;
}

class Expense {
  final String id;
  final String creatorId;
  final String creatorEmail;
  final String creatorName;
  final String description;
  final double amount;
  final ExpenseCategory category;
  final String? notes;
  final String? groupId;
  final String? groupName;
  final List<ExpenseParticipant> participants;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Expense({
    required this.id,
    required this.creatorId,
    required this.creatorEmail,
    required this.creatorName,
    required this.description,
    required this.amount,
    required this.category,
    required this.participants,
    required this.createdAt,
    required this.updatedAt,
    this.notes,
    this.groupId,
    this.groupName,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] as String,
      creatorId: json['creatorId'] as String,
      creatorEmail: json['creatorEmail'] as String,
      creatorName: (json['creatorName'] as String?) ?? '',
      description: json['description'] as String,
      amount: (json['amount'] as num).toDouble(),
      category: ExpenseCategory.values.firstWhere(
        (cat) => cat.name == (json['category'] as String? ?? 'other'),
        orElse: () => ExpenseCategory.other,
      ),
      participants: (json['participants'] as List<dynamic>)
          .map((p) => ExpenseParticipant.fromJson(p as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      notes: json['notes'] as String?,
      groupId: json['groupId'] as String?,
      groupName: json['groupName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'creator_id': creatorId,
      'creator_email': creatorEmail,
      'creator_name': creatorName,
      'description': description,
      'amount': amount,
      'category': category.name,
      'notes': notes,
      'group_id': groupId,
      'group_name': groupName,
      'participants': participants.map((p) => p.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Calculate how much each participant owes
  double get amountPerPerson => amount / participants.length;

  // Get balance for a specific user (positive = they owe, negative = they are owed)
  double getBalanceForUser(String userId) {
    final participant = participants.firstWhere(
      (p) => p.userId == userId,
      orElse: () => throw ArgumentError('User not found in participants'),
    );
    
    if (userId == creatorId) {
      // Person who created/paid gets back (amount - their share)
      return -(amount - participant.shareAmount);
    } else {
      // Other participants owe their share
      return participant.shareAmount;
    }
  }

  Expense copyWith({
    String? id,
    String? creatorId,
    String? creatorEmail,
    String? creatorName,
    String? description,
    double? amount,
    ExpenseCategory? category,
    String? notes,
    String? groupId,
    String? groupName,
    List<ExpenseParticipant>? participants,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Expense(
      id: id ?? this.id,
      creatorId: creatorId ?? this.creatorId,
      creatorEmail: creatorEmail ?? this.creatorEmail,
      creatorName: creatorName ?? this.creatorName,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      notes: notes ?? this.notes,
      groupId: groupId ?? this.groupId,
      groupName: groupName ?? this.groupName,
      participants: participants ?? this.participants,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class ExpenseParticipant {
  final String userId;
  final String userName;
  final String userEmail;
  final double shareAmount;
  final bool isPaid;

  const ExpenseParticipant({
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.shareAmount,
    this.isPaid = false,
  });

  factory ExpenseParticipant.fromJson(Map<String, dynamic> json) {
    return ExpenseParticipant(
      userId: json['userId'] as String,
      userName: (json['userName'] as String?) ?? '',
      userEmail: json['userEmail'] as String,
      shareAmount: (json['shareAmount'] as num).toDouble(),
      isPaid: json['isPaid'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'user_name': userName,
      'user_email': userEmail,
      'share_amount': shareAmount,
      'is_paid': isPaid,
    };
  }

  ExpenseParticipant copyWith({
    String? userId,
    String? userName,
    String? userEmail,
    double? shareAmount,
    bool? isPaid,
  }) {
    return ExpenseParticipant(
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      shareAmount: shareAmount ?? this.shareAmount,
      isPaid: isPaid ?? this.isPaid,
    );
  }
}
