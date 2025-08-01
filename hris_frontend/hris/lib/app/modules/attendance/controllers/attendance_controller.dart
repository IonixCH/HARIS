import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../services/auth_service.dart';
import '../../../services/settings_service.dart';

class AttendanceHistoryModel {
  final String date;
  final String checkIn;
  final String checkOut;
  final String status;
  final Color statusColor;
  final String workingHours;

  AttendanceHistoryModel({
    required this.date,
    required this.checkIn,
    required this.checkOut,
    required this.status,
    required this.statusColor,
    required this.workingHours,
  });

  factory AttendanceHistoryModel.fromJson(Map<String, dynamic> json) {
    // Working hours sudah dalam format HH:MM:SS dari backend
    String workingHours = json['working_hours'] ?? '00:00:00';

    return AttendanceHistoryModel(
      date: json['date'] ?? '',
      checkIn: json['check_in'] ?? '',
      checkOut: json['check_out'] ?? '',
      status: json['status'] ?? '',
      statusColor: Color(0xFF2491F5),
      workingHours: workingHours,
    );
  }
}

class AttendanceController extends GetxController {
  final RxList<AttendanceHistoryModel> historyList =
      <AttendanceHistoryModel>[].obs;

  Future<void> fetchAttendanceHistory({String? token}) async {
    try {
      // Get token from AuthService if not provided
      final authService = Get.find<AuthService>();
      final settingsService = Get.find<SettingsService>();
      final sessionToken = token ?? authService.sessionToken;
      if (sessionToken.isEmpty) {
        historyList.clear();
        return;
      }
      final url = Uri.parse('${settingsService.baseUrl}/api/attendance/history');
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $sessionToken',
          'Content-Type': 'application/json',
        },
      );

      Get.log('Attendance API response: \n[32m${response.body}\u001b[0m');

      if (response.statusCode == 200) {
        final Map<String, dynamic> result = jsonDecode(response.body);
        final List<dynamic> data = result['data'] ?? [];
        historyList.value = data
            .map((e) => AttendanceHistoryModel.fromJson(e))
            .toList();
      } else {
        historyList.clear();
      }
    } catch (e) {
      historyList.clear();
    }
  }
}
