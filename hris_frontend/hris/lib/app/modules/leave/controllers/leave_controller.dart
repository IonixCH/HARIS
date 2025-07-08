import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../data/providers/api_service.dart';

class LeaveController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  
  var department = ''.obs;
  var leaveType = ''.obs;
  var isLoading = false.obs;
  var isLoadingData = false.obs;

  // Dynamic lists from API
  final departments = <Map<String, dynamic>>[].obs;
  final leaveTypes = <Map<String, dynamic>>[].obs;
  
  // Fallback static lists
  final staticDepartments = ['Administration', 'Human Resources', 'Sales', 'Purchase', 'Manufacturing', 'Research & Development'];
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

  // Load initial data (departments and leave types)
  Future<void> loadInitialData() async {
    isLoadingData.value = true;
    
    // Load both departments and leave types in parallel
    await Future.wait([
      loadDepartments(),
      loadLeaveTypes(),
    ]);
    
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
        print('Using fallback departments');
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

  // Load leave types from Odoo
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
        'employee_id': 1, // TODO: Get current employee ID
        'holiday_status_id': _getLeaveTypeId(leaveType.value),
        'department_id': _getDepartmentId(department.value),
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

  int _getDepartmentId(String departmentName) {
    final departmentItem = departments.firstWhere(
      (dept) => dept['name'] == departmentName,
      orElse: () => {'id': 1},
    );
    return departmentItem['id'] ?? 1;
  }

  void _clearForm() {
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
