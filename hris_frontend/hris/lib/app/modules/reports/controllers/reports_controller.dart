import 'package:get/get.dart';
import 'dart:developer' as developer;
import '../../../services/auth_service.dart';
import '../../../data/providers/api_service.dart';

class ReportsController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final ApiService _apiService = Get.find<ApiService>();
  
  // Observable variables
  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;
  
  // Monthly report data
  final RxMap<String, dynamic> monthlyReport = <String, dynamic>{}.obs;
  final RxList<Map<String, dynamic>> attendanceHistory = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> leaveHistory = <Map<String, dynamic>>[].obs;
  
  @override
  void onInit() {
    super.onInit();
    developer.log('ReportsController initialized', name: 'ReportsController');
  }

  @override
  void onReady() {
    super.onReady();
    loadReportsData();
  }

  Future<void> loadReportsData() async {
    if (!_authService.isLoggedIn) {
      developer.log('User not logged in, cannot load reports', name: 'ReportsController');
      return;
    }

    try {
      isLoading.value = true;
      hasError.value = false;
      errorMessage.value = '';

      final sessionToken = _authService.sessionToken;
      developer.log('Loading reports data...', name: 'ReportsController');

      // Load attendance dashboard for monthly summary
      final dashboardResponse = await _apiService.getAttendanceDashboard(sessionToken);
      if (dashboardResponse.success && dashboardResponse.data != null) {
        final dashboard = dashboardResponse.data!;
        
        monthlyReport.value = {
          'presentDays': dashboard.monthlySummary.presentDays,
          'absentDays': dashboard.monthlySummary.absentDays,
          'lateDays': dashboard.monthlySummary.lateDays,
          'month': DateTime.now().month,
          'year': DateTime.now().year,
        };
        
        developer.log('Monthly report loaded: present=${monthlyReport['presentDays']}, absent=${monthlyReport['absentDays']}', name: 'ReportsController');
      }

      // Load attendance history
      await loadAttendanceHistory();

      // Load leave history
      await loadLeaveHistory();

    } catch (e) {
      developer.log('Error loading reports data: $e', name: 'ReportsController');
      hasError.value = true;
      errorMessage.value = 'Failed to load reports data: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadAttendanceHistory() async {
    try {
      final sessionToken = _authService.sessionToken;
      
      // Try to get attendance history
      final response = await _apiService.getAttendanceHistory(
        sessionToken: sessionToken,
        startDate: DateTime.now().subtract(Duration(days: 30)).toIso8601String(),
        endDate: DateTime.now().toIso8601String(),
      );

      if (response.success && response.data != null) {
        // Parse attendance history data
        final List<dynamic> historyData = response.data as List<dynamic>;
        attendanceHistory.value = historyData.map((item) => item as Map<String, dynamic>).toList();
        developer.log('Attendance history loaded: ${attendanceHistory.length} records', name: 'ReportsController');
      } else {
        developer.log('Failed to load attendance history: ${response.message}', name: 'ReportsController');
        
        // Set empty data instead of dummy data
        attendanceHistory.value = [];
      }
    } catch (e) {
      developer.log('Exception loading attendance history: $e', name: 'ReportsController');
      attendanceHistory.value = [];
    }
  }

  Future<void> loadLeaveHistory() async {
    try {
      final sessionToken = _authService.sessionToken;
      
      // Try to get leave history
      final response = await _apiService.getLeaveHistory(sessionToken);

      if (response.success && response.data != null) {
        // Parse leave history data
        final List<dynamic> leaveData = response.data as List<dynamic>;
        leaveHistory.value = leaveData.map((item) => item as Map<String, dynamic>).toList();
        developer.log('Leave history loaded: ${leaveHistory.length} records', name: 'ReportsController');
      } else {
        developer.log('Failed to load leave history: ${response.message}', name: 'ReportsController');
        
        // Set empty data instead of dummy data
        leaveHistory.value = [];
      }
    } catch (e) {
      developer.log('Exception loading leave history: $e', name: 'ReportsController');
      leaveHistory.value = [];
    }
  }

  void refreshReports() {
    developer.log('Refreshing reports data...', name: 'ReportsController');
    loadReportsData();
  }

  String get monthlyAttendanceRate {
    if (monthlyReport.isEmpty) return '0%';
    
    final presentDays = monthlyReport['presentDays'] ?? 0;
    final totalDays = presentDays + (monthlyReport['absentDays'] ?? 0);
    
    if (totalDays == 0) return '0%';
    
    final rate = (presentDays / totalDays * 100).round();
    return '$rate%';
  }

  String get currentMonthName {
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    
    final currentMonth = DateTime.now().month;
    return months[currentMonth - 1];
  }
}
