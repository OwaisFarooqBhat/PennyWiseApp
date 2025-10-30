import '../models/expense.dart';
import 'api_service.dart';

class ExpenseService {

  // Create a new expense with proper participant management
  static Future<Map<String, dynamic>> createExpense({
    required String description,
    required double amount,
    required List<String> participantIds,
    String? category,
    String? notes,
    String? paidByUserId,
    List<Map<String, dynamic>>? customParticipants,
    String? groupId,
    String? groupName,
  }) async {
    try {
      print('💰 Creating expense: $description for \$${amount.toStringAsFixed(2)}');
      print('🔍 Participants: $participantIds');
      print('🔍 Paid by: $paidByUserId');

      // Validate inputs
      if (description.trim().isEmpty) {
        return {'success': false, 'message': 'Description is required'};
      }
      if (amount <= 0) {
        return {'success': false, 'message': 'Amount must be greater than 0'};
      }
      if (participantIds.isEmpty) {
        return {'success': false, 'message': 'At least one participant is required'};
      }

      final response = await ApiService.createExpense(
        description: description,
        amount: amount,
        participantIds: participantIds,
        category: category,
        notes: notes,
        paidByUserId: paidByUserId,
        groupId: groupId,
        groupName: groupName,
      );

      return response;
    } catch (e) {
      print('❌ Error creating expense: $e');
      return {
        'success': false,
        'message': 'Failed to create expense',
      };
    }
  }

  // Calculate balance summary for dashboard
  static Future<Map<String, dynamic>> calculateBalanceSummary() async {
    try {
      return await ApiService.getBalanceSummary();
    } catch (e) {
      print('❌ Error calculating balance summary: $e');
      return {
        'success': false,
        'message': 'Failed to calculate balance summary',
      };
    }
  }

  // Get expenses between specific friends
  static Future<Map<String, dynamic>> getExpensesBetweenFriends(String friendId) async {
    try {
      print('📋 Getting expenses for friend: $friendId');
      // This would need to be implemented in the backend API
      return {
        'success': true,
        'expenses': <Expense>[],
      };
    } catch (e) {
      print('❌ Error getting expenses between friends: $e');
      return {
        'success': false,
        'message': 'Failed to get expenses',
      };
    }
  }

  // Update expense
  static Future<Map<String, dynamic>> updateExpense(String expenseId, {
    String? description,
    double? amount,
    String? category,
    String? notes,
  }) async {
    try {
      print('✏️ Updating expense: $expenseId');
      return await ApiService.updateExpense(
        expenseId,
        description: description,
        amount: amount,
        category: category,
        notes: notes,
      );
    } catch (e) {
      print('❌ Error updating expense: $e');
      return {
        'success': false,
        'message': 'Failed to update expense',
      };
    }
  }

  // Delete expense
  static Future<Map<String, dynamic>> deleteExpense(String expenseId) async {
    try {
      print('🗑️ Deleting expense: $expenseId');
      return await ApiService.deleteExpense(expenseId);
    } catch (e) {
      print('❌ Error deleting expense: $e');
      return {
        'success': false,
        'message': 'Failed to delete expense',
      };
    }
  }

  // Settle up between friends
  static Future<Map<String, dynamic>> settleUp(String friendshipId) async {
    try {
      print('💸 Settling up friendship: $friendshipId');
      return await ApiService.settleUp(friendshipId);
    } catch (e) {
      print('❌ Error settling up: $e');
      return {
        'success': false,
        'message': 'Failed to settle up: $e',
      };
    }
  }

  // Mark expense as paid
  static Future<Map<String, dynamic>> markExpenseAsPaid({
    required String expenseId,
    required String userId,
  }) async {
    try {
      print('✅ Marking expense as paid: $expenseId for user: $userId');
      return await ApiService.markExpenseAsPaid(expenseId, userId);
    } catch (e) {
      print('❌ Error marking expense as paid: $e');
      return {
        'success': false,
        'message': 'Failed to mark expense as paid: $e',
      };
    }
  }

  // Get settlement history for a friendship
  static Future<Map<String, dynamic>> getSettlementHistory(String friendshipId) async {
    try {
      print('📜 Getting settlement history for friendship: $friendshipId');
      // This would need to be implemented in the backend API
      return {
        'success': true,
        'settlements': [],
      };
    } catch (e) {
      print('❌ Error getting settlement history: $e');
      return {
        'success': false,
        'message': 'Failed to get settlement history: $e',
        'settlements': [],
      };
    }
  }

  // Calculate balance summary for current user
  static Future<Map<String, dynamic>> getBalanceSummary() async {
    try {
      print('📊 Calculating balance summary');
      return await ApiService.getBalanceSummary();
    } catch (e) {
      print('❌ Error calculating balance summary: $e');
      return {
        'success': false,
        'message': 'Failed to calculate balance summary',
      };
    }
  }

  // Get all expenses for the current user with proper participant data
  static Future<Map<String, dynamic>> getUserExpenses() async {
    try {
      print('📊 Getting expenses for user');
      final result = await ApiService.getUserExpenses();
      
      // Transform the response to match expected format
      if (result['success'] == true) {
        return {
          'success': true,
          'expenses': result['data'] ?? [],
          'totalAmount': (result['data'] as List?)?.fold<double>(0.0, (sum, expense) => sum + (expense['amount'] ?? 0.0)) ?? 0.0,
        };
      } else {
        return {
          'success': false,
          'message': result['message'] ?? 'Failed to load expenses',
        };
      }
    } catch (e) {
      print('❌ Error getting user expenses: $e');
      return {
        'success': false,
        'message': 'Failed to load expenses: $e',
      };
    }
  }

}
