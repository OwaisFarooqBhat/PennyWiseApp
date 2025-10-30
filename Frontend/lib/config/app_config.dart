import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  // API Configuration
  static String get apiBaseUrl => dotenv.env['API_BASE_URL'] ?? 'http://localhost:5000/api';
  
  // App Configuration
  static String get appName => dotenv.env['APP_NAME'] ?? 'PennyWise';
  static String get appVersion => dotenv.env['APP_VERSION'] ?? '1.0.0';
  static String get environment => dotenv.env['ENVIRONMENT'] ?? 'development';
  
  // Environment checks
  static bool get isDevelopment => environment == 'development';
  static bool get isProduction => environment == 'production';
  static bool get isStaging => environment == 'staging';
  
  // Validation
  static bool get isConfigValid {
    return apiBaseUrl.isNotEmpty;
  }
  
  // Debug info (only for development)
  static Map<String, String> get debugInfo {
    if (!isDevelopment) return {};
    
    return {
      'App Name': appName,
      'Version': appVersion,
      'Environment': environment,
      'API Base URL': apiBaseUrl,
    };
  }
}
