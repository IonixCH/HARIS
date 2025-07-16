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
  final reason         = RxString('');
  final reasonController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadDepartments();

    // Ambil nama employee dari AuthService (user yang login)
    employeeName.value = _authService.currentUser?.name ?? '';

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
        departments.value = response.data!;
      } else {
        // Fallback ke static jika gagal
        departments.value = [
          {'id': 1, 'name': 'Engineering'},
          {'id': 2, 'name': 'Product'},
          {'id': 3, 'name': 'Human Resources'},
          {'id': 4, 'name': 'Finance'},
          {'id': 5, 'name': 'Marketing'},
        ];
      }
    } catch (e) {
      departments.value = [
        {'id': 1, 'name': 'Engineering'},
        {'id': 2, 'name': 'Product'},
        {'id': 3, 'name': 'Human Resources'},
        {'id': 4, 'name': 'Finance'},
        {'id': 5, 'name': 'Marketing'},
      ];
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

  Future<void> submit() async {
    if (selectedDept.value == null ||
        resignDate.value == null ||
        reason.value.trim().isEmpty) {
      Get.snackbar(
        'Incomplete',
        'Please complete all fields',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
      return;
    }

    try {
      isLoading.value = true;

      final response = await _apiService.submitResignation(
        employeeName: employeeName.value,
        department: selectedDept.value!,
        resignDate: resignDate.value!,
        reason: reason.value,
      );

      if (response.success) {
        Get.snackbar(
          'Success',
          response.message,
          backgroundColor: Colors.green[100],
          colorText: Colors.green[900],
        );
        selectedDept.value = null;
        resignDate.value = null;
        reason.value = '';
        reasonController.text = '';
        Get.back();
      } else {
        Get.snackbar(
          'Error',
          response.message,
          backgroundColor: Colors.red[100],
          colorText: Colors.red[900],
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'An error occurred: $e',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
    } finally {
      isLoading.value = false;
    }
  }
}
