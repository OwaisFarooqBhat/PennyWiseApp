import 'api_service.dart';

class GroupService {

  // Create a new group
  static Future<Map<String, dynamic>> createGroup({
    required String name,
    String? description,
    required List<String> memberIds,
  }) async {
    try {
      print('🏗️ Creating group: $name');
      return await ApiService.createGroup(
        name: name,
        description: description,
        memberIds: memberIds,
      );
    } catch (e) {
      print('❌ Error creating group: $e');
      return {
        'success': false,
        'message': 'Failed to create group: $e',
      };
    }
  }

  // Get user's groups
  static Future<Map<String, dynamic>> getUserGroups() async {
    try {
      print('📊 Getting groups for user');
      final result = await ApiService.getUserGroups();
      
      // Transform the response to match expected format
      if (result['success'] == true) {
        return {
          'success': true,
          'groups': result['data'] ?? [],
        };
      } else {
        return {
          'success': false,
          'message': result['message'] ?? 'Failed to load groups',
        };
      }
    } catch (e) {
      print('❌ Error getting groups: $e');
      return {
        'success': false,
        'message': 'Failed to load groups: $e',
      };
    }
  }

  // Get group expenses
  static Future<Map<String, dynamic>> getGroupExpenses(String groupId) async {
    try {
      print('💰 Getting expenses for group: $groupId');
      return await ApiService.getGroupExpenses(groupId);
    } catch (e) {
      print('❌ Error getting group expenses: $e');
      return {
        'success': false,
        'message': 'Failed to load group expenses: $e',
      };
    }
  }

  // Delete a group
  static Future<Map<String, dynamic>> deleteGroup(String groupId) async {
    try {
      print('🗑️ Deleting group: $groupId');
      return await ApiService.deleteGroup(groupId);
    } catch (e) {
      print('❌ Error deleting group: $e');
      return {
        'success': false,
        'message': 'Failed to delete group: $e',
      };
    }
  }
}
