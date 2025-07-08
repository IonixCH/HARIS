import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb, kDebugMode;
import 'app_constants.dart';

class AppConfig {
  // Debug Configuration
  static bool get isDebugMode => kDebugMode;
  static bool get isWeb => kIsWeb;
  static bool get isAndroid => !kIsWeb && Platform.isAndroid;
  static bool get isIOS => !kIsWeb && Platform.isIOS;
  
  // Platform-specific configurations
  static String get platformName {
    if (kIsWeb) return 'Web';
    if (Platform.isAndroid) return 'Android';
    if (Platform.isIOS) return 'iOS';
    if (Platform.isWindows) return 'Windows';
    if (Platform.isMacOS) return 'macOS';
    if (Platform.isLinux) return 'Linux';
    return 'Unknown';
  }
  
  // API Configuration
  static String get apiBaseUrl => AppConstants.baseUrl;
  static String get fullApiUrl => '${AppConstants.baseUrl}${AppConstants.apiPrefix}';
  
  // Debugging URLs
  static Map<String, String> get debugUrls => {
    'Web (localhost)': 'http://localhost:8069',
    'Android (emulator)': 'http://10.0.2.2:8069',
    'Android (device)': 'http://192.168.1.100:8069', // Ganti dengan IP komputer Anda
    'iOS (simulator)': 'http://localhost:8069',
    'Production': 'https://your-production-domain.com',
  };
  
  // Development helpers
  static String get currentUrl => fullApiUrl;
  
  static void printConfiguration() {
    if (kDebugMode) {
      print('🔧 App Configuration:');
      print('   Platform: $platformName');
      print('   Debug Mode: $isDebugMode');
      print('   API URL: $currentUrl');
      print('   Environment: ${AppConstants.environment}');
    }
  }
  
  // Network configuration
  static bool get useHttps => !isDebugMode;
  static Duration get connectTimeout => Duration(milliseconds: AppConstants.connectTimeout);
  static Duration get receiveTimeout => Duration(milliseconds: AppConstants.receiveTimeout);
  
  // Feature flags based on platform
  static bool get enableBiometric => !kIsWeb && (Platform.isAndroid || Platform.isIOS);
  static bool get enableCamera => !kIsWeb;
  static bool get enableLocation => !kIsWeb;
  static bool get enablePushNotifications => !kIsWeb;
}
