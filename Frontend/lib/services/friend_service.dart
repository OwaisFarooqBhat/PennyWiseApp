import 'api_service.dart';

class FriendService {

  // Search for users by email
  static Future<Map<String, dynamic>> searchUserByEmail(String email) async {
    try {
      print('🔍 Searching for user with email: $email');
      
      // Check if user is logged in first
      final isLoggedIn = await ApiService.isLoggedIn();
      if (!isLoggedIn) {
        print('❌ User not logged in - cannot search for friends');
        return {
          'success': false,
          'message': 'Please log in to search for friends',
        };
      }
      
      final response = await ApiService.searchUserByEmail(email);
      print('📝 API Response: $response');
      
      if (response['success'] == true) {
        return {
          'success': true,
          'user': response['data'],
        };
      } else {
        return {
          'success': false,
          'message': response['message'] ?? 'User not found',
        };
      }
    } catch (e) {
      print('❌ Error searching for user: $e');
      
      // Check if it's an authentication error
      if (e.toString().contains('401') || e.toString().contains('Access token')) {
        return {
          'success': false,
          'message': 'Please log in again to search for friends',
        };
      }
      
      return {
        'success': false,
        'message': 'Failed to search for user: ${e.toString()}',
      };
    }
  }

  // Search for users by phone number
  static Future<Map<String, dynamic>> searchUserByPhone(String phone) async {
    try {
      print('🔍 Searching for user with phone: $phone');
      
      // Check if user is logged in first
      final isLoggedIn = await ApiService.isLoggedIn();
      if (!isLoggedIn) {
        print('❌ User not logged in - cannot search for friends');
        return {
          'success': false,
          'message': 'Please log in to search for friends',
        };
      }
      
      final response = await ApiService.searchUserByPhone(phone);
      print('📝 API Response: $response');
      
      if (response['success'] == true) {
        return {
          'success': true,
          'user': response['data'],
        };
      } else {
        return {
          'success': false,
          'message': response['message'] ?? 'User not found',
        };
      }
    } catch (e) {
      print('❌ Error searching for user by phone: $e');
      
      // Check if it's an authentication error
      if (e.toString().contains('401') || e.toString().contains('Access token')) {
        return {
          'success': false,
          'message': 'Please log in again to search for friends',
        };
      }
      
      return {
        'success': false,
        'message': 'Failed to search for user: ${e.toString()}',
      };
    }
  }

  // Send friend request
  static Future<Map<String, dynamic>> sendFriendRequest(String receiverEmail) async {
    try {
      print('📤 Sending friend request to $receiverEmail');
      final response = await ApiService.sendFriendRequest(receiverEmail);
      return response;
    } catch (e) {
      print('❌ Error sending friend request: $e');
      
      String errorMessage = e.toString();
      
      // Handle specific error cases
      if (errorMessage.contains('409') || errorMessage.contains('already sent')) {
        errorMessage = 'Friend request already sent to this user';
      } else if (errorMessage.contains('already friends')) {
        errorMessage = 'You are already friends with this user';
      } else if (errorMessage.contains('cannot add yourself')) {
        errorMessage = 'You cannot add yourself as a friend';
      } else if (errorMessage.contains('not found')) {
        errorMessage = 'User not found with this email address';
      }
      
      return {
        'success': false,
        'message': errorMessage,
      };
    }
  }

  // Get pending friend requests (received)
  static Future<Map<String, dynamic>> getPendingRequests() async {
    try {
      print('📥 Getting pending requests');
      final response = await ApiService.getPendingRequests();
      if (response['success'] == true) {
        return {
          'success': true,
          'requests': response['data'],
        };
      } else {
        return {
          'success': false,
          'message': response['message'] ?? 'Failed to get pending requests',
        };
      }
    } catch (e) {
      print('❌ Error getting pending requests: $e');
      return {
        'success': false,
        'message': 'Failed to get pending requests: ${e.toString()}',
      };
    }
  }

  // Accept friend request
  static Future<Map<String, dynamic>> acceptFriendRequest(String requestId) async {
    try {
      print('✅ Accepting friend request: $requestId');
      return await ApiService.acceptFriendRequest(requestId);
    } catch (e) {
      print('❌ Error accepting friend request: $e');
      return {
        'success': false,
        'message': 'Failed to accept friend request: ${e.toString()}',
      };
    }
  }

  // Decline friend request
  static Future<Map<String, dynamic>> declineFriendRequest(String requestId) async {
    try {
      print('❌ Declining friend request: $requestId');
      return await ApiService.declineFriendRequest(requestId);
    } catch (e) {
      print('❌ Error declining friend request: $e');
      return {
        'success': false,
        'message': 'Failed to decline friend request: ${e.toString()}',
      };
    }
  }

  // Get friends list
  static Future<Map<String, dynamic>> getFriends() async {
    try {
      print('👥 Getting friends');
      final response = await ApiService.getFriends();
      if (response['success'] == true) {
        final data = response['data'];
        return {
          'success': true,
          'friends': data['friends'] ?? [],
          'totalFriends': data['totalFriends'] ?? 0,
          'totalYouOwe': data['totalYouOwe'] ?? 0.0,
          'totalOwedToYou': data['totalOwedToYou'] ?? 0.0,
        };
      } else {
        return {
          'success': false,
          'message': response['message'] ?? 'Failed to get friends',
        };
      }
    } catch (e) {
      print('❌ Error getting friends: $e');
      return {
        'success': false,
        'message': 'Failed to get friends: ${e.toString()}',
      };
    }
  }

  // Remove friend
  static Future<Map<String, dynamic>> removeFriend(String friendshipId) async {
    try {
      print('🗑️ Removing friendship: $friendshipId');
      return await ApiService.removeFriend(friendshipId);
    } catch (e) {
      print('❌ Error removing friend: $e');
      return {
        'success': false,
        'message': 'Failed to remove friend',
      };
    }
  }

}
