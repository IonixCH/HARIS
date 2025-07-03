import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OvertimeController extends GetxController {
  var selectedDepartment = ''.obs;
  var departments = ['HR', 'IT', 'Finance', 'Marketing'];

  final hourController = TextEditingController();
  final reasonController = TextEditingController();

  void submitOvertime() {
    final hour = hourController.text.trim();
    final reason = reasonController.text.trim();

    if (selectedDepartment.value.isEmpty || hour.isEmpty || reason.isEmpty) {
      Get.snackbar(
        'Error', 'Please complete all fields',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } else {
      Get.snackbar(
        'Success', 'Overtime submitted!',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      // TODO: Send to backend
    }
  }

  @override
  void onClose() {
    hourController.dispose();
    reasonController.dispose();
    super.onClose();
  }
}
