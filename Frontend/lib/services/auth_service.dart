import 'api_service.dart';

class AuthService {
  static bool _isPasswordRecoveryMode = false;
  
  // Sign up
  static Future<Map<String, dynamic>> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? phone,
  }) async {
    try {
      final response = await ApiService.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
        phone: phone,
      );

      return response;
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  // Sign in
  static Future<Map<String, dynamic>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await ApiService.login(
        email: email,
        password: password,
      );

      return response;
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  // Get user profile
  static Future<Map<String, dynamic>> getUserProfile() async {
    try {
      return await ApiService.getUserProfile();
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to get user profile',
      };
    }
  }

  // Update user profile
  static Future<Map<String, dynamic>> updateProfile({
    required String firstName,
    required String lastName,
    String? phone,
  }) async {
    try {
      return await ApiService.updateProfile(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
      );
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to update profile: $e',
      };
    }
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    try {
      return await ApiService.isLoggedIn();
    } catch (e) {
      return false;
    }
  }

  // Sign out
  static Future<Map<String, dynamic>> signOut() async {
    try {
      return await ApiService.logout();
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to sign out',
      };
    }
  }

  // Reset password
  static Future<Map<String, dynamic>> resetPassword(String email) async {
    try {
      return await ApiService.resetPassword(email);
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to send reset email',
      };
    }
  }

  // Set password recovery mode (called when user clicks reset link)
  static void setPasswordRecoveryMode(bool isRecovery) {
    _isPasswordRecoveryMode = isRecovery;
    print('🔄 Password recovery mode set to: $isRecovery');
  }

  // Update password (for password reset flow)
  static Future<Map<String, dynamic>> updatePassword(String newPassword) async {
    try {
      return await ApiService.updatePassword(newPassword);
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to update password: $e',
      };
    }
  }

  // Check if user is in password recovery session
  static bool isPasswordRecoverySession() {
    return _isPasswordRecoveryMode;
  }

  // Validation helpers
  static String? validateEmail(String? email) {
    if (email == null || email.isEmpty) {
      return 'Email is required';
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  static String? validatePassword(String? password) {
    if (password == null || password.isEmpty) {
      return 'Password is required';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static String? validateName(String? name) {
    if (name == null || name.isEmpty) {
      return 'Name is required';
    }
    if (name.length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  static String? validatePhone(String? phone) {
    if (phone == null || phone.isEmpty) {
      return null; // Phone is optional
    }
    // Basic phone validation - adjust regex as needed
    if (!RegExp(r'^[+]?[0-9]{10,15}$').hasMatch(phone.replaceAll(RegExp(r'[\s\-\(\)]'), ''))) {
      return 'Please enter a valid phone number';
    }
    return null;
  }

  // Session recovery method
  static Future<bool> recoverSession() async {
    try {
      // Check if user is already logged in
      return await isLoggedIn();
    } catch (e) {
      print('❌ Error recovering session: $e');
      return false;
    }
  }

  // Get session info
  static Map<String, dynamic> getSessionInfo() {
    try {
      // Return basic session info - this would need to be implemented based on your API
      return {
        'isLoggedIn': false, // This would need to be checked against your API
        'timestamp': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      print('❌ Error getting session info: $e');
      return {
        'isLoggedIn': false,
        'error': e.toString(),
      };
    }
  }

  // Handle password recovery from URL
  static Future<bool> handlePasswordRecoveryFromUrl() async {
    try {
      // Check if URL contains password recovery parameters
      final currentUrl = Uri.base.toString();
      if (currentUrl.contains('type=recovery')) {
        setPasswordRecoveryMode(true);
        return true;
      }
      return false;
    } catch (e) {
      print('❌ Error handling password recovery URL: $e');
      return false;
    }
  }

  // Get current user
  static Map<String, dynamic>? getCurrentUser() {
    try {
      // This would need to be implemented to get current user from your API
      // For now, return null as we don't have a direct way to get current user
      return null;
    } catch (e) {
      print('❌ Error getting current user: $e');
      return null;
    }
  }

  // Auth state changes stream - disabled to prevent logout loop
  static Stream<AuthState> get authStateChanges {
    // Return empty stream to prevent logout loop
    return const Stream.empty();
  }
}

// Mock AuthState class for compatibility
class AuthState {
  final dynamic session;
  final dynamic user;

  AuthState({required this.session, required this.user});
}
