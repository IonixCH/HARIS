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

class ApiService extends GetxService {
  final SettingsService _settingsService = Get.find<SettingsService>();
  
  String get baseUrl => _settingsService.fullApiUrl;
  static const Duration timeoutDuration = Duration(milliseconds: AppConstants.connectTimeout);
  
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
      
      if (response.body.isEmpty) {
        return ApiResponse<T>(
          success: false,
          message: 'Server returned empty response',
        );
      }

      final data = json.decode(response.body);
      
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
    } on SocketException {
      developer.log('Network connection error', name: 'ApiService');
      return ApiResponse<T>(
        success: false,
        message: 'No internet connection. Please check your network.',
      );
    } on HttpException {
      developer.log('HTTP error occurred', name: 'ApiService');
      return ApiResponse<T>(
        success: false,
        message: 'Server error occurred. Please try again later.',
      );
    } on FormatException {
      developer.log('Invalid response format', name: 'ApiService');
      return ApiResponse<T>(
        success: false,
        message: 'Invalid response from server.',
      );
    } catch (e) {
      developer.log('Unexpected error: $e', name: 'ApiService');
      return ApiResponse<T>(
        success: false,
        message: 'An unexpected error occurred: ${e.toString()}',
      );
    }
  }

  // Health Check - simple test method
  Future<ApiResponse<String>> healthCheck() async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/health'),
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
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Test server connection
  Future<bool> testConnection() async {
    try {
      developer.log('Testing connection to: ${_settingsService.baseUrl}', name: 'ApiService');
      
      final response = await _client.get(
        Uri.parse('${_settingsService.baseUrl}/web/database/selector'),
        headers: {'Accept': 'application/json'},
      ).timeout(Duration(seconds: 10));
      
      final success = response.statusCode == 200;
      developer.log('Connection test result: $success (Status: ${response.statusCode})', name: 'ApiService');
      
      return success;
    } catch (e) {
      developer.log('Connection test failed: $e', name: 'ApiService');
      return false;
    }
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
      final response = await _client.post(
        Uri.parse('$baseUrl${AppConstants.logoutEndpoint}'),
        headers: _headersWithAuth(sessionId),
      ).timeout(timeoutDuration);
      
      if (response.body.isEmpty) {
        return ApiResponse<String>(
          success: false,
          message: 'Server returned empty response',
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
        message: 'An unexpected error occurred: ${e.toString()}',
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
  Future<ApiResponse<AttendanceDashboard>> getAttendanceDashboard(String sessionToken) async {
    return _handleRequest<AttendanceDashboard>(
      () => _client.get(
        Uri.parse('$baseUrl${AppConstants.attendanceDashboardEndpoint}'),
        headers: _headersWithAuth(sessionToken),
      ),
      (data) => AttendanceDashboard.fromJson(data),
    );
  }

  // Toggle Check-in/Check-out
  Future<ApiResponse<CheckInOutResponse>> toggleCheckInOut(String sessionToken) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/attendance/toggle'),
        headers: _headersWithAuth(sessionToken),
        body: json.encode({}),
      ).timeout(Duration(seconds: 15));
      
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
        message: 'Error: ${e.toString()}',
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

      final response = await _client.post(
        Uri.parse('$baseUrl/attendance/toggle'),
        headers: _headersWithAuth(sessionToken),
        body: json.encode(requestBody),
      ).timeout(Duration(seconds: 15));
      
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
      final response = await _client.get(
        Uri.parse('$baseUrl/departments'),
        headers: _headers,
      ).timeout(timeoutDuration);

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
  Future<ApiResponse<Map<String, dynamic>>> submitLeaveRequest(Map<String, dynamic> leaveData) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/leaves'),
        headers: _headers,
        body: json.encode(leaveData),
      ).timeout(timeoutDuration);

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
          message: data['message'] ?? 'Leave request submitted successfully',
          data: data['data'],
        );
      } else {
        return ApiResponse<Map<String, dynamic>>(
          success: false,
          message: data['message'] ?? 'Failed to submit leave request',
        );
      }
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  // Submit Overtime Request  
  Future<ApiResponse<Map<String, dynamic>>> submitOvertimeRequest(Map<String, dynamic> overtimeData) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/overtime'),
        headers: _headers,
        body: json.encode(overtimeData),
      ).timeout(timeoutDuration);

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
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  // Change Password
  Future<ApiResponse<Map<String, dynamic>>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String sessionToken,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/auth/change-password'),
        headers: _headersWithAuth(sessionToken),
        body: json.encode({
          'current_password': currentPassword,
          'new_password': newPassword,
        }),
      ).timeout(timeoutDuration);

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
      final response = await _client.post(
        Uri.parse('$baseUrl/resignation'),
        headers: _headersWithAuth(sessionToken),
        body: json.encode({
          'resign_date': resignDate.toIso8601String(),
          'reason': reason,
        }),
      ).timeout(timeoutDuration);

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

  // Get Leave Types
  Future<ApiResponse<List<Map<String, dynamic>>>> getLeaveTypes() async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/leave-types'),
        headers: _headers,
      ).timeout(timeoutDuration);

      if (response.body.isEmpty) {
        return ApiResponse<List<Map<String, dynamic>>>(
          success: false,
          message: 'Server returned empty response',
        );
      }

      final data = json.decode(response.body);
      
      if (response.statusCode == 200 && data['success'] == true) {
        final leaveTypesList = List<Map<String, dynamic>>.from(data['data']);
        return ApiResponse<List<Map<String, dynamic>>>(
          success: true,
          message: data['message'] ?? 'Leave types retrieved successfully',
          data: leaveTypesList,
        );
      } else {
        return ApiResponse<List<Map<String, dynamic>>>(
          success: false,
          message: data['message'] ?? 'Failed to retrieve leave types',
        );
      }
    } catch (e) {
      return ApiResponse<List<Map<String, dynamic>>>(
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
        Uri.parse('$baseUrl/attendance/checkin'),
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
        Uri.parse('$baseUrl/attendance/office-location'),
        headers: _headersWithAuth(sessionToken),
        body: json.encode({
          'latitude': latitude,
          'longitude': longitude,
        }),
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
        Uri.parse('$baseUrl/attendance/office-location'),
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
        Uri.parse('$baseUrl/employees/$employeeId'),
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
        Uri.parse('$baseUrl/attendance/history?start_date=$startDate&end_date=$endDate'),
        headers: _headersWithAuth(sessionToken),
      ),
      (data) {
        return (data as List<dynamic>);
      },
    );
  }

  // Get leave history
  Future<ApiResponse<List<dynamic>>> getLeaveHistory(String sessionToken) async {
    return _handleRequest<List<dynamic>>(
      () => _client.get(
        Uri.parse('$baseUrl/leave/history'),
        headers: _headersWithAuth(sessionToken),
      ),
      (data) {
        return (data as List<dynamic>);
      },
    );
  }
}
