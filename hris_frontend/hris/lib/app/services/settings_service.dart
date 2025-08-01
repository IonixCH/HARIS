import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:developer' as developer;

class SettingsService extends GetxService {
  static const String _baseUrlKey = 'base_url';
  static const String _portKey = 'port';
  static const String _useHttpsKey = 'use_https';

  // Default values
  static const String _defaultHost = 'localhost';
  static const int _defaultPort = 8070;
  static const bool _defaultUseHttps = false;

  final RxString _currentHost = _defaultHost.obs;
  final RxInt _currentPort = _defaultPort.obs;
  final RxBool _useHttps = _defaultUseHttps.obs;
  final RxBool _isInitialized = false.obs;

  // Getters
  String get currentHost => _currentHost.value;
  int get currentPort => _currentPort.value;
  bool get useHttps => _useHttps.value;
  bool get isInitialized => _isInitialized.value;

  String get baseUrl {
    final protocol = _useHttps.value ? 'https' : 'http';
    final host = _currentHost.value;
    final port = _currentPort.value;

    // Handle special cases for standard ports
    if ((protocol == 'https' && port == 443) ||
        (protocol == 'http' && port == 80)) {
      return '$protocol://$host';
    }

    return '$protocol://$host:$port';
  }

  // This returns base URL without /api prefix
  String get fullApiUrl => baseUrl;

  @override
  Future<void> onInit() async {
    super.onInit();
    await _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      developer.log(
        'Loading settings from SharedPreferences',
        name: 'SettingsService',
      );

      final prefs = await SharedPreferences.getInstance();

      // Load host
      final savedHost = prefs.getString(_baseUrlKey);
      if (savedHost != null && savedHost.isNotEmpty) {
        _currentHost.value = savedHost;
      }

      // Load port
      final savedPort = prefs.getInt(_portKey);
      if (savedPort != null && savedPort > 0) {
        _currentPort.value = savedPort;
      }

      // Load HTTPS setting
      _useHttps.value = prefs.getBool(_useHttpsKey) ?? _defaultUseHttps;

      _isInitialized.value = true;

      developer.log('Settings loaded: ${baseUrl}', name: 'SettingsService');
    } catch (e) {
      developer.log('Error loading settings: $e', name: 'SettingsService');
      _isInitialized.value = true; // Still mark as initialized with defaults
    }
  }

  Future<bool> updateServerSettings({
    required String host,
    required int port,
    required bool useHttps,
  }) async {
    try {
      developer.log(
        'Updating server settings: $useHttps://$host:$port',
        name: 'SettingsService',
      );

      final prefs = await SharedPreferences.getInstance();

      // Save to SharedPreferences
      await prefs.setString(_baseUrlKey, host);
      await prefs.setInt(_portKey, port);
      await prefs.setBool(_useHttpsKey, useHttps);

      // Update reactive variables
      _currentHost.value = host;
      _currentPort.value = port;
      _useHttps.value = useHttps;

      developer.log(
        'Settings updated successfully: ${baseUrl}',
        name: 'SettingsService',
      );
      return true;
    } catch (e) {
      developer.log('Error updating settings: $e', name: 'SettingsService');
      return false;
    }
  }

  Future<void> resetToDefaults() async {
    try {
      developer.log('Resetting settings to defaults', name: 'SettingsService');

      final prefs = await SharedPreferences.getInstance();

      // Clear stored settings
      await prefs.remove(_baseUrlKey);
      await prefs.remove(_portKey);
      await prefs.remove(_useHttpsKey);

      // Reset to defaults
      _currentHost.value = _defaultHost;
      _currentPort.value = _defaultPort;
      _useHttps.value = _defaultUseHttps;

      developer.log(
        'Settings reset to defaults: ${baseUrl}',
        name: 'SettingsService',
      );
    } catch (e) {
      developer.log('Error resetting settings: $e', name: 'SettingsService');
    }
  }

  // Simple predefined server configurations
  List<ServerConfig> get predefinedConfigs => [
    ServerConfig(
      name: 'Localhost (Development)',
      host: 'localhost',
      port: 8070,
      useHttps: false,
    ),
    ServerConfig(
      name: 'Android Emulator',
      host: '10.0.2.2',
      port: 8070,
      useHttps: false,
    ),
    ServerConfig(
      name: 'Local Network IP',
      host: '192.168.1.100', // User can change this
      port: 8070,
      useHttps: false,
    ),
    ServerConfig(
      name: 'Ngrok HTTP',
      host: 'abc123.ngrok-free.app', // User needs to replace abc123
      port: 80,
      useHttps: false,
    ),
    ServerConfig(
      name: 'Ngrok HTTPS',
      host: 'abc123.ngrok-free.app', // User needs to replace abc123
      port: 443,
      useHttps: true,
    ),
  ];

  // Test connection to server
  Future<bool> testConnection() async {
    try {
      developer.log(
        'Testing connection to: ${baseUrl}',
        name: 'SettingsService',
      );

      final uri = Uri.parse('$baseUrl/api/health');
      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(Duration(seconds: 15));

      final success = response.statusCode == 200;
      developer.log(
        'Connection test result: $success (Status: ${response.statusCode})',
        name: 'SettingsService',
      );

      if (!success) {
        developer.log(
          'Response body: ${response.body}',
          name: 'SettingsService',
        );
      }

      return success;
    } catch (e) {
      developer.log('Connection test failed: $e', name: 'SettingsService');
      return false;
    }
  }
}

class ServerConfig {
  final String name;
  final String host;
  final int port;
  final bool useHttps;

  ServerConfig({
    required this.name,
    required this.host,
    required this.port,
    required this.useHttps,
  });

  String get url {
    final protocol = useHttps ? 'https' : 'http';

    // Handle standard ports
    if ((protocol == 'https' && port == 443) ||
        (protocol == 'http' && port == 80)) {
      return '$protocol://$host';
    }

    return '$protocol://$host:$port';
  }
}
