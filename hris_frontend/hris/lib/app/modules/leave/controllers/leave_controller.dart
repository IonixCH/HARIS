import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../data/providers/api_service.dart';
import '../../../services/auth_service.dart';

class LeaveController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  
  var department = ''.obs;
  var leaveType = ''.obs;
  var isLoading = false.obs;
  var isLoadingData = false.obs;

  // Dynamic lists from API
  final leaveTypes = <Map<String, dynamic>>[].obs;
  
  // Fallback static lists
  final staticLeaveTypes = ['Annual Leave', 'Sick Leave', 'Emergency Leave', 'Training Time Off', 'Paid Time Off', 'Compensatory Days', 'Parental Leaves'];

  final dateFromController = TextEditingController();
  final dateToController = TextEditingController();
  final reasonController = TextEditingController();

  // Observable variables
  final selectedDateFrom = DateTime.now().obs;
  final selectedDateTo = DateTime.now().obs;

  @override
  void onInit() {
    super.onInit();
    loadInitialData();
  }

  // Set department berdasarkan user yang login
  void _setUserDepartment() {
    final authService = Get.find<AuthService>();
    final user = authService.currentUser;
    
    if (user?.departmentName != null && user!.departmentName!.isNotEmpty) {
      // Langsung pakai nama department lengkap tanpa dipotong
      department.value = user.departmentName!;
      print('Auto-filled department: ${user.departmentName}');
    }
  }

  Future<void> loadInitialData() async {
    isLoadingData.value = true;
    
    await loadLeaveTypes();
    _setUserDepartment();
    
    isLoadingData.value = false;
  }

  Future<void> loadLeaveTypes() async {
    try {
      final response = await _apiService.getLeaveTypes();
      
      if (response.success && response.data != null) {
        leaveTypes.value = response.data!;
        print('Loaded ${leaveTypes.length} leave types from API');
      } else {
        // Fallback to static leave types if API fails
        leaveTypes.value = staticLeaveTypes.map((type) => {
          'id': staticLeaveTypes.indexOf(type) + 1,
          'name': type,
        }).toList();
        print('Using fallback leave types');
      }
    } catch (e) {
      // Fallback to static leave types
      leaveTypes.value = staticLeaveTypes.map((type) => {
        'id': staticLeaveTypes.indexOf(type) + 1,
        'name': type,
      }).toList();
      print('Error loading leave types: $e - Using fallback');
    }
  }

  void pickDateFrom() async {
    DateTime? datePicked = await showDatePicker(
      context: Get.context!,
      initialDate: selectedDateFrom.value,
      firstDate: DateTime(2023),
      lastDate: DateTime(2100),
    );
    if (datePicked != null) {
      selectedDateFrom.value = datePicked;
      dateFromController.text = DateFormat('yyyy-MM-dd').format(datePicked);
    }
  }

  void pickDateTo() async {
    DateTime? datePicked = await showDatePicker(
      context: Get.context!,
      initialDate: selectedDateTo.value,
      firstDate: selectedDateFrom.value,
      lastDate: DateTime(2100),
    );
    if (datePicked != null) {
      selectedDateTo.value = datePicked;
      dateToController.text = DateFormat('yyyy-MM-dd').format(datePicked);
    }
  }

  Future<void> submitLeave() async {
    if (department.value.isEmpty ||
        leaveType.value.isEmpty ||
        dateFromController.text.isEmpty ||
        dateToController.text.isEmpty ||
        reasonController.text.isEmpty) {
      Get.snackbar(
        'Form Incomplete',
        'Please fill out all fields.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    try {
      isLoading.value = true;

      // Prepare data for Odoo
      final leaveData = {
        'employee_id': 1, 
        'holiday_status_id': _getLeaveTypeId(leaveType.value),
        'department_name': department.value, // Langsung pakai nama department
        'request_date_from': dateFromController.text,
        'request_date_to': dateToController.text,
        'name': reasonController.text,
        'notes': reasonController.text,
        'auto_submit': true,
      };

      final response = await _apiService.submitLeaveRequest(leaveData);
      
      if (response.success) {
        Get.snackbar(
          'Leave Submitted',
          'Your leave request has been submitted successfully!',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
        
        // Clear form
        _clearForm();
        Get.back();
      } else {
        throw Exception(response.message);
      }

    } catch (e) {
      Get.snackbar(
        'Submission Failed',
        'Failed to submit leave request: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

  int _getLeaveTypeId(String leaveTypeName) {
    final leaveTypeItem = leaveTypes.firstWhere(
      (type) => type['name'] == leaveTypeName,
      orElse: () => {'id': 1},
    );
    return leaveTypeItem['id'] ?? 1;
  }

  void _clearForm() {
    // Jangan clear department, biarkan tetap terisi dengan department user
    // department.value = '';
    leaveType.value = '';
    dateFromController.clear();
    dateToController.clear();
    reasonController.clear();
    
    // Set ulang department user
    _setUserDepartment();
  }

  // Method untuk reset form secara manual (jika diperlukan)
  void resetForm() {
    department.value = '';
    leaveType.value = '';
    dateFromController.clear();
    dateToController.clear();
    reasonController.clear();
  }

  @override
  void onClose() {
    dateFromController.dispose();
    dateToController.dispose();
    reasonController.dispose();
    super.onClose();
  }
}
