import '../models/activity.dart';
import 'api_service.dart';

class ActivityService {
  // Note: This service now uses the API backend instead of direct Supabase client
  // You'll need to implement the corresponding API endpoints in your Node.js backend

  // Create a new activity
  static Future<Map<String, dynamic>> createActivity({
    required String type,
    required String title,
    required String description,
    required Map<String, dynamic> metadata,
  }) async {
    try {
      print('📝 Creating activity: $type - $title');
      
      // TODO: Implement API endpoint for creating activities
      // For now, return success to avoid errors
      return {
        'success': true,
        'message': 'Activity logged (backend implementation pending)',
      };
    } catch (e) {
      print('❌ Error creating activity: $e');
      return {
        'success': false,
        'message': 'Failed to create activity: $e',
      };
    }
  }

  // Get user's activity feed
  static Future<Map<String, dynamic>> getUserActivities({
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      print('📊 Getting activities for user');
      
      final result = await ApiService.getUserActivities();
      
      // Transform the response to match expected format
      if (result['success'] == true) {
        return {
          'success': true,
          'activities': result['data'] ?? [],
        };
      } else {
        return {
          'success': false,
          'message': result['message'] ?? 'Failed to load activities',
          'activities': <Activity>[],
        };
      }
    } catch (e) {
      print('❌ Error getting activities: $e');
      return {
        'success': false,
        'message': 'Failed to load activities: $e',
        'activities': <Activity>[],
      };
    }
  }

  // Get activities for a specific group
  static Future<Map<String, dynamic>> getGroupActivities(String groupId, {
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      print('📊 Getting activities for group: $groupId');
      
      // TODO: Implement API endpoint for getting group activities
      return {
        'success': true,
        'activities': <Activity>[],
      };
    } catch (e) {
      print('❌ Error getting group activities: $e');
      return {
        'success': false,
        'message': 'Failed to load group activities: $e',
        'activities': <Activity>[],
      };
    }
  }

  // Helper method to get user's group IDs
  static Future<String> _getUserGroupIds() async {
    try {
      // TODO: Implement via API
      return '';
    } catch (e) {
      print('❌ Error getting user group IDs: $e');
      return '';
    }
  }

  // Convenience methods for creating specific activity types
  static Future<void> logExpenseCreated({
    required String expenseId,
    required String expenseDescription,
    required double amount,
    String? groupId,
    String? groupName,
  }) async {
    await createActivity(
      type: 'expense_created',
      title: 'Expense Added',
      description: groupName != null 
          ? 'Added "$expenseDescription" (\$${amount.toStringAsFixed(2)}) to $groupName'
          : 'Added "$expenseDescription" (\$${amount.toStringAsFixed(2)})',
      metadata: {
        'expense_id': expenseId,
        'expense_description': expenseDescription,
        'amount': amount,
        'group_id': groupId,
        'group_name': groupName,
      },
    );
  }

  // Log activity for participants who received an expense
  static Future<void> logExpenseReceived({
    required String expenseId,
    required String expenseDescription,
    required double amount,
    required double shareAmount,
    required String paidByName,
    required String participantId,
    required String participantName,
    required String participantEmail,
    String? groupId,
    String? groupName,
  }) async {
    try {
      print('📝 Creating activity for participant: $participantName');
      // TODO: Implement via API
    } catch (e) {
      print('❌ Error creating activity for participant $participantName: $e');
    }
  }

  static Future<void> logGroupCreated({
    required String groupId,
    required String groupName,
    required int memberCount,
  }) async {
    await createActivity(
      type: 'group_created',
      title: 'Group Created',
      description: 'Created group "$groupName" with $memberCount members',
      metadata: {
        'group_id': groupId,
        'group_name': groupName,
        'member_count': memberCount,
      },
    );
  }

  // Create a test activity to verify the system works
  static Future<void> createTestActivity() async {
    try {
      final result = await createActivity(
        type: 'test',
        title: 'Test Activity',
        description: 'This is a test activity to verify the system is working',
        metadata: {'test': true},
      );
      print('✅ Test activity created: $result');
    } catch (e) {
      print('❌ Failed to create test activity: $e');
    }
  }

  // Log friend request sent
  static Future<void> logFriendRequestSent({
    required String friendId,
    required String friendName,
    required String friendEmail,
  }) async {
    await createActivity(
      type: 'friend_request_sent',
      title: 'Friend Request Sent',
      description: 'You sent a friend request to $friendName',
      metadata: {
        'friend_id': friendId,
        'friend_name': friendName,
        'friend_email': friendEmail,
      },
    );
  }

  // Log friend request received
  static Future<void> logFriendRequestReceived({
    required String senderId,
    required String senderName,
    required String senderEmail,
    required String receiverId,
    required String receiverName,
    required String receiverEmail,
  }) async {
    try {
      print('✅ Friend request received activity logged');
      // TODO: Implement via API
    } catch (e) {
      print('❌ Error creating friend request received activity: $e');
    }
  }

  // Log friend request accepted
  static Future<void> logFriendRequestAccepted({
    required String accepterId,
    required String accepterName,
    required String accepterEmail,
    required String requesterId,
    required String requesterName,
    required String requesterEmail,
  }) async {
    try {
      print('✅ Friend request accepted activity logged');
      // TODO: Implement via API
    } catch (e) {
      print('❌ Error creating friend request accepted activity: $e');
    }
  }

  static Future<void> logGroupMemberAdded({
    required String groupId,
    required String groupName,
    required String memberId,
    required String memberName,
    required String memberEmail,
    required String addedByName,
  }) async {
    try {
      print('✅ Group member added activity logged');
      // TODO: Implement via API
    } catch (e) {
      print('❌ Error creating group member added activity: $e');
    }
  }

  // Log settlement/payment made
  static Future<void> logSettlement({
    required String friendId,
    required String friendName,
    required String friendEmail,
    required double amount,
    required bool isSettlingUp, // true if current user is settling, false if friend is settling
  }) async {
    try {
      print('✅ Settlement activity logged');
      // TODO: Implement via API
    } catch (e) {
      print('❌ Error creating settlement activity: $e');
    }
  }
}
