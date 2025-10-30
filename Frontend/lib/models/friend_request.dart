class FriendRequest {
  final String id;
  final String senderId;
  final String senderEmail;
  final String senderName;
  final String? receiverId;
  final String receiverEmail;
  final String receiverName;
  final FriendRequestStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const FriendRequest({
    required this.id,
    required this.senderId,
    required this.senderEmail,
    required this.senderName,
    this.receiverId,
    required this.receiverEmail,
    required this.receiverName,
    required this.status,
    required this.createdAt,
    this.updatedAt,
  });

  factory FriendRequest.fromJson(Map<String, dynamic> json) {
    try {
      print('🔍 DEBUG FriendRequest.fromJson: Input data: $json');
      
      final id = json['id'] as String;
      final senderId = json['sender_id'] as String;
      final senderEmail = json['sender_email'] as String;
      final senderName = json['sender_name'] as String;
      final receiverId = json['receiver_id'] as String?;
      final receiverEmail = json['receiver_email'] as String;
      final receiverName = json['receiver_name'] as String;
      
      print('🔍 DEBUG: Basic fields parsed successfully');
      print('🔍 DEBUG: senderName="$senderName", receiverName="$receiverName"');
      
      final statusString = json['status'] as String;
      print('🔍 DEBUG: Status string from DB: "$statusString"');
      
      final status = FriendRequestStatus.values.firstWhere(
        (e) {
          final enumString = e.toString();
          final parts = enumString.split('.');
          final statusName = parts.isNotEmpty ? parts.last : enumString;
          print('🔍 DEBUG: Comparing "$statusName" with "$statusString"');
          return statusName == statusString;
        },
        orElse: () {
          print('🔍 DEBUG: Status not found, defaulting to pending');
          return FriendRequestStatus.pending;
        },
      );
      
      print('🔍 DEBUG: Status parsed successfully: $status');
      
      final createdAtString = json['created_at'] as String;
      final createdAt = DateTime.parse(createdAtString);
      
      final updatedAt = json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'] as String)
          : null;
      
      print('🔍 DEBUG: All fields parsed successfully, creating FriendRequest object');
      
      return FriendRequest(
        id: id,
        senderId: senderId,
        senderEmail: senderEmail,
        senderName: senderName,
        receiverId: receiverId,
        receiverEmail: receiverEmail,
        receiverName: receiverName,
        status: status,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
    } catch (e, stackTrace) {
      print('❌ CRITICAL ERROR in FriendRequest.fromJson: $e');
      print('❌ Input JSON: $json');
      print('❌ Stack trace: $stackTrace');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender_id': senderId,
      'sender_email': senderEmail,
      'sender_name': senderName,
      'receiver_id': receiverId,
      'receiver_email': receiverEmail,
      'receiver_name': receiverName,
      'status': () {
        final enumString = status.toString();
        final parts = enumString.split('.');
        return parts.isNotEmpty ? parts.last : enumString;
      }(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  FriendRequest copyWith({
    String? id,
    String? senderId,
    String? senderEmail,
    String? senderName,
    String? receiverId,
    String? receiverEmail,
    String? receiverName,
    FriendRequestStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FriendRequest(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      senderEmail: senderEmail ?? this.senderEmail,
      senderName: senderName ?? this.senderName,
      receiverId: receiverId ?? this.receiverId,
      receiverEmail: receiverEmail ?? this.receiverEmail,
      receiverName: receiverName ?? this.receiverName,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

enum FriendRequestStatus {
  pending,
  accepted,
  declined,
  cancelled,
}

extension FriendRequestStatusExtension on FriendRequestStatus {
  String get displayName {
    switch (this) {
      case FriendRequestStatus.pending:
        return 'Pending';
      case FriendRequestStatus.accepted:
        return 'Accepted';
      case FriendRequestStatus.declined:
        return 'Declined';
      case FriendRequestStatus.cancelled:
        return 'Cancelled';
    }
  }

  bool get isPending => this == FriendRequestStatus.pending;
  bool get isAccepted => this == FriendRequestStatus.accepted;
  bool get isDeclined => this == FriendRequestStatus.declined;
  bool get isCancelled => this == FriendRequestStatus.cancelled;
}
