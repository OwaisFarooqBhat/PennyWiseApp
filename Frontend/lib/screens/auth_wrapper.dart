import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import 'login_screen.dart';
import 'main_navigation.dart';
import 'new_password_screen.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoading = true;
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _debugCurrentUrl();
    _checkAuthState();
    _setupAuthListener();
  }
  
  void _debugCurrentUrl() {
    try {
      final currentUrl = Uri.base.toString();
      if (currentUrl.contains('type=recovery')) {
        AuthService.setPasswordRecoveryMode(true);
      }
    } catch (e) {
      // Silent error handling
    }
  }

  Future<void> _checkAuthState() async {
    try {
      await ApiService.initialize();
      await _handlePasswordRecoveryUrl();
      
      if (AuthService.isPasswordRecoverySession() && Uri.base.toString().contains('type=recovery')) {
        if (mounted) {
          setState(() {
            _isAuthenticated = false;
            _isLoading = false;
          });
        }
        return;
      }
      
      if (AuthService.isPasswordRecoverySession() && !Uri.base.toString().contains('type=recovery')) {
        AuthService.setPasswordRecoveryMode(false);
      }
      
      final isLoggedIn = await AuthService.isLoggedIn();
      
      if (mounted) {
        setState(() {
          _isAuthenticated = isLoggedIn;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isAuthenticated = false;
          _isLoading = false;
        });
      }
    }
  }
  
  Future<void> _handlePasswordRecoveryUrl() async {
    try {
      // Check URL for password recovery parameters and handle them
      final isRecoverySession = await AuthService.handlePasswordRecoveryFromUrl();
      
      if (isRecoverySession) {
        print('🔄 Password recovery session detected from URL');
      }
      // REMOVED: Aggressive session age detection that was causing navigation traps
    } catch (e) {
      print('❌ Error handling password recovery URL: $e');
    }
  }

  void _setupAuthListener() {
    // Listen to auth state changes
    AuthService.authStateChanges.listen((AuthState data) {
      final session = data.session;
      
      if (mounted) {
        setState(() {
          _isAuthenticated = session != null;
        });
      }
      
      if (session != null) {
        print('🔐 User signed in: ${session.user.email}');
      } else {
        print('🔓 User signed out');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Show loading screen while checking auth state
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFE8F4F8),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App Icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0xFF20B2AA),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.star_outline,
                  color: Colors.white,
                  size: 40,
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Loading indicator
              const CircularProgressIndicator(
                color: Color(0xFF20B2AA),
                strokeWidth: 3,
              ),
            ],
          ),
        ),
      );
    }

    // FIRST: Check if this is a password recovery URL (before checking auth state)
    if (AuthService.isPasswordRecoverySession()) {
      return const NewPasswordScreen();
    }

    // SECOND: Route based on authentication state
    if (_isAuthenticated) {
      return const MainNavigation();
    }
    
    return const LoginScreen();
  }
}
