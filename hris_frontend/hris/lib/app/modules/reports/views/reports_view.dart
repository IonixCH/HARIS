import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/reports_controller.dart';

class ReportsView extends GetView<ReportsController> {
  const ReportsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4A90E2),
      appBar: AppBar(
        title: const Text('Reports'),
        backgroundColor: const Color(0xFF4A90E2),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: Column(
        children: [
          // Header Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reports & Analytics',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'View your performance data',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          
          // Main Content
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(25),
                ),
              ),
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }
                
                if (controller.hasError.value) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 64,
                            color: Colors.red[300],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Error Loading Reports',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.red[700],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            controller.errorMessage.value,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: controller.refreshReports,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Monthly Summary Card
                      if (controller.monthlyReport.isNotEmpty)
                        _buildMonthlySummaryCard(),
                      
                      const SizedBox(height: 20),
                      
                      // Report Cards
                      _buildReportCard(
                        title: 'Monthly Report',
                        subtitle: 'Attendance and performance summary',
                        icon: Icons.calendar_month,
                        color: const Color(0xFF4A90E2),
                        onTap: () => _showMonthlyReportDetails(),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      _buildReportCard(
                        title: 'Attendance History',
                        subtitle: '${controller.attendanceHistory.length} records',
                        icon: Icons.access_time,
                        color: Colors.green,
                        onTap: () => _showAttendanceHistory(),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      _buildReportCard(
                        title: 'Leave History',
                        subtitle: '${controller.leaveHistory.length} records',
                        icon: Icons.beach_access,
                        color: Colors.orange,
                        onTap: () => _showLeaveHistory(),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      _buildReportCard(
                        title: 'Performance Report',
                        subtitle: 'Goals and achievements',
                        icon: Icons.trending_up,
                        color: Colors.purple,
                        onTap: () => _showPerformanceReport(),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlySummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF4A90E2),
            const Color(0xFF4A90E2).withValues(alpha: 0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${controller.currentMonthName} Summary',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _buildSummaryItem(
                  'Present',
                  '${controller.monthlyReport['presentDays'] ?? 0}',
                  Icons.check_circle,
                ),
              ),
              Expanded(
                child: _buildSummaryItem(
                  'Absent',
                  '${controller.monthlyReport['absentDays'] ?? 0}',
                  Icons.cancel,
                ),
              ),
              Expanded(
                child: _buildSummaryItem(
                  'Late',
                  '${controller.monthlyReport['lateDays'] ?? 0}',
                  Icons.schedule,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Attendance Rate: ${controller.monthlyAttendanceRate}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.white,
          size: 24,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildReportCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color.fromRGBO(158, 158, 158, 1).withValues(alpha: 0.1),
            spreadRadius: 0,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: color,
            size: 24,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          color: Colors.grey[400],
          size: 16,
        ),
        onTap: onTap,
      ),
    );
  }

  void _showMonthlyReportDetails() {
    Get.dialog(
      AlertDialog(
        title: Text('${controller.currentMonthName} Report'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Present Days: ${controller.monthlyReport['presentDays'] ?? 0}'),
            Text('Absent Days: ${controller.monthlyReport['absentDays'] ?? 0}'),
            Text('Late Days: ${controller.monthlyReport['lateDays'] ?? 0}'),
            Text('Attendance Rate: ${controller.monthlyAttendanceRate}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showAttendanceHistory() {
    Get.dialog(
      AlertDialog(
        title: const Text('Attendance History'),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: controller.attendanceHistory.isEmpty
              ? const Center(
                  child: Text('No attendance records found'),
                )
              : ListView.builder(
                  itemCount: controller.attendanceHistory.length,
                  itemBuilder: (context, index) {
                    final record = controller.attendanceHistory[index];
                    return ListTile(
                      title: Text(record['date'] ?? 'Unknown Date'),
                      subtitle: Text(
                        'In: ${record['check_in'] ?? '--:--'} | Out: ${record['check_out'] ?? '--:--'}',
                      ),
                      trailing: Text(record['status'] ?? 'Unknown'),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showLeaveHistory() {
    Get.dialog(
      AlertDialog(
        title: const Text('Leave History'),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: controller.leaveHistory.isEmpty
              ? const Center(
                  child: Text('No leave records found'),
                )
              : ListView.builder(
                  itemCount: controller.leaveHistory.length,
                  itemBuilder: (context, index) {
                    final record = controller.leaveHistory[index];
                    return ListTile(
                      title: Text(record['type'] ?? 'Unknown Type'),
                      subtitle: Text(
                        'From: ${record['start_date'] ?? 'Unknown'} | To: ${record['end_date'] ?? 'Unknown'}',
                      ),
                      trailing: Text(record['status'] ?? 'Unknown'),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showPerformanceReport() {
    Get.snackbar(
      'Performance Report',
      'Performance reporting feature is currently under development',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.orange,
      colorText: Colors.white,
    );
  }
}
