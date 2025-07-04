import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:8069'; // Untuk Android emulator, gunakan 10.0.2.2 untuk localhost
  static const String apiPath = '/api';
  
  // Singleton pattern
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // Headers untuk request
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Get auth token dari shared preferences
  Future<String?> getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // Set auth token ke shared preferences
  Future<void> setAuthToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  // Login ke Odoo
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$apiPath/auth/login'),
        headers: _headers,
        body: json.encode({
          'jsonrpc': '2.0',
          'method': 'call',
          'params': {
            'db': 'odoo', // Sesuaikan dengan nama database
            'login': email,
            'password': password,
          },
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['result'] != null && data['result']['uid'] != null) {
          // Simpan token/session
          await setAuthToken(data['result']['session_id'] ?? '');
          return {
            'success': true,
            'data': data['result'],
          };
        }
      }
      
      return {
        'success': false,
        'message': 'Login failed',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection error: $e',
      };
    }
  }

  // Get departments
  Future<List<String>> getDepartments() async {
    try {
      final token = await getAuthToken();
      final response = await http.post(
        Uri.parse('$baseUrl$apiPath/departments'),
        headers: {
          ..._headers,
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'jsonrpc': '2.0',
          'method': 'call',
          'params': {
            'model': 'hr.department',
            'method': 'search_read',
            'args': [],
            'kwargs': {
              'fields': ['name'],
            },
          },
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['result'] != null) {
          return (data['result'] as List)
              .map((dept) => dept['name'] as String)
              .toList();
        }
      }
      
      return [];
    } catch (e) {
      print('Error getting departments: $e');
      return [];
    }
  }

  // Submit resignation
  Future<Map<String, dynamic>> submitResignation({
    required String department,
    required String letterPath,
    required DateTime submissionDate,
    required DateTime resignDate,
  }) async {
    try {
      final token = await getAuthToken();
      
      // Upload file terlebih dahulu
      final fileUploadResult = await uploadFile(letterPath, token);
      if (!fileUploadResult['success']) {
        return fileUploadResult;
      }

      final response = await http.post(
        Uri.parse('$baseUrl$apiPath/resignation/submit'),
        headers: {
          ..._headers,
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'jsonrpc': '2.0',
          'method': 'call',
          'params': {
            'model': 'hr.resignation',
            'method': 'create',
            'args': [{
              'department_id': await getDepartmentId(department),
              'resignation_letter': fileUploadResult['attachment_id'],
              'submission_date': submissionDate.toIso8601String(),
              'resign_date': resignDate.toIso8601String(),
              'state': 'draft',
            }],
            'kwargs': {},
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['result'] != null) {
          return {
            'success': true,
            'message': 'Resignation submitted successfully',
            'id': data['result'],
          };
        }
      }
      
      return {
        'success': false,
        'message': 'Failed to submit resignation',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  // Upload file
  Future<Map<String, dynamic>> uploadFile(String filePath, String? token) async {
    try {
      final file = File(filePath);
      final fileName = file.path.split('/').last;
      
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl$apiPath/attachment/upload'),
      );
      
      request.headers.addAll({
        'Authorization': 'Bearer $token',
      });
      
      request.files.add(
        await http.MultipartFile.fromPath('file', filePath),
      );
      
      request.fields['name'] = fileName;
      request.fields['res_model'] = 'hr.resignation';
      
      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      
      if (response.statusCode == 200) {
        final data = json.decode(responseData);
        if (data['result'] != null) {
          return {
            'success': true,
            'attachment_id': data['result']['id'],
          };
        }
      }
      
      return {
        'success': false,
        'message': 'Failed to upload file',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error uploading file: $e',
      };
    }
  }

  // Get department ID by name
  Future<int?> getDepartmentId(String departmentName) async {
    try {
      final token = await getAuthToken();
      final response = await http.post(
        Uri.parse('$baseUrl$apiPath/departments/search'),
        headers: {
          ..._headers,
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'jsonrpc': '2.0',
          'method': 'call',
          'params': {
            'model': 'hr.department',
            'method': 'search',
            'args': [[['name', '=', departmentName]]],
            'kwargs': {},
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['result'] != null && data['result'].isNotEmpty) {
          return data['result'][0];
        }
      }
      
      return null;
    } catch (e) {
      print('Error getting department ID: $e');
      return null;
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      final token = await getAuthToken();
      await http.post(
        Uri.parse('$baseUrl$apiPath/auth/logout'),
        headers: {
          ..._headers,
          'Authorization': 'Bearer $token',
        },
      );
    } catch (e) {
      print('Error during logout: $e');
    } finally {
      // Clear token regardless of logout success
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
    }
  }
} 