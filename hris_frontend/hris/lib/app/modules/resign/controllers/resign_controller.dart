import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../../data/providers/api_service.dart';
import '../../../services/auth_service.dart';

class ResignController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final AuthService _authService = Get.find<AuthService>();

  final departments = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;

  final selectedDept   = RxnString();
  final resignDate     = Rxn<DateTime>();

  final employeeName   = RxString('');
  final departmentName = RxString('');
  final reason         = RxString('');
  final reasonController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadDepartments();

    employeeName.value = _authService.currentUser?.name ?? '';
    departmentName.value = _authService.currentUser?.departmentName ?? '';
    reasonController.text = reason.value;
    reasonController.addListener(() {
      reason.value = reasonController.text;
    });
  }

  @override
  void onClose() {
    reasonController.dispose();
    super.onClose();
  }

  Future<void> loadDepartments() async {
    try {
      isLoading.value = true;
      final response = await _apiService.getDepartments();
      if (response.success && response.data != null) {
        if (response.data!.isEmpty) {
          departments.value = [
            {'id': null, 'name': 'Belum di assign'},
          ];
          selectedDept.value = null;
        } else {
          departments.value = response.data!;
          // --- AUTO ASSIGN DEPARTMENT SESUAI USER ---
          final userDeptId = _authService.currentUser?.departmentId;
          if (userDeptId != null) {
            final found = departments.firstWhereOrNull(
              (dept) => dept['id']?.toString() == userDeptId.toString(),
            );
            selectedDept.value = found?['id']?.toString();
          } else {
            selectedDept.value = null;
          }
        }
      } else {
        departments.value = [
          {'id': null, 'name': 'Belum di assign'},
        ];
        selectedDept.value = null;
      }
    } catch (e) {
      departments.value = [
        {'id': null, 'name': 'Belum di assign'},
      ];
      selectedDept.value = null;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> pickDate(BuildContext ctx, Rxn<DateTime> target) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: ctx,
      initialDate: target.value ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate : DateTime(now.year + 2),
    );
    if (picked != null) target.value = picked;
  }

  String formatDate(DateTime? d) =>
      d == null ? '' : '${d.day.toString().padLeft(2, '0')}-'
                  '${d.month.toString().padLeft(2, '0')}-${d.year}';

  void showIncompleteFormError() {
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
  }

  Future<void> submit() async {
    if (resignDate.value == null || reason.value.trim().isEmpty) {
      showIncompleteFormError();
      return;
    }

    try {
      isLoading.value = true;
      final sessionToken = _authService.currentUser?.sessionId ?? '';
      final response = await _apiService.submitResignation(
        sessionToken: sessionToken,
        resignDate: resignDate.value!,
        reason: reason.value,
      );

      if (response.success) {
        Get.snackbar(
          'Success',
          'Resignation submitted successfully',
          backgroundColor: Colors.green[100],
          colorText: Colors.green[900],
          duration: const Duration(seconds: 2),
        );
        await Future.delayed(const Duration(seconds: 2));
        // Ganti ke halaman profile, misal:
        Get.offAllNamed('/profile');
      } else {
        Get.snackbar(
          'Error',
          response.message,
          backgroundColor: Colors.red[100],
          colorText: Colors.red[900],
        );
      }
    } finally {
      isLoading.value = false;
    }
  }
}