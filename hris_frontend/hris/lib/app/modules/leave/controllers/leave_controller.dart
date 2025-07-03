import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LeaveController extends GetxController {
  var department = ''.obs;
  var leaveType = ''.obs;

  final departments = ['HR', 'IT', 'Finance', 'Marketing'];
  final leaveTypes = ['Annual', 'Sick', 'Emergency'];

  final dateController = TextEditingController();
  final reasonController = TextEditingController();

  void pickDate() async {
    DateTime? datePicked = await showDatePicker(
      context: Get.context!,
      initialDate: DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2100),
    );
    if (datePicked != null) {
      dateController.text = datePicked.toIso8601String().split('T')[0];
    }
  }

  void submitLeave() {
    if (department.value.isEmpty ||
        leaveType.value.isEmpty ||
        dateController.text.isEmpty ||
        reasonController.text.isEmpty) {
      Get.snackbar(
        'Form Incomplete',
        'Please fill out all fields.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } else {
      Get.snackbar(
        'Leave Submitted',
        'Your leave request has been submitted.',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );

      // TODO: Kirim ke backend
    }
  }

  @override
  void onClose() {
    dateController.dispose();
    reasonController.dispose();
    super.onClose();
  }
}
