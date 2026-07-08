import 'dart:io';

class AppConstants {
  // App Info
  static const String appName = 'ORMAWAVE';
  
  // API URL Configuration
  // Laravel defaults to localhost:8000
  // For Android emulator, localhost is mapped to 10.0.2.2
  // For iOS emulator or web, localhost can be 127.0.0.1 or localhost
  static String get baseUrl {
    try {
      if (Platform.isAndroid) {
        return 'http://10.0.2.2:8000/api';
      }
    } catch (_) {
      // Fallback for web or other environments where Platform isn't supported
    }
    return 'http://127.0.0.1:8000/api';
  }

  // Storage Keys
  static const String keyToken = 'auth_token';
  static const String keyUser = 'user_data';
}
