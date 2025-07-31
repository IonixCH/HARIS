import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../data/providers/api_service.dart';
import '../../../services/auth_service.dart';

class OvertimeController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final AuthService _authService = Get.find<AuthService>();

  // Form controllers
  final TextEditingController dateFromController = TextEditingController();
  final TextEditingController dateToController = TextEditingController();

  // Observable variables
  var isLoading = false.obs;
  var isLoadingOvertimeTypes = false.obs;

  var selectedOvertimeType = ''.obs;
  var selectedDateFrom = DateTime.now().obs;
  var selectedDateTo = DateTime.now().obs;
  var calculatedHours = 0.0.obs;
  var department = ''.obs;

  var overtimeTypes = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    _setUserDepartment();
    loadOvertimeTypes();

    // Set default dates
    dateFromController.text = DateFormat(
      'yyyy-MM-dd HH:mm',
    ).format(DateTime.now());
    dateToController.text = DateFormat(
      'yyyy-MM-dd HH:mm',
    ).format(DateTime.now().add(Duration(hours: 8)));

    calculateHours();
  }

  // Set department berdasarkan user yang login (sama seperti leave)
  void _setUserDepartment() {
    final user = _authService.currentUser;

    if (user?.departmentName != null && user!.departmentName!.isNotEmpty) {
      department.value = user.departmentName!;
      Get.log('Auto-filled department: ${user.departmentName}');
    }
  }

  Future<void> loadOvertimeTypes() async {
    try {
      isLoadingOvertimeTypes.value = true;
      final response = await _apiService.getOvertimeTypes();

      if (response.success && response.data != null) {
        overtimeTypes.value = response.data!;
        Get.log('✅ Loaded ${overtimeTypes.length} overtime types from API');
      } else {
        Get.log(
          '⚠️ API failed, using fallback overtime types: ${response.message}',
        );
        // Fallback overtime types based on Odoo model
        overtimeTypes.value = [
          {
            'id': 1,
            'name': 'Leave Hour',
            'type': 'leave',
            'duration_type': 'hours',
          },
          {
            'id': 2,
            'name': 'Leave Day',
            'type': 'leave',
            'duration_type': 'days',
          },
          {
            'id': 3,
            'name': 'Cash Hour',
            'type': 'cash',
            'duration_type': 'hours',
          },
          {
            'id': 4,
            'name': 'Cash Day',
            'type': 'cash',
            'duration_type': 'days',
          },
        ];
      }
    } catch (e) {
      Get.log('❌ Error loading overtime types: $e');
      overtimeTypes.value = [
        {
          'id': 1,
          'name': 'Leave Hour',
          'type': 'leave',
          'duration_type': 'hours',
        },
        {
          'id': 2,
          'name': 'Leave Day',
          'type': 'leave',
          'duration_type': 'days',
        },
        {
          'id': 3,
          'name': 'Cash Hour',
          'type': 'cash',
          'duration_type': 'hours',
        },
        {'id': 4, 'name': 'Cash Day', 'type': 'cash', 'duration_type': 'days'},
      ];
    } finally {
      isLoadingOvertimeTypes.value = false;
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
      TimeOfDay? timePicked = await showTimePicker(
        context: Get.context!,
        initialTime: TimeOfDay.fromDateTime(selectedDateFrom.value),
      );

      if (timePicked != null) {
        selectedDateFrom.value = DateTime(
          datePicked.year,
          datePicked.month,
          datePicked.day,
          timePicked.hour,
          timePicked.minute,
        );
        dateFromController.text = DateFormat(
          'yyyy-MM-dd HH:mm',
        ).format(selectedDateFrom.value);

        // Auto-adjust date to if it's before date from
        if (selectedDateTo.value.isBefore(selectedDateFrom.value)) {
          selectedDateTo.value = selectedDateFrom.value.add(Duration(hours: 8));
          dateToController.text = DateFormat(
            'yyyy-MM-dd HH:mm',
          ).format(selectedDateTo.value);
        }

        calculateHours();
      }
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
      TimeOfDay? timePicked = await showTimePicker(
        context: Get.context!,
        initialTime: TimeOfDay.fromDateTime(selectedDateTo.value),
      );

      if (timePicked != null) {
        DateTime newDateTime = DateTime(
          datePicked.year,
          datePicked.month,
          datePicked.day,
          timePicked.hour,
          timePicked.minute,
        );

        if (newDateTime.isBefore(selectedDateFrom.value)) {
          Get.snackbar(
            'Invalid Date',
            'End date cannot be before start date',
            backgroundColor: Colors.orange,
            colorText: Colors.white,
            snackPosition: SnackPosition.TOP,
          );
          return;
        }

        selectedDateTo.value = newDateTime;
        dateToController.text = DateFormat(
          'yyyy-MM-dd HH:mm',
        ).format(selectedDateTo.value);
        calculateHours();
      }
    }
  }

  void calculateHours() {
    if (selectedDateFrom.value.isBefore(selectedDateTo.value)) {
      Duration difference = selectedDateTo.value.difference(
        selectedDateFrom.value,
      );
      calculatedHours.value = difference.inMinutes / 60.0;
    } else {
      calculatedHours.value = 0.0;
    }
  }

  Future<void> submitOvertime() async {
    if (selectedOvertimeType.value.isEmpty ||
        dateFromController.text.isEmpty ||
        dateToController.text.isEmpty) {
      Get.snackbar(
        'Form Incomplete',
        'Please fill out all required fields before submitting.',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(8),
        borderRadius: 8,
        duration: const Duration(seconds: 3),
        icon: const Icon(Icons.warning, color: Colors.white),
      );
      return;
    }

    if (calculatedHours.value <= 0) {
      Get.snackbar(
        'Invalid Duration',
        'Please ensure end date is after start date.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    try {
      isLoading.value = true;

      // Prepare data for Odoo backend
      final overtimeData = {
        'employee_id': _authService.currentUser?.id ?? 1,
        'department_name': department.value,
        'overtime_type_id': _getOvertimeTypeId(selectedOvertimeType.value),
        'date_from': selectedDateFrom.value.toLocal().toIso8601String(),
        'date_to': selectedDateTo.value.toLocal().toIso8601String(),
        'days_no_tmp': calculatedHours.value,
        'state': 'draft',
        'duration_type': 'hours',
      };

      final response = await _apiService.submitOvertimeRequest(overtimeData);

      if (response.success) {
        Get.snackbar(
          'Berhasil',
          'Overtime Request Berhasil Dibuat',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
          duration: Duration(
            seconds: 2,
          ), // tambahkan durasi agar snackbar sempat tampil
        );
        _clearForm();
        // Delay sebelum menutup halaman agar snackbar sempat muncul
        Future.delayed(Duration(milliseconds: 1200), () {
          Get.back();
        });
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

  int _getOvertimeTypeId(String overtimeTypeName) {
    final overtimeTypeItem = overtimeTypes.firstWhere(
      (type) => type['name'] == overtimeTypeName,
      orElse: () => {'id': 1},
    );
    return overtimeTypeItem['id'] ?? 1;
  }

  void _clearForm() {
    selectedOvertimeType.value = '';

    // Reset to default dates
    selectedDateFrom.value = DateTime.now();
    selectedDateTo.value = DateTime.now().add(Duration(hours: 8));
    dateFromController.text = DateFormat(
      'yyyy-MM-dd HH:mm',
    ).format(selectedDateFrom.value);
    dateToController.text = DateFormat(
      'yyyy-MM-dd HH:mm',
    ).format(selectedDateTo.value);

    calculateHours();

    // Set ulang department user
    _setUserDepartment();
  }

  @override
  void onClose() {
    dateFromController.dispose();
    dateToController.dispose();
    super.onClose();
  }
}
