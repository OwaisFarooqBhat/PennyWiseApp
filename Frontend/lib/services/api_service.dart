import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import 'web_storage_service.dart';

class ApiService {
  static String get _baseUrl => AppConfig.apiBaseUrl;
  static String? _accessToken;
  static String? _refreshToken;

  // Initialize tokens from storage
  static Future<void> initialize() async {
    try {
      await WebStorageService.initialize();
      _accessToken = await WebStorageService.getString('access_token');
      _refreshToken = await WebStorageService.getString('refresh_token');
    } catch (e) {
      _accessToken = null;
      _refreshToken = null;
    }
  }

  // Save tokens to storage
  static Future<void> _saveTokens(String accessToken, String refreshToken) async {
    try {
      await WebStorageService.setString('access_token', accessToken);
      await WebStorageService.setString('refresh_token', refreshToken);
      _accessToken = accessToken;
      _refreshToken = refreshToken;
    } catch (e) {
      // Silent error handling
    }
  }

  // Clear tokens from storage
  static Future<void> _clearTokens() async {
    try {
      await WebStorageService.remove('access_token');
      await WebStorageService.remove('refresh_token');
      _accessToken = null;
      _refreshToken = null;
    } catch (e) {
      // Silent error handling
    }
  }

  // Get headers with authentication
  static Map<String, String> _getHeaders({bool includeAuth = true}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (includeAuth && _accessToken != null) {
      headers['Authorization'] = 'Bearer $_accessToken';
    }

    return headers;
  }

  // Make HTTP request with error handling
  static Future<Map<String, dynamic>> _makeRequest(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    bool includeAuth = true,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl$endpoint');
      final headers = _getHeaders(includeAuth: includeAuth);

      http.Response response;

      switch (method.toUpperCase()) {
        case 'GET':
          response = await http.get(url, headers: headers);
          break;
        case 'POST':
          response = await http.post(
            url,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          );
          break;
        case 'PUT':
          response = await http.put(
            url,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          );
          break;
        case 'DELETE':
          response = await http.delete(url, headers: headers);
          break;
        default:
          throw Exception('Unsupported HTTP method: $method');
      }

      final responseData = jsonDecode(response.body);

      // Handle token refresh if needed
      if (response.statusCode == 401 && includeAuth && _refreshToken != null) {
        final refreshed = await _refreshAccessToken();
        if (refreshed) {
          // Retry the original request with new token
          return await _makeRequest(method, endpoint, body: body, includeAuth: includeAuth);
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return responseData;
      } else {
        // Handle specific error codes
        String errorMessage = responseData['message'] ?? 'Request failed';
        
        if (response.statusCode == 401) {
          errorMessage = 'Authentication required. Please log in again.';
        } else if (response.statusCode == 404) {
          errorMessage = responseData['message'] ?? 'Resource not found';
        } else if (response.statusCode == 500) {
          errorMessage = 'Server error. Please try again later.';
        }
        
        throw Exception(errorMessage);
      }
    } catch (e) {
      if (e is SocketException) {
        throw Exception('Cannot connect to server. Please check if the backend is running.');
      } else if (e.toString().contains('Failed host lookup') || 
                 e.toString().contains('Connection refused') ||
                 e.toString().contains('XMLHttpRequest error')) {
        throw Exception('Server is not available. Please start the backend server.');
      }
      rethrow;
    }
  }

  // Refresh access token
  static Future<bool> _refreshAccessToken() async {
    try {
      if (_refreshToken == null) return false;

      final response = await _makeRequest(
        'POST',
        '/auth/refresh',
        body: {'refreshToken': _refreshToken},
        includeAuth: false,
      );

      if (response['success'] == true) {
        await _saveTokens(
          response['accessToken'],
          response['refreshToken'],
        );
        return true;
      }
      return false;
    } catch (e) {
      await _clearTokens();
      return false;
    }
  }

  // Authentication methods
  static Future<Map<String, dynamic>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? phone,
  }) async {
    final response = await _makeRequest(
      'POST',
      '/auth/register',
      body: {
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'password': password,
        if (phone != null) 'phone': phone,
      },
      includeAuth: false,
    );

    if (response['success'] == true && response['accessToken'] != null) {
      await _saveTokens(
        response['accessToken'],
        response['refreshToken'],
      );
    }

    return response;
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _makeRequest(
      'POST',
      '/auth/login',
      body: {
        'email': email,
        'password': password,
      },
      includeAuth: false,
    );

    if (response['success'] == true && response['accessToken'] != null) {
      await _saveTokens(
        response['accessToken'],
        response['refreshToken'],
      );
    }

    return response;
  }

  static Future<Map<String, dynamic>> logout() async {
    try {
      await _clearTokens();
      return {'success': true, 'message': 'Logged out successfully'};
    } catch (e) {
      await _clearTokens(); // Clear tokens even if API call fails
      return {'success': true, 'message': 'Logged out successfully'};
    }
  }

  static Future<Map<String, dynamic>> getUserProfile() async {
    return await _makeRequest('GET', '/auth/profile');
  }

  static Future<Map<String, dynamic>> updateProfile({
    required String firstName,
    required String lastName,
    String? phone,
  }) async {
    return await _makeRequest(
      'PUT',
      '/auth/profile',
      body: {
        'firstName': firstName,
        'lastName': lastName,
        if (phone != null) 'phone': phone,
      },
    );
  }

  static Future<Map<String, dynamic>> resetPassword(String email) async {
    return await _makeRequest(
      'POST',
      '/auth/reset-password',
      body: {'email': email},
      includeAuth: false,
    );
  }

  static Future<Map<String, dynamic>> updatePassword(String newPassword) async {
    return await _makeRequest(
      'PUT',
      '/auth/password',
      body: {'newPassword': newPassword},
    );
  }

  static Future<bool> hasValidTokens() async {
    // Ensure tokens are loaded from storage
    if (_accessToken == null) {
      await initialize();
    }
    return _accessToken != null && _refreshToken != null;
  }
  
  // Validate tokens with API (use this when you need to ensure tokens are still valid)
  static Future<bool> validateTokensWithAPI() async {
    if (!await hasValidTokens()) {
      return false;
    }
    
    try {
      print('🔍 Validating tokens with API...');
      await getUserProfile();
      print('✅ Token validation successful');
      return true;
    } catch (e) {
      print('❌ Token validation failed: $e');
      // If API call fails, tokens might be expired
      // Try to refresh them
      if (_refreshToken != null) {
        print('🔄 Attempting token refresh...');
        final refreshed = await _refreshAccessToken();
        if (refreshed) {
          try {
            await getUserProfile();
            print('✅ Token refresh successful');
            return true;
          } catch (e2) {
            print('❌ Token refresh validation failed: $e2');
            await _clearTokens();
            return false;
          }
        }
      }
      await _clearTokens();
      return false;
    }
  }

  static Future<bool> isLoggedIn() async {
    await initialize();
    return _accessToken != null && _refreshToken != null;
  }

  // Expense methods
  static Future<Map<String, dynamic>> createExpense({
    required String description,
    required double amount,
    required List<String> participantIds,
    String? category,
    String? notes,
    String? paidByUserId,
    String? groupId,
    String? groupName,
  }) async {
    return await _makeRequest(
      'POST',
      '/expenses',
      body: {
        'description': description,
        'amount': amount,
        'participantIds': participantIds,
        if (category != null) 'category': category,
        if (notes != null) 'notes': notes,
        if (paidByUserId != null) 'paidByUserId': paidByUserId,
        if (groupId != null) 'groupId': groupId,
        if (groupName != null) 'groupName': groupName,
      },
    );
  }

  static Future<Map<String, dynamic>> getUserExpenses() async {
    return await _makeRequest('GET', '/expenses');
  }

  static Future<Map<String, dynamic>> updateExpense(
    String expenseId, {
    String? description,
    double? amount,
    String? category,
    String? notes,
  }) async {
    final body = <String, dynamic>{};
    if (description != null) body['description'] = description;
    if (amount != null) body['amount'] = amount;
    if (category != null) body['category'] = category;
    if (notes != null) body['notes'] = notes;

    return await _makeRequest(
      'PUT',
      '/expenses/$expenseId',
      body: body,
    );
  }

  static Future<Map<String, dynamic>> deleteExpense(String expenseId) async {
    return await _makeRequest('DELETE', '/expenses/$expenseId');
  }

  static Future<Map<String, dynamic>> markExpenseAsPaid(
    String expenseId,
    String participantUserId,
  ) async {
    return await _makeRequest(
      'POST',
      '/expenses/$expenseId/mark-paid',
      body: {'participantUserId': participantUserId},
    );
  }

  static Future<Map<String, dynamic>> getBalanceSummary() async {
    return await _makeRequest('GET', '/analytics/balance-summary');
  }

  // Analytics methods
  static Future<Map<String, dynamic>> getMonthlySpending({int months = 6}) async {
    return await _makeRequest('GET', '/analytics/monthly-spending?months=$months');
  }

  static Future<Map<String, dynamic>> getCategoryBreakdown() async {
    return await _makeRequest('GET', '/analytics/category-breakdown');
  }

  static Future<Map<String, dynamic>> getSpendingTrends() async {
    return await _makeRequest('GET', '/analytics/spending-trends');
  }

  static Future<Map<String, dynamic>> getGroupsCount() async {
    return await _makeRequest('GET', '/analytics/groups-count');
  }

  // Group methods
  static Future<Map<String, dynamic>> createGroup({
    required String name,
    String? description,
    required List<String> memberIds,
  }) async {
    return await _makeRequest(
      'POST',
      '/groups',
      body: {
        'name': name,
        if (description != null) 'description': description,
        'memberIds': memberIds,
      },
    );
  }

  static Future<Map<String, dynamic>> getUserGroups() async {
    return await _makeRequest('GET', '/groups');
  }

  static Future<Map<String, dynamic>> getGroupById(String groupId) async {
    return await _makeRequest('GET', '/groups/$groupId');
  }

  static Future<Map<String, dynamic>> updateGroup(
    String groupId, {
    String? name,
    String? description,
  }) async {
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (description != null) body['description'] = description;

    return await _makeRequest(
      'PUT',
      '/groups/$groupId',
      body: body,
    );
  }

  static Future<Map<String, dynamic>> deleteGroup(String groupId) async {
    return await _makeRequest('DELETE', '/groups/$groupId');
  }

  static Future<Map<String, dynamic>> getGroupExpenses(String groupId) async {
    return await _makeRequest('GET', '/groups/$groupId/expenses');
  }

  static Future<Map<String, dynamic>> addGroupMember(
    String groupId,
    String memberId,
  ) async {
    return await _makeRequest(
      'POST',
      '/groups/$groupId/members',
      body: {'memberId': memberId},
    );
  }

  static Future<Map<String, dynamic>> removeGroupMember(
    String groupId,
    String memberId,
  ) async {
    return await _makeRequest('DELETE', '/groups/$groupId/members/$memberId');
  }

  // Friend methods
  static Future<Map<String, dynamic>> searchUserByEmail(String email) async {
    return await _makeRequest(
      'GET',
      '/friends/search/$email',
    );
  }

  static Future<Map<String, dynamic>> searchUserByPhone(String phone) async {
    return await _makeRequest(
      'GET',
      '/friends/search-phone/$phone',
    );
  }

  static Future<Map<String, dynamic>> sendFriendRequest(String receiverEmail) async {
    return await _makeRequest(
      'POST',
      '/friends/request',
      body: {'receiverEmail': receiverEmail},
    );
  }

  static Future<Map<String, dynamic>> getPendingRequests() async {
    return await _makeRequest('GET', '/friends/requests');
  }

  static Future<Map<String, dynamic>> acceptFriendRequest(String requestId) async {
    return await _makeRequest('POST', '/friends/requests/$requestId/accept');
  }

  static Future<Map<String, dynamic>> declineFriendRequest(String requestId) async {
    return await _makeRequest('POST', '/friends/requests/$requestId/decline');
  }

  static Future<Map<String, dynamic>> getFriends() async {
    return await _makeRequest('GET', '/friends');
  }

  static Future<Map<String, dynamic>> removeFriend(String friendshipId) async {
    return await _makeRequest('DELETE', '/friends/$friendshipId');
  }

  static Future<Map<String, dynamic>> settleUp(String friendshipId) async {
    return await _makeRequest('POST', '/friends/$friendshipId/settle');
  }

  // Activities methods
  static Future<Map<String, dynamic>> getUserActivities() async {
    return await _makeRequest('GET', '/activities');
  }

  // Generic HTTP methods
  static Future<Map<String, dynamic>> get(String endpoint) async {
    return await _makeRequest('GET', endpoint);
  }

  static Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> body) async {
    return await _makeRequest('POST', endpoint, body: body);
  }

  static Future<Map<String, dynamic>> put(String endpoint, Map<String, dynamic> body) async {
    return await _makeRequest('PUT', endpoint, body: body);
  }

  static Future<Map<String, dynamic>> delete(String endpoint) async {
    return await _makeRequest('DELETE', endpoint);
  }

  // Device token methods for push notifications
  static Future<Map<String, dynamic>> updateDeviceToken(String userId, String token) async {
    return await _makeRequest(
      'POST',
      '/notifications/device-token',
      body: {
        'userId': userId,
        'token': token,
        'platform': 'flutter',
      },
    );
  }

  static Future<Map<String, dynamic>> removeDeviceToken(String userId) async {
    return await _makeRequest('DELETE', '/notifications/device-token/$userId');
  }


}
