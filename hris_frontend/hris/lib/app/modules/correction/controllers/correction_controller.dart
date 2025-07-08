import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CorrectionController extends GetxController {
  // Form controllers
  final dateController = TextEditingController();
  final currentTimeController = TextEditingController();
  final correctTimeController = TextEditingController();
  final reasonController = TextEditingController();
  final documentsController = TextEditingController();

  // Observable variables
  final selectedCorrectionType = ''.obs;
  final isLoading = false.obs;
  final selectedDate = DateTime.now().obs;
  final selectedTime = TimeOfDay.now().obs;

  @override
  void onInit() {
    super.onInit();
    // Initialize with current date
    dateController.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
  }

  @override
  void onClose() {
    // Dispose controllers
    dateController.dispose();
    currentTimeController.dispose();
    correctTimeController.dispose();
    reasonController.dispose();
    documentsController.dispose();
    super.onClose();
  }

  // Select date for correction
  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate.value,
      firstDate: DateTime.now().subtract(const Duration(days: 30)), // Max 30 days back
      lastDate: DateTime.now(),
    );
    
    if (picked != null && picked != selectedDate.value) {
      selectedDate.value = picked;
      dateController.text = DateFormat('dd/MM/yyyy').format(picked);
      
      // Load current attendance data for selected date (if needed)
      _loadAttendanceData(picked);
    }
  }

  // Select time for correction
  Future<void> selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime.value,
    );
    
    if (picked != null) {
      selectedTime.value = picked;
      correctTimeController.text = picked.format(context);
    }
  }

  // Select supporting documents
  Future<void> selectDocuments() async {
    // TODO: Implement file picker for documents
    Get.snackbar(
      'Documents',
      'Document picker will be implemented here',
      backgroundColor: Colors.blue,
      colorText: Colors.white,
    );
  }

  // Load current attendance data for selected date
  void _loadAttendanceData(DateTime date) {
    // TODO: Implement API call to get attendance data for the date
    // For now, show placeholder data
    if (selectedCorrectionType.value.contains('Time')) {
      currentTimeController.text = '09:15'; // Placeholder
    }
  }

  // Submit correction request
  Future<void> submitCorrectionRequest() async {
    // Validate form
    if (!_validateForm()) {
      return;
    }

    try {
      isLoading.value = true;

      // TODO: Implement API call to submit correction request
      await Future.delayed(const Duration(seconds: 2)); // Simulate API call

      Get.snackbar(
        'Success',
        'Attendance correction request submitted successfully',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // Clear form and go back
      _clearForm();
      Get.back();

    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to submit correction request. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Validate form data
  bool _validateForm() {
    if (dateController.text.isEmpty) {
      Get.snackbar('Error', 'Please select a date', backgroundColor: Colors.red, colorText: Colors.white);
      return false;
    }

    if (selectedCorrectionType.value.isEmpty) {
      Get.snackbar('Error', 'Please select correction type', backgroundColor: Colors.red, colorText: Colors.white);
      return false;
    }

    if (selectedCorrectionType.value.contains('Time') && correctTimeController.text.isEmpty) {
      Get.snackbar('Error', 'Please enter correct time', backgroundColor: Colors.red, colorText: Colors.white);
      return false;
    }

    if (reasonController.text.isEmpty) {
      Get.snackbar('Error', 'Please provide a reason for correction', backgroundColor: Colors.red, colorText: Colors.white);
      return false;
    }

    return true;
  }

  // Clear form data
  void _clearForm() {
    dateController.clear();
    currentTimeController.clear();
    correctTimeController.clear();
    reasonController.clear();
    documentsController.clear();
    selectedCorrectionType.value = '';
  }
}
