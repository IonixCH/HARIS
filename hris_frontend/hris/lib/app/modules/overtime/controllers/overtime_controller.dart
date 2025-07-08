import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../data/providers/api_service.dart';

class OvertimeController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  
  var selectedDepartment = ''.obs;
  var isLoading = false.obs;
  var isLoadingData = false.obs;

  // Dynamic lists from API
  final departments = <Map<String, dynamic>>[].obs;
  
  // Fallback static list
  final staticDepartments = ['HR', 'IT', 'Finance', 'Marketing', 'Operations', 'Sales'];

  final hourController = TextEditingController();
  final reasonController = TextEditingController();
  final dateController = TextEditingController();

  // Observable variables
  final selectedDate = DateTime.now().obs;

  @override
  void onInit() {
    super.onInit();
    // Set today's date as default
    dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    loadInitialData();
  }

  // Load initial data (departments)
  Future<void> loadInitialData() async {
    isLoadingData.value = true;
    await loadDepartments();
    isLoadingData.value = false;
  }

  // Load departments from Odoo
  Future<void> loadDepartments() async {
    try {
      final response = await _apiService.getDepartments();
      
      if (response.success && response.data != null) {
        departments.value = response.data!;
        print('Loaded ${departments.length} departments from API');
      } else {
        // Fallback to static departments if API fails
        departments.value = staticDepartments.map((dept) => {
          'id': staticDepartments.indexOf(dept) + 1,
          'name': dept,
        }).toList();
        print('Using fallback departments for overtime');
      }
    } catch (e) {
      // Fallback to static departments
      departments.value = staticDepartments.map((dept) => {
        'id': staticDepartments.indexOf(dept) + 1,
        'name': dept,
      }).toList();
      print('Error loading departments: $e - Using fallback');
    }
  }

  void pickDate() async {
    DateTime? datePicked = await showDatePicker(
      context: Get.context!,
      initialDate: selectedDate.value,
      firstDate: DateTime(2023),
      lastDate: DateTime(2100),
    );
    if (datePicked != null) {
      selectedDate.value = datePicked;
      dateController.text = DateFormat('yyyy-MM-dd').format(datePicked);
    }
  }

  Future<void> submitOvertime() async {
    if (selectedDepartment.value.isEmpty ||
        hourController.text.trim().isEmpty ||
        reasonController.text.trim().isEmpty ||
        dateController.text.isEmpty) {
      Get.snackbar(
        'Form Incomplete',
        'Please fill out all fields.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    // Validate hours
    final hours = double.tryParse(hourController.text.trim());
    if (hours == null || hours <= 0) {
      Get.snackbar(
        'Invalid Hours',
        'Please enter a valid number of hours.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    try {
      isLoading.value = true;

      // Prepare data for Odoo
      final overtimeData = {
        'employee_id': 1, // TODO: Get current employee ID
        'department_id': _getDepartmentId(selectedDepartment.value),
        'date': dateController.text,
        'hours': hours,
        'reason': reasonController.text.trim(),
        'state': 'draft',
      };

      final response = await _apiService.submitOvertimeRequest(overtimeData);
      
      if (response.success) {
        Get.snackbar(
          'Overtime Submitted',
          'Your overtime request has been submitted successfully!',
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
        'Failed to submit overtime request: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

  int _getDepartmentId(String departmentName) {
    final departmentItem = departments.firstWhere(
      (dept) => dept['name'] == departmentName,
      orElse: () => {'id': 1},
    );
    return departmentItem['id'] ?? 1;
  }

  void _clearForm() {
    selectedDepartment.value = '';
    hourController.clear();
    reasonController.clear();
    dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    selectedDate.value = DateTime.now();
  }

  @override
  void onClose() {
    hourController.dispose();
    reasonController.dispose();
    dateController.dispose();
    super.onClose();
  }
}
