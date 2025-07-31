import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/user_model.dart';
import '../data/providers/api_service.dart';
import '../config/app_constants.dart';

class AuthService extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  // Observable variables
  final Rx<User?> _currentUser = Rx<User?>(null);
  final RxBool _isLoading = false.obs;
  final RxBool _isInitialized = false.obs;
  final RxString _sessionToken = ''.obs;

  // Getters
  User? get currentUser => _currentUser.value;
  bool get isLoggedIn {
    final hasUser = _currentUser.value != null;
    final hasSession = _sessionToken.value.isNotEmpty;
    final hasValidId =
        _currentUser.value?.id != null && _currentUser.value!.id != 0;
    return hasUser && hasSession && hasValidId;
  }

  bool get isLoading => _isLoading.value;
  bool get isInitialized => _isInitialized.value;
  String get sessionToken => _sessionToken.value;

  // Storage keys
  static const String _userKey = AppConstants.userDataKey;
  static const String _sessionKey = AppConstants.sessionTokenKey;

  /// Load initial data - called from main.dart
  Future<void> loadInitialData() async {
    Get.log('🔄 AuthService: Starting to load initial data...');

    try {
      await _loadUserFromStorage();
      _isInitialized.value = true;

      Get.log('✅ AuthService: Initial data loaded successfully');
      Get.log(
        '📊 AuthService: isLoggedIn = $isLoggedIn, user = ${currentUser?.name}',
      );

      // If user is logged in, optionally navigate to home
      // But we let AuthController handle this to avoid double navigation
      if (isLoggedIn) {
        Get.log('🏠 AuthService: User is logged in, ready for routing');
      } else {
        Get.log('🔐 AuthService: User not logged in, auth required');
      }
    } catch (e) {
      Get.log('❌ AuthService: Error loading initial data: $e');
      _isInitialized.value = true; // Set true even on error so app doesn't hang
    }
  }

  /// Load user data and session from local storage
  Future<void> _loadUserFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Load session token first
      final sessionToken = prefs.getString(_sessionKey);
      Get.log('🔑 Loading session token: ${sessionToken?.substring(0, 10)}...');

      if (sessionToken != null && sessionToken.isNotEmpty) {
        _sessionToken.value = sessionToken;

        // Load user data
        final userJson = prefs.getString(_userKey);
        Get.log('👤 Loading user data: ${userJson?.substring(0, 50)}...');

        if (userJson != null && userJson.isNotEmpty) {
          final userData = json.decode(userJson);
          _currentUser.value = User.fromJson(userData);

          Get.log('✅ User data loaded: ${_currentUser.value?.name}');
          Get.log(
            '📊 Final Auth State: isLoggedIn=${isLoggedIn}, user=${_currentUser.value?.name}, session=${_sessionToken.value.isNotEmpty}',
          );
        } else {
          Get.log(
            '⚠️ No user data found but session exists, keeping session for now',
          );
          // Don't clear session token immediately - maybe user data can be fetched from server
        }
      } else {
        Get.log('ℹ️ No session token found');
      }
    } catch (e) {
      Get.log('❌ Error loading from storage: $e');
      // Don't clear session on error - could be temporary storage issue
    }
  }

  /// Save user data and session to local storage
  Future<void> _saveUserToStorage(User user, String sessionToken) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Save session token
      await prefs.setString(_sessionKey, sessionToken);
      _sessionToken.value = sessionToken;

      // Save user data
      final userJson = json.encode(user.toJson());
      await prefs.setString(_userKey, userJson);
      _currentUser.value = user;

      Get.log('User data saved to storage: ${user.name}');
    } catch (e) {
      Get.log('Error saving user to storage: $e');
      throw Exception('Failed to save user data');
    }
  }

  /// Clear session data from storage
  Future<void> _clearSession() async {
    try {
      Get.log('🧹 CLEARING SESSION - Called from:');
      Get.log(StackTrace.current.toString());

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_userKey);
      await prefs.remove(_sessionKey);

      _currentUser.value = null;
      _sessionToken.value = '';

      Get.log('Session cleared from storage');
    } catch (e) {
      Get.log('Error clearing session: $e');
    }
  }

  /// Validate current session by checking profile
  Future<bool> _validateSession() async {
    if (_sessionToken.value.isEmpty) {
      Get.log('🔍 Session validation: No session token');
      return false;
    }

    try {
      Get.log(
        '🔍 Validating session with token: ${_sessionToken.value.substring(0, 10)}...',
      );
      final response = await _apiService.getProfile(_sessionToken.value);
      if (response.success && response.data != null) {
        // Update user data with latest from server
        _currentUser.value = response.data;
        Get.log(
          '✅ Session validation successful, user: ${response.data?.name}',
        );
        return true;
      } else {
        Get.log('⚠️ Session validation failed: ${response.message}');
        // Clear invalid session immediately
        await _clearSession();
        return false;
      }
    } catch (e) {
      Get.log('⚠️ Session validation error: $e');
      // Clear session on network error - this prevents infinite loops
      await _clearSession();
      return false;
    }
  }

  /// Login with username/email and password
  Future<ApiResponse<User>> login(String username, String password) async {
    Get.log('🔐 AuthService: Starting login for: $username');
    _isLoading.value = true;

    try {
      final loginRequest = LoginRequest(username: username, password: password);

      final response = await _apiService.login(loginRequest);
      Get.log(
        '📡 AuthService: Login API response - success: ${response.success}',
      );

      if (response.success && response.data != null) {
        final user = response.data!;
        final sessionToken = user.sessionId ?? '';
        Get.log(
          'DEBUG AUTH SERVICE - after login: phone=${user.phone}, position=${user.position}',
        );

        if (sessionToken.isNotEmpty) {
          // Save session and user data
          await _saveUserToStorage(user, sessionToken);

          // Ambil data profile lengkap dari API
          final profileResponse = await getProfile();
          if (profileResponse.success && profileResponse.data != null) {
            Get.log(
              'DEBUG AUTH SERVICE - after getProfile (post-login): phone=${profileResponse.data!.phone}, position=${profileResponse.data!.position}',
            );
          }

          Get.log(
            '✅ AuthService: Login completed successfully for user: ${user.name}',
          );
          return ApiResponse<User>(
            success: true,
            message: 'Login successful',
            data: user,
          );
        } else {
          Get.log('❌ AuthService: No session token received');
          return ApiResponse<User>(
            success: false,
            message: 'No session token received',
          );
        }
      } else {
        Get.log('❌ AuthService: Login failed - ${response.message}');
        return ApiResponse<User>(success: false, message: response.message);
      }
    } catch (e) {
      Get.log('❌ AuthService: Login error: $e');
      return ApiResponse<User>(
        success: false,
        message: 'Login failed: ${e.toString()}',
      );
    } finally {
      _isLoading.value = false;
    }
  }

  /// Register new user
  Future<ApiResponse<User>> register(
    String username,
    String name,
    String email,
    String password,
    String? confirmPassword,
    String? phone,
  ) async {
    _isLoading.value = true;

    try {
      final registerRequest = RegisterRequest(
        username: username,
        name: name,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
        phone: phone,
      );

      final response = await _apiService.register(registerRequest);

      if (response.success) {
        // After successful registration, try to login
        await Future.delayed(Duration(milliseconds: 500));
        return await login(username, password);
      } else {
        return ApiResponse<User>(success: false, message: response.message);
      }
    } catch (e) {
      Get.log('Registration error: $e');
      return ApiResponse<User>(
        success: false,
        message: 'Registration failed: ${e.toString()}',
      );
    } finally {
      _isLoading.value = false;
    }
  }

  /// Logout user
  Future<ApiResponse<void>> logout() async {
    _isLoading.value = true;

    try {
      // Call logout API if we have a session token
      if (_sessionToken.value.isNotEmpty) {
        try {
          await _apiService.logout(_sessionToken.value);
        } catch (e) {
          Get.log('Logout API call failed: $e');
          // Continue with local logout even if API fails
        }
      }

      // Clear local session regardless of API response
      await _clearSession();

      Get.log('Logout completed');
      return ApiResponse<void>(success: true, message: 'Logout successful');
    } catch (e) {
      Get.log('Logout error: $e');
      // Still clear local session even if API call fails
      await _clearSession();

      return ApiResponse<void>(success: true, message: 'Logout completed');
    } finally {
      _isLoading.value = false;
    }
  }

  /// Get current user profile
  Future<ApiResponse<User>> getProfile() async {
    try {
      if (_sessionToken.value.isEmpty) {
        return ApiResponse<User>(success: false, message: 'No active session');
      }

      final response = await _apiService.getProfile(_sessionToken.value);
      Get.log('API PROFILE RESPONSE: ${response}');

      if (response.success && response.data != null) {
        // Update stored user data
        final user = response.data!;
        Get.log(
          'DEBUG AUTH SERVICE - after getProfile: phone=${user.phone}, position=${user.position}',
        );
        _currentUser.value = user;

        // Update storage
        await _saveUserToStorage(user, _sessionToken.value);

        return response;
      } else {
        // Profile fetch failed, might mean session expired
        if (response.message.toLowerCase().contains('unauthorized') ||
            response.message.toLowerCase().contains('expired')) {
          await _clearSession();
        }
        return response;
      }
    } catch (e) {
      Get.log('Get profile error: $e');
      return ApiResponse<User>(
        success: false,
        message: 'Failed to get profile: ${e.toString()}',
      );
    }
  }

  /// Check if user is authenticated
  /// Check if user is authenticated - simple check without API call
  Future<bool> isAuthenticated() async {
    // Simple check: user data exists and session token is present
    return isLoggedIn; // This checks both currentUser != null && sessionToken.isNotEmpty
  }

  /// Check if user is authenticated with server validation
  Future<bool> isAuthenticatedWithValidation() async {
    if (!isLoggedIn) return false;

    // Validate session with server
    return await _validateSession();
  }

  /// Refresh user data
  Future<void> refreshUser() async {
    if (isLoggedIn) {
      await getProfile();
    }
  }

  /// Change password
  Future<ApiResponse<void>> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    _isLoading.value = true;

    try {
      if (_sessionToken.value.isEmpty) {
        return ApiResponse<void>(success: false, message: 'No active session');
      }

      final response = await _apiService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        sessionToken: _sessionToken.value,
      );

      if (response.success) {
        Get.log('✅ AuthService: Password changed successfully');
        return ApiResponse<void>(success: true, message: response.message);
      } else {
        Get.log('❌ AuthService: Password change failed - ${response.message}');

        // Check if session expired
        if (response.message.toLowerCase().contains('unauthorized') ||
            response.message.toLowerCase().contains('expired') ||
            response.message.toLowerCase().contains('invalid session')) {
          await _clearSession();
          Get.offAllNamed('/auth');
        }

        return ApiResponse<void>(success: false, message: response.message);
      }
    } catch (e) {
      Get.log('❌ AuthService: Password change error: $e');
      return ApiResponse<void>(
        success: false,
        message: 'Password change failed: ${e.toString()}',
      );
    } finally {
      _isLoading.value = false;
    }
  }
}
