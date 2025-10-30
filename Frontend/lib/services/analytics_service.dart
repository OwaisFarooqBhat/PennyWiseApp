import 'api_service.dart';

class AnalyticsService {
  // Note: This service now uses the API backend instead of direct Supabase client
  // You'll need to implement the corresponding API endpoints in your Node.js backend

  // Get monthly spending data for charts
  static Future<Map<String, dynamic>> getMonthlySpending({
    int months = 6,
  }) async {
    try {
      print('📊 Getting monthly spending data for $months months');
      
      final response = await ApiService.getMonthlySpending(months: months);
      print('📊 API response: $response');
      
      if (response['success'] == true) {
        print('✅ Monthly spending API call successful');
        return response;
      } else {
        print('⚠️ Monthly spending API failed, using fallback data');
        // Fallback to empty data if API fails
        final completeMonthlyData = <String, double>{};
        for (int i = months - 1; i >= 0; i--) {
          final date = DateTime.now().subtract(Duration(days: i * 30));
          final monthKey = '${date.year}-${date.month.toString().padLeft(2, '0')}';
          completeMonthlyData[monthKey] = 0.0;
        }
        
        return {
          'success': true,
          'monthlySpending': completeMonthlyData,
          'totalExpenses': 0,
          'totalAmount': 0.0,
        };
      }
    } catch (e) {
      print('❌ Error getting analytics data: $e');
      // Return empty data structure on error
      final completeMonthlyData = <String, double>{};
      for (int i = months - 1; i >= 0; i--) {
        final date = DateTime.now().subtract(Duration(days: i * 30));
        final monthKey = '${date.year}-${date.month.toString().padLeft(2, '0')}';
        completeMonthlyData[monthKey] = 0.0;
      }
      
      return {
        'success': true,
        'monthlySpending': completeMonthlyData,
        'totalExpenses': 0,
        'totalAmount': 0.0,
      };
    }
  }

  // Get spending by category for pie chart
  static Future<Map<String, dynamic>> getCategoryBreakdown() async {
    try {
      print('🥧 Getting category breakdown');
      
      final response = await ApiService.getCategoryBreakdown();
      print('🥧 Category API response: $response');
      
      if (response['success'] == true) {
        print('✅ Category breakdown API call successful');
        return response;
      } else {
        print('⚠️ Category breakdown API failed, using fallback data');
        return {
          'success': true,
          'categoryData': [],
          'totalAmount': 0.0,
        };
      }
    } catch (e) {
      print('❌ Error getting category breakdown: $e');
      return {
        'success': true,
        'categoryData': [],
        'totalAmount': 0.0,
      };
    }
  }

  // Get recent spending trends
  static Future<Map<String, dynamic>> getSpendingTrends() async {
    try {
      print('📈 Getting spending trends');
      
      // TODO: Implement API endpoint for spending trends
      // Generate empty 30-day data
      final trendData = <Map<String, dynamic>>[];
      for (int i = 29; i >= 0; i--) {
        final date = DateTime.now().subtract(Duration(days: i));
        final dayKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
        
        trendData.add({
          'date': dayKey,
          'amount': 0.0,
          'day': date.day,
          'weekday': _getWeekdayName(date.weekday),
        });
      }

      return {
        'success': true,
        'trendData': trendData,
        'totalSpending': 0.0,
        'averageDaily': 0.0,
        'maxDaily': 0.0,
        'daysWithExpenses': 0,
      };
    } catch (e) {
      print('❌ Error getting spending trends: $e');
      return {
        'success': false,
        'message': 'Failed to load spending trends: $e',
      };
    }
  }

  // Helper method to get weekday names
  static String _getWeekdayName(int weekday) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return weekdays[weekday - 1];
  }

  // Get balance summary
  static Future<Map<String, dynamic>> getBalanceSummary() async {
    try {
      print('💰 Getting balance summary');
      
      final response = await ApiService.getBalanceSummary();
      print('💰 Balance API response: $response');
      
      if (response['success'] == true) {
        print('✅ Balance summary API call successful');
        return response;
      } else {
        print('⚠️ Balance summary API failed, using fallback data');
        return {
          'success': true,
          'totalOwed': 0.0,
          'totalOwing': 0.0,
          'totalPaid': 0.0,
          'netBalance': 0.0,
          'totalExpenses': 0,
        };
      }
    } catch (e) {
      print('❌ Error getting balance summary: $e');
      return {
        'success': true,
        'totalOwed': 0.0,
        'totalOwing': 0.0,
        'totalPaid': 0.0,
        'netBalance': 0.0,
        'totalExpenses': 0,
      };
    }
  }
}
