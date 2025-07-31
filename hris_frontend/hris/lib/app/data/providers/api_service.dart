import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'dart:developer' as developer;
import '../models/user_model.dart';
import '../models/attendance_model.dart';
import '../../config/app_constants.dart';
import '../../services/settings_service.dart';
import '../../services/auth_service.dart';

class ApiService extends GetxService {
  // Fetch course detail (slides & progress) from Odoo
  Future<ApiResponse<Map<String, dynamic>>> fetchCourseDetailFromOdoo(
    dynamic courseId,
  ) async {
    try {
      final url = '$baseUrl/api/elearning/course_detail';
      final response = await _client
          .post(
            Uri.parse(url),
            headers: _headers,
            body: '{"course_id": $courseId}',
          )
          .timeout(timeoutDuration);
      if (response.body.isEmpty) {
        return ApiResponse<Map<String, dynamic>>(
          success: false,
          message: 'Server returned empty response',
        );
      }
      final data = json.decode(response.body);
      final result = data['result'] ?? data;
      if (response.statusCode == 200 &&
          (result['success'] == true || result['success'] == null)) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          message: result['message'] ?? 'Request successful',
          data: result['data'] ?? result,
        );
      } else {
        return ApiResponse<Map<String, dynamic>>(
          success: false,
          message: result['message'] ?? 'Request failed',
        );
      }
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  // Fetch eLearning courses from Odoo
  /// Ganti endpoint di bawah sesuai endpoint REST Odoo Anda
  static const String odooCourseEndpoint = '/api/elearning/courses';
  Future<ApiResponse<List<Map<String, dynamic>>>> fetchCoursesFromOdoo() async {
    try {
      final url = '$baseUrl$odooCourseEndpoint';
      final response = await _client
          .post(
            Uri.parse(url),
            headers: _headers,
            body: '{}', // Odoo type='json' biasanya butuh body meski kosong
          )
          .timeout(timeoutDuration);

      if (response.body.isEmpty) {
        return ApiResponse<List<Map<String, dynamic>>>(
          success: false,
          message: 'Server returned empty response',
        );
      }

      // Cek jika respons HTML (bukan JSON)
      if (response.headers['content-type']?.contains('text/html') == true) {
        return ApiResponse<List<Map<String, dynamic>>>(
          success: false,
          message:
              'Server returned HTML instead of JSON. Endpoint $url tidak mengembalikan JSON. Cek endpoint Odoo Anda!',
        );
      }

      final data = json.decode(response.body);
      // Odoo type='json' biasanya return {'result': {success:..., data:...}}
      final result = data['result'] ?? data;
      if (response.statusCode == 200 &&
          (result['success'] == true || result['success'] == null)) {
        final List<dynamic> rawList = result['data'] ?? result;
        final List<Map<String, dynamic>> courseList = rawList
            .cast<Map<String, dynamic>>();
        return ApiResponse<List<Map<String, dynamic>>>(
          success: true,
          message: result['message'] ?? 'Request successful',
          data: courseList,
        );
      } else {
        return ApiResponse<List<Map<String, dynamic>>>(
          success: false,
          message: result['message'] ?? 'Request failed',
        );
      }
    } on FormatException catch (e) {
      return ApiResponse<List<Map<String, dynamic>>>(
        success: false,
        message: 'Invalid JSON response: ${e.toString()}',
      );
    } catch (e) {
      return ApiResponse<List<Map<String, dynamic>>>(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  final SettingsService _settingsService = Get.find<SettingsService>();

  String get baseUrl => _settingsService.fullApiUrl;
  static const Duration timeoutDuration = Duration(
    milliseconds: AppConstants.connectTimeout,
  );

  final http.Client _client = http.Client();

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Map<String, String> _headersWithAuth(String sessionToken) => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'Authorization': 'Bearer $sessionToken',
  };

  @override
  void onClose() {
    _client.close();
    super.onClose();
  }

  Future<ApiResponse<T>> _handleRequest<T>(
    Future<http.Response> Function() request,
    T Function(Map<String, dynamic>) parser,
  ) async {
    try {
      final response = await request().timeout(timeoutDuration);

      developer.log(
        'Response status: ${response.statusCode}',
        name: 'ApiService',
      );
      developer.log(
        'Response headers: ${response.headers}',
        name: 'ApiService',
      );
      developer.log('Response body: ${response.body}', name: 'ApiService');

      if (response.body.isEmpty) {
        return ApiResponse<T>(
          success: false,
          message: 'Server mengembalikan respons kosong',
        );
      }

      // Check if response is HTML (common for 404 or server errors)
      if (response.headers['content-type']?.contains('text/html') == true) {
        return ApiResponse<T>(
          success: false,
          message:
              'Server mengembalikan HTML alih-alih JSON. Periksa URL server dan pastikan endpoint API ada.',
        );
      }

      final data = json.decode(response.body);

      // Handle 401 Unauthorized globally
      if (response.statusCode == 401) {
        developer.log(
          'Unauthorized access - redirecting to login',
          name: 'ApiService',
        );

        // Clear session and navigate to login
        try {
          final authService = Get.find<AuthService>();
          await authService.logout();
        } catch (e) {
          developer.log('Error clearing auth session: $e', name: 'ApiService');
        }

        Get.offAllNamed('/auth');

        return ApiResponse<T>(
          success: false,
          message: data['message'] ?? 'Session expired. Please login again.',
        );
      }

      if (response.statusCode == 200 && data['success'] == true) {
        final rawData = data['data'];

        if (rawData != null) {
          final parsedData = parser(rawData);
          return ApiResponse<T>(
            success: true,
            message: data['message'] ?? 'Request successful',
            data: parsedData,
          );
        } else {
          return ApiResponse<T>(
            success: true,
            message: data['message'] ?? 'Request successful',
            data: null,
          );
        }
      } else {
        return ApiResponse<T>(
          success: false,
          message: data['message'] ?? 'Request failed',
        );
      }
    } on TimeoutException {
      developer.log('Request timeout', name: 'ApiService');
      return ApiResponse<T>(
        success: false,
        message:
            'Proses memakan waktu terlalu lama. Periksa koneksi internet Anda dan coba lagi.',
      );
    } on SocketException catch (e) {
      developer.log('Network connection error: $e', name: 'ApiService');
      return ApiResponse<T>(
        success: false,
        message:
            'Tidak ada koneksi internet. Periksa pengaturan jaringan Anda.',
      );
    } on HttpException catch (e) {
      developer.log('HTTP error occurred: $e', name: 'ApiService');
      return ApiResponse<T>(
        success: false,
        message: 'Terjadi masalah pada server. Silakan coba lagi nanti.',
      );
    } on FormatException catch (e) {
      developer.log('Invalid response format: $e', name: 'ApiService');
      return ApiResponse<T>(
        success: false,
        message:
            'Respons server tidak valid. Server mungkin mengembalikan HTML alih-alih JSON.',
      );
    } on http.ClientException catch (e) {
      developer.log('Client connection error: $e', name: 'ApiService');
      return ApiResponse<T>(
        success: false,
        message: 'Kesalahan koneksi. Periksa URL server Anda dan coba lagi.',
      );
    } catch (e) {
      developer.log('Unexpected error: $e', name: 'ApiService');
      return ApiResponse<T>(
        success: false,
        message: 'Terjadi kesalahan yang tidak terduga: ${e.toString()}',
      );
    }
  }

  // Health Check - simple test method
  Future<ApiResponse<String>> healthCheck() async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/api/health'),
        headers: _headers,
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse<String>(
          success: true,
          message: data['message'] ?? 'Health check passed',
          data: data['message'],
        );
      } else {
        return ApiResponse<String>(
          success: false,
          message: data['message'] ?? 'Health check failed',
        );
      }
    } catch (e) {
      return ApiResponse<String>(
        success: false,
        message: 'Kesalahan jaringan: ${e.toString()}',
      );
    }
  }

  // Test server connection
  Future<bool> testConnection() async {
    return await _settingsService.testConnection();
  }

  // Login
  Future<ApiResponse<User>> login(LoginRequest request) async {
    return _handleRequest<User>(
      () => _client.post(
        Uri.parse('$baseUrl${AppConstants.loginEndpoint}'),
        headers: _headers,
        body: json.encode(request.toJson()),
      ),
      (data) => User.fromJson(data),
    );
  }

  // Register
  Future<ApiResponse<User>> register(RegisterRequest request) async {
    return _handleRequest<User>(
      () => _client.post(
        Uri.parse('$baseUrl${AppConstants.registerEndpoint}'),
        headers: _headers,
        body: json.encode(request.toJson()),
      ),
      (data) => User.fromJson(data),
    );
  }

  // Logout (with session)
  Future<ApiResponse<String>> logout(String sessionId) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl${AppConstants.logoutEndpoint}'),
            headers: _headersWithAuth(sessionId),
          )
          .timeout(timeoutDuration);

      if (response.body.isEmpty) {
        return ApiResponse<String>(
          success: false,
          message: 'Server mengembalikan respons kosong',
        );
      }

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return ApiResponse<String>(
          success: true,
          message: data['message'] ?? 'Logout successful',
          data: data['message'] ?? 'Logout successful',
        );
      } else {
        return ApiResponse<String>(
          success: false,
          message: data['message'] ?? 'Logout failed',
        );
      }
    } catch (e) {
      return ApiResponse<String>(
        success: false,
        message: 'Terjadi kesalahan yang tidak terduga: ${e.toString()}',
      );
    }
  }

  // Get Profile (with session)
  Future<ApiResponse<User>> getProfile(String sessionId) async {
    return _handleRequest<User>(
      () => _client.get(
        Uri.parse('$baseUrl${AppConstants.profileEndpoint}'),
        headers: _headersWithAuth(sessionId),
      ),
      (data) => User.fromJson(data),
    );
  }

  // Attendance Dashboard
  Future<ApiResponse<AttendanceDashboard>> getAttendanceDashboard(
    String sessionToken,
  ) async {
    return _handleRequest<AttendanceDashboard>(
      () => _client.get(
        Uri.parse('$baseUrl${AppConstants.attendanceDashboardEndpoint}'),
        headers: _headersWithAuth(sessionToken),
      ),
      (data) => AttendanceDashboard.fromJson(data),
    );
  }

  // Toggle Check-in/Check-out
  Future<ApiResponse<CheckInOutResponse>> toggleCheckInOut(
    String sessionToken,
  ) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl/api/attendance/toggle'),
            headers: _headersWithAuth(sessionToken),
            body: json.encode({}),
          )
          .timeout(Duration(seconds: 15));

      if (response.body.isEmpty) {
        return ApiResponse<CheckInOutResponse>(
          success: false,
          message: 'Server returned empty response',
        );
      }

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final rawData = data['data'];

        if (rawData != null) {
          final parsedData = CheckInOutResponse.fromJson(rawData);
          return ApiResponse<CheckInOutResponse>(
            success: true,
            message: data['message'] ?? 'Request successful',
            data: parsedData,
          );
        } else {
          return ApiResponse<CheckInOutResponse>(
            success: true,
            message: data['message'] ?? 'Request successful',
          );
        }
      } else {
        return ApiResponse<CheckInOutResponse>(
          success: false,
          message: data['message'] ?? 'Request failed',
        );
      }
    } catch (e) {
      return ApiResponse<CheckInOutResponse>(
        success: false,
        message: 'Kesalahan: ${e.toString()}',
      );
    }
  }

  // Toggle Check-in/Check-out with GPS and Camera
  Future<ApiResponse<CheckInOutResponse>> toggleCheckInOutWithLocation({
    required String sessionToken,
    required String latitude,
    required String longitude,
    required String location,
    required String cameraImage,
    String notes = '',
  }) async {
    try {
      final requestBody = {
        'latitude': latitude,
        'longitude': longitude,
        'location': location,
        'camera_image': cameraImage,
        'notes': notes,
      };

      final response = await _client
          .post(
            Uri.parse('$baseUrl/api/attendance/toggle'),
            headers: _headersWithAuth(sessionToken),
            body: json.encode(requestBody),
          )
          .timeout(Duration(seconds: 15));

      if (response.body.isEmpty) {
        return ApiResponse<CheckInOutResponse>(
          success: false,
          message: 'Server returned empty response',
        );
      }

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final rawData = data['data'];

        if (rawData != null) {
          final parsedData = CheckInOutResponse.fromJson(rawData);
          return ApiResponse<CheckInOutResponse>(
            success: true,
            message: data['message'] ?? 'Request successful',
            data: parsedData,
          );
        } else {
          return ApiResponse<CheckInOutResponse>(
            success: true,
            message: data['message'] ?? 'Request successful',
          );
        }
      } else {
        return ApiResponse<CheckInOutResponse>(
          success: false,
          message: data['message'] ?? 'Request failed',
        );
      }
    } catch (e) {
      developer.log('Toggle check-in/out with location error: $e');
      return ApiResponse<CheckInOutResponse>(
        success: false,
        message: 'Network error: $e',
      );
    }
  }

  // Get Departments
  Future<ApiResponse<List<Map<String, dynamic>>>> getDepartments() async {
    try {
      final response = await _client
          .get(Uri.parse('$baseUrl/api/departments'), headers: _headers)
          .timeout(timeoutDuration);

      if (response.body.isEmpty) {
        return ApiResponse<List<Map<String, dynamic>>>(
          success: false,
          message: 'Server returned empty response',
        );
      }

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final departmentList = List<Map<String, dynamic>>.from(data['data']);
        return ApiResponse<List<Map<String, dynamic>>>(
          success: true,
          message: data['message'] ?? 'Departments retrieved successfully',
          data: departmentList,
        );
      } else {
        return ApiResponse<List<Map<String, dynamic>>>(
          success: false,
          message: data['message'] ?? 'Failed to retrieve departments',
        );
      }
    } catch (e) {
      return ApiResponse<List<Map<String, dynamic>>>(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  // Submit Leave Request
  Future<ApiResponse<Map<String, dynamic>>> submitLeaveRequest(
    Map<String, dynamic> leaveData,
  ) async {
    try {
      // Get session token from AuthService
      final authService = Get.find<AuthService>();
      final sessionToken = authService.sessionToken;

      if (sessionToken.isEmpty) {
        developer.log('❌ No session token found', name: 'ApiService');
        return ApiResponse<Map<String, dynamic>>(
          success: false,
          message: 'Session token not found. Please login again.',
        );
      }

      developer.log(
        '📤 Submitting leave with token: ${sessionToken.substring(0, 10)}...',
        name: 'ApiService',
      );
      developer.log('📋 Leave data: $leaveData', name: 'ApiService');

      final uri = Uri.parse('$baseUrl/api/leaves');
      final headers = _headersWithAuth(sessionToken);

      developer.log('🌐 Request URL: $uri', name: 'ApiService');
      developer.log('📨 Request headers: $headers', name: 'ApiService');

      final response = await _client
          .post(
            uri,
            headers: headers, // Fix: Use headers with auth token
            body: json.encode(leaveData),
          )
          .timeout(Duration(seconds: 30)); // Increase timeout to 30 seconds

      developer.log(
        '📥 Response status: ${response.statusCode}',
        name: 'ApiService',
      );
      developer.log('📄 Response body: ${response.body}', name: 'ApiService');

      if (response.body.isEmpty) {
        developer.log('❌ Server returned empty response', name: 'ApiService');
        return ApiResponse<Map<String, dynamic>>(
          success: false,
          message: 'Server returned empty response',
        );
      }

      final data = json.decode(response.body);
      developer.log('✅ Parsed response data: $data', name: 'ApiService');

      if (response.statusCode == 200 && data['success'] == true) {
        developer.log(
          '🎉 Leave request submitted successfully!',
          name: 'ApiService',
        );
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          message: data['message'] ?? 'Leave request submitted successfully',
          data: data['data'],
        );
      } else {
        developer.log('❌ Server error: ${data['message']}', name: 'ApiService');
        developer.log(
          '🔍 Response status: ${response.statusCode}',
          name: 'ApiService',
        );
        developer.log('📄 Full response: $data', name: 'ApiService');

        // Forward backend error message directly
        String backendMessage =
            data['message'] ?? 'Failed to submit leave request';

        return ApiResponse<Map<String, dynamic>>(
          success: false,
          message: backendMessage,
        );
      }
    } on TimeoutException {
      developer.log('Submit leave request timeout', name: 'ApiService');
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message:
            'Proses memakan waktu terlalu lama. Permohonan cuti mungkin sudah diproses. Silakan periksa riwayat cuti Anda.',
      );
    } on SocketException catch (e) {
      developer.log('Submit leave network error: $e', name: 'ApiService');
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message:
            'Koneksi internet bermasalah. Periksa koneksi internet Anda dan coba lagi.',
      );
    } on HttpException catch (e) {
      developer.log('Submit leave HTTP error: $e', name: 'ApiService');
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'Terjadi masalah komunikasi dengan server. Silakan coba lagi.',
      );
    } catch (e) {
      developer.log('Submit leave unexpected error: $e', name: 'ApiService');

      // If we got a ClientException but suspect the request might have succeeded,
      // let's give a more helpful error message
      String errorMessage =
          'Terjadi kesalahan yang tidak terduga: ${e.toString()}';
      if (e.toString().contains('ClientException') ||
          e.toString().contains('Failed to fetch')) {
        errorMessage =
            'Terjadi gangguan koneksi. Permohonan cuti mungkin sudah berhasil dikirim. Silakan periksa riwayat cuti untuk memastikan.';
      }

      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: errorMessage,
      );
    }
  }

  // Get Leave Types
  Future<ApiResponse<List<Map<String, dynamic>>>> getLeaveTypes() async {
    try {
      // Get session token from AuthService for authenticated request
      final authService = Get.find<AuthService>();
      final sessionToken = authService.sessionToken;

      // Use authenticated headers if token is available
      final headers = sessionToken.isNotEmpty
          ? _headersWithAuth(sessionToken)
          : _headers;

      developer.log(
        '📋 Getting leave types with auth: ${sessionToken.isNotEmpty}',
        name: 'ApiService',
      );

      final response = await _client
          .get(Uri.parse('$baseUrl/api/leave-types'), headers: headers)
          .timeout(timeoutDuration);

      if (response.body.isEmpty) {
        developer.log('❌ Empty response for leave types', name: 'ApiService');
        return ApiResponse<List<Map<String, dynamic>>>(
          success: false,
          message: 'Server returned empty response',
        );
      }

      final data = json.decode(response.body);
      developer.log('📥 Leave types response: $data', name: 'ApiService');

      if (response.statusCode == 200 && data['success'] == true) {
        final leaveTypesList = List<Map<String, dynamic>>.from(data['data']);
        developer.log(
          '✅ Retrieved ${leaveTypesList.length} leave types',
          name: 'ApiService',
        );
        return ApiResponse<List<Map<String, dynamic>>>(
          success: true,
          message: data['message'] ?? 'Leave types retrieved successfully',
          data: leaveTypesList,
        );
      } else {
        developer.log(
          '❌ Leave types API error: ${data['message']}',
          name: 'ApiService',
        );
        return ApiResponse<List<Map<String, dynamic>>>(
          success: false,
          message: data['message'] ?? 'Failed to retrieve leave types',
        );
      }
    } catch (e) {
      developer.log('❌ Leave types exception: $e', name: 'ApiService');
      return ApiResponse<List<Map<String, dynamic>>>(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  // === OVERTIME METHODS === //

  // Submit Overtime Request
  Future<ApiResponse<Map<String, dynamic>>> submitOvertimeRequest(
    Map<String, dynamic> overtimeData,
  ) async {
    try {
      // Get session token from AuthService
      final authService = Get.find<AuthService>();
      final sessionToken = authService.sessionToken;

      if (sessionToken.isEmpty) {
        developer.log('❌ No session token found', name: 'ApiService');
        return ApiResponse<Map<String, dynamic>>(
          success: false,
          message: 'Session token not found. Please login again.',
        );
      }

      developer.log(
        '📤 Submitting overtime with token: ${sessionToken.substring(0, 10)}...',
        name: 'ApiService',
      );
      developer.log('📋 Overtime data: $overtimeData', name: 'ApiService');

      final response = await _client
          .post(
            Uri.parse('$baseUrl/api/overtime/submit'),
            headers: _headersWithAuth(sessionToken),
            body: json.encode(overtimeData),
          )
          .timeout(Duration(seconds: 30));

      developer.log(
        '📥 Response status: ${response.statusCode}',
        name: 'ApiService',
      );
      developer.log('📄 Response body: ${response.body}', name: 'ApiService');

      if (response.body.isEmpty) {
        return ApiResponse<Map<String, dynamic>>(
          success: false,
          message: 'Server returned empty response',
        );
      }

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          message: data['message'] ?? 'Overtime request submitted successfully',
          data: data['data'],
        );
      } else {
        return ApiResponse<Map<String, dynamic>>(
          success: false,
          message: data['message'] ?? 'Failed to submit overtime request',
        );
      }
    } catch (e) {
      developer.log('❌ Overtime submission error: $e', name: 'ApiService');
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  // Get Overtime Types
  Future<ApiResponse<List<Map<String, dynamic>>>> getOvertimeTypes() async {
    try {
      // Get session token from AuthService for authenticated request
      final authService = Get.find<AuthService>();
      final sessionToken = authService.sessionToken;

      // Use authenticated headers if token is available
      final headers = sessionToken.isNotEmpty
          ? _headersWithAuth(sessionToken)
          : _headers;

      developer.log(
        '📋 Getting overtime types with auth: ${sessionToken.isNotEmpty}',
        name: 'ApiService',
      );

      final response = await _client
          .get(Uri.parse('$baseUrl/api/overtime-types'), headers: headers)
          .timeout(timeoutDuration);

      if (response.body.isEmpty) {
        return ApiResponse<List<Map<String, dynamic>>>(
          success: false,
          message: 'Server returned empty response',
        );
      }

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        List<Map<String, dynamic>> overtimeTypes =
            List<Map<String, dynamic>>.from(data['data']);
        return ApiResponse<List<Map<String, dynamic>>>(
          success: true,
          message: data['message'] ?? 'Overtime types retrieved successfully',
          data: overtimeTypes,
        );
      } else {
        return ApiResponse<List<Map<String, dynamic>>>(
          success: false,
          message: data['message'] ?? 'Failed to get overtime types',
        );
      }
    } catch (e) {
      String errorMessage = 'Network error occurred';
      if (e is SocketException) {
        errorMessage = 'No internet connection';
      } else if (e is TimeoutException) {
        errorMessage = 'Request timeout';
      } else if (e is FormatException) {
        errorMessage = 'Invalid response format';
      }

      Get.log(
        '❌ API Error (getOvertimeTypes): $errorMessage - ${e.toString()}',
      );
      return ApiResponse<List<Map<String, dynamic>>>(
        success: false,
        message: errorMessage,
      );
    }
  }

  // === END OVERTIME METHODS === //

  // Change Password
  Future<ApiResponse<Map<String, dynamic>>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String sessionToken,
  }) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl/api/auth/change-password'),
            headers: _headersWithAuth(sessionToken),
            body: json.encode({
              'current_password': currentPassword,
              'new_password': newPassword,
            }),
          )
          .timeout(timeoutDuration);

      if (response.body.isEmpty) {
        return ApiResponse<Map<String, dynamic>>(
          success: false,
          message: 'Server returned empty response',
        );
      }

      final data = json.decode(response.body);

      // Handle 401 Unauthorized
      if (response.statusCode == 401) {
        try {
          final authService = Get.find<AuthService>();
          await authService.logout();
        } catch (e) {
          developer.log('Error clearing auth session: $e', name: 'ApiService');
        }
        Get.offAllNamed('/auth');

        return ApiResponse<Map<String, dynamic>>(
          success: false,
          message: data['message'] ?? 'Session expired. Please login again.',
        );
      }

      if (response.statusCode == 200 && data['success'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          message: data['message'] ?? 'Password changed successfully',
          data: data['data'],
        );
      } else {
        return ApiResponse<Map<String, dynamic>>(
          success: false,
          message: data['message'] ?? 'Failed to change password',
        );
      }
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  // Submit Resignation Request
  Future<ApiResponse<Map<String, dynamic>>> submitResignation({
    required String sessionToken,
    required DateTime resignDate,
    required String reason,
  }) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl/api/resignation'),
            headers: _headersWithAuth(sessionToken),
            body: json.encode({
              'resign_date': resignDate.toIso8601String(),
              'reason': reason,
            }),
          )
          .timeout(timeoutDuration);

      if (response.body.isEmpty) {
        return ApiResponse<Map<String, dynamic>>(
          success: false,
          message: 'Server returned empty response',
        );
      }

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          message: data['message'] ?? 'Resignation submitted successfully',
          data: data['data'],
        );
      } else {
        return ApiResponse<Map<String, dynamic>>(
          success: false,
          message: data['message'] ?? 'Failed to submit resignation',
        );
      }
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  // Check-In (GPS)
  Future<ApiResponse<Map<String, dynamic>>> checkIn({
    required String sessionToken,
    required int employeeId,
    required String latitude,
    required String longitude,
    required String location,
    String notes = '',
  }) async {
    return _handleRequest<Map<String, dynamic>>(
      () => _client.post(
        Uri.parse('$baseUrl/api/attendance/checkin'),
        headers: _headersWithAuth(sessionToken),
        body: json.encode({
          'employee_id': employeeId,
          'latitude': latitude,
          'longitude': longitude,
          'location': location,
          'notes': notes,
        }),
      ),
      (data) => data,
    );
  }

  // Update office location
  Future<ApiResponse<Map<String, dynamic>>> updateOfficeLocation({
    required String sessionToken,
    required double latitude,
    required double longitude,
  }) async {
    return _handleRequest<Map<String, dynamic>>(
      () => _client.post(
        Uri.parse('$baseUrl/api/attendance/office-location'),
        headers: _headersWithAuth(sessionToken),
        body: json.encode({'latitude': latitude, 'longitude': longitude}),
      ),
      (data) => data,
    );
  }

  // Get office location
  Future<ApiResponse<Map<String, dynamic>>> getOfficeLocation({
    required String sessionToken,
  }) async {
    return _handleRequest<Map<String, dynamic>>(
      () => _client.get(
        Uri.parse('$baseUrl/api/attendance/office-location'),
        headers: _headersWithAuth(sessionToken),
      ),
      (data) => data,
    );
  }

  // Update employee profile
  Future<ApiResponse<Map<String, dynamic>>> updateEmployee({
    required String sessionToken,
    required int employeeId,
    required Map<String, dynamic> data,
  }) async {
    return _handleRequest<Map<String, dynamic>>(
      () => _client.put(
        Uri.parse('$baseUrl/api/employees/$employeeId'),
        headers: _headersWithAuth(sessionToken),
        body: json.encode(data),
      ),
      (data) => data,
    );
  }

  // Get attendance history
  Future<ApiResponse<List<dynamic>>> getAttendanceHistory({
    required String sessionToken,
    required String startDate,
    required String endDate,
  }) async {
    return _handleRequest<List<dynamic>>(
      () => _client.get(
        Uri.parse(
          '$baseUrl/api/attendance/history?start_date=$startDate&end_date=$endDate',
        ),
        headers: _headersWithAuth(sessionToken),
      ),
      (data) {
        return (data as List<dynamic>);
      },
    );
  }

  // Get leave history
  Future<ApiResponse<List<dynamic>>> getLeaveHistory(
    String sessionToken,
  ) async {
    return _handleRequest<List<dynamic>>(
      () => _client.get(
        Uri.parse('$baseUrl/api/leave/history'),
        headers: _headersWithAuth(sessionToken),
      ),
      (data) {
        return (data as List<dynamic>);
      },
    );
  }

  // Upload employee photo
  Future<ApiResponse<Map<String, dynamic>>> uploadEmployeePhoto({
    required String sessionToken,
    required int userId,
    required List<int> photoBytes,
    required String fileName,
  }) async {
    try {
      Get.log(
        'API: Starting photo upload - Size: ${(photoBytes.length / 1024).toStringAsFixed(1)} KB',
      );

      final uri = Uri.parse('$baseUrl/api/employees/$userId/photo');
      final request = http.MultipartRequest('POST', uri);

      // Add headers with optimized settings
      final headers = _headersWithAuth(sessionToken);
      headers['Connection'] = 'keep-alive'; // Reuse connection
      headers.forEach((key, value) {
        request.headers[key] = value;
      });

      // Add file - simpler version without content type
      request.files.add(
        http.MultipartFile.fromBytes('photo', photoBytes, filename: fileName),
      );

      Get.log('API: Sending request...');

      // Reduced timeout for faster failure detection
      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 10), // Reduced from default timeout
        onTimeout: () {
          throw TimeoutException(
            'Upload timeout - try with smaller image',
            const Duration(seconds: 10),
          );
        },
      );

      Get.log(
        'API: Response received - Status: ${streamedResponse.statusCode}',
      );
      final response = await http.Response.fromStream(streamedResponse);

      if (response.body.isEmpty) {
        return ApiResponse<Map<String, dynamic>>(
          success: false,
          message: 'Server returned empty response',
        );
      }

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        Get.log('API: Photo upload successful');
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          message: data['message'] ?? 'Photo uploaded successfully',
          data: data['data'],
        );
      } else {
        Get.log('API: Photo upload failed - ${data['message']}');
        return ApiResponse<Map<String, dynamic>>(
          success: false,
          message: data['message'] ?? 'Failed to upload photo',
        );
      }
    } catch (e) {
      Get.log('API: Photo upload error - $e');
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'Error uploading photo: ${e.toString()}',
      );
    }
  }

  // Get employee photo info
  Future<ApiResponse<Map<String, dynamic>>> getEmployeePhotoInfo({
    required String sessionToken,
    required int userId,
  }) async {
    return _handleRequest<Map<String, dynamic>>(
      () => _client.get(
        Uri.parse('$baseUrl/api/employees/$userId/photo'),
        headers: _headersWithAuth(sessionToken),
      ),
      (data) => data,
    );
  }

  // Delete employee photo
  Future<ApiResponse<Map<String, dynamic>>> deleteEmployeePhoto({
    required String sessionToken,
    required int userId,
  }) async {
    return _handleRequest<Map<String, dynamic>>(
      () => _client.delete(
        Uri.parse('$baseUrl/api/employees/$userId/photo'),
        headers: _headersWithAuth(sessionToken),
      ),
      (data) => data,
    );
  }

  // Download image from URL
  Future<List<int>?> downloadImage(
    String imageUrl, {
    String? sessionToken,
  }) async {
    try {
      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

      // Add session token as Authorization Bearer if provided
      if (sessionToken != null && sessionToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $sessionToken';
      }

      final response = await _client
          .get(Uri.parse(imageUrl), headers: headers)
          .timeout(timeoutDuration);

      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }
}

// Response wrapper class
class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;

  ApiResponse({required this.success, required this.message, this.data});

  @override
  String toString() {
    return 'ApiResponse{success: $success, message: $message, data: $data}';
  }
}
