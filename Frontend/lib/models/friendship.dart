class Friendship {
  final String id;
  final String user1Id;
  final String user1Email;
  final String user1Name;
  final String user2Id;
  final String user2Email;
  final String user2Name;
  final DateTime createdAt;
  final double user1Balance; // Amount user1 owes to user2 (negative if user2 owes user1)
  final double user2Balance; // Amount user2 owes to user1 (negative if user1 owes user2)

  const Friendship({
    required this.id,
    required this.user1Id,
    required this.user1Email,
    required this.user1Name,
    required this.user2Id,
    required this.user2Email,
    required this.user2Name,
    required this.createdAt,
    this.user1Balance = 0.0,
    this.user2Balance = 0.0,
  });

  factory Friendship.fromJson(Map<String, dynamic> json) {
    return Friendship(
      id: json['id'] as String,
      user1Id: json['user1_id'] as String,
      user1Email: json['user1_email'] as String,
      user1Name: json['user1_name'] as String,
      user2Id: json['user2_id'] as String,
      user2Email: json['user2_email'] as String,
      user2Name: json['user2_name'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      user1Balance: (json['user1_balance'] as num?)?.toDouble() ?? 0.0,
      user2Balance: (json['user2_balance'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user1_id': user1Id,
      'user1_email': user1Email,
      'user1_name': user1Name,
      'user2_id': user2Id,
      'user2_email': user2Email,
      'user2_name': user2Name,
      'created_at': createdAt.toIso8601String(),
      'user1_balance': user1Balance,
      'user2_balance': user2Balance,
    };
  }

  // Get friend details for a specific user
  FriendInfo getFriendInfo(String currentUserId) {
    if (currentUserId == user1Id) {
      return FriendInfo(
        id: user2Id,
        email: user2Email,
        name: user2Name,
        balance: user1Balance, // How much current user owes to friend
        friendshipId: id,
      );
    } else {
      return FriendInfo(
        id: user1Id,
        email: user1Email,
        name: user1Name,
        balance: user2Balance, // How much current user owes to friend
        friendshipId: id,
      );
    }
  }

  // Get balance for a specific user
  double getBalanceForUser(String userId) {
    if (userId == user1Id) {
      return user1Balance;
    } else if (userId == user2Id) {
      return user2Balance;
    }
    return 0.0;
  }

  Friendship copyWith({
    String? id,
    String? user1Id,
    String? user1Email,
    String? user1Name,
    String? user2Id,
    String? user2Email,
    String? user2Name,
    DateTime? createdAt,
    double? user1Balance,
    double? user2Balance,
  }) {
    return Friendship(
      id: id ?? this.id,
      user1Id: user1Id ?? this.user1Id,
      user1Email: user1Email ?? this.user1Email,
      user1Name: user1Name ?? this.user1Name,
      user2Id: user2Id ?? this.user2Id,
      user2Email: user2Email ?? this.user2Email,
      user2Name: user2Name ?? this.user2Name,
      createdAt: createdAt ?? this.createdAt,
      user1Balance: user1Balance ?? this.user1Balance,
      user2Balance: user2Balance ?? this.user2Balance,
    );
  }
}

class FriendInfo {
  final String id;
  final String email;
  final String name;
  final double balance;
  final String friendshipId;

  const FriendInfo({
    required this.id,
    required this.email,
    required this.name,
    required this.balance,
    required this.friendshipId,
  });

  factory FriendInfo.fromJson(Map<String, dynamic> json) {
    return FriendInfo(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      balance: (json['balance'] as num?)?.toDouble() ?? 0.0,
      friendshipId: json['friendshipId'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'balance': balance,
      'friendshipId': friendshipId,
    };
  }

  String get initials {
    try {
      final parts = name.trim().split(' ').where((part) => part.isNotEmpty).toList();
      if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
        return '${parts[0][0].toUpperCase()}${parts[1][0].toUpperCase()}';
      } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
        return parts[0][0].toUpperCase();
      }
    } catch (e) {
      print('❌ Error getting initials from name "$name": $e');
    }
    return 'U';
  }

  String get balanceText {
    if (balance > 0) {
      return 'You owe \$${balance.toStringAsFixed(2)}';
    } else if (balance < 0) {
      return 'Owes you \$${(-balance).toStringAsFixed(2)}';
    } else {
      return 'Settled up';
    }
  }

  bool get owesYou => balance < 0;
  bool get youOwe => balance > 0;
  bool get isSettled => balance == 0;
}
