import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../../data/providers/api_service.dart';

class ResignController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  
  final departments = <String>[].obs;
  final isLoading = false.obs;

  final selectedDept   = RxnString();     
  final letterPath     = RxnString();     
  final submissionDate = Rxn<DateTime>(); 
  final resignDate     = Rxn<DateTime>(); 

  @override
  void onInit() {
    super.onInit();
    loadDepartments();
  }

  // Load departments dari backend
  Future<void> loadDepartments() async {
    try {
      isLoading.value = true;
      final response = await _apiService.getDepartments();
      if (response.success && response.data != null) {
        // Convert dari List<Map<String, dynamic>> ke List<String>
        final deptNames = response.data!.map((dept) => dept['name'] as String).toList();
        departments.assignAll(deptNames);
      } else {
        // Fallback ke data statis jika API gagal
        departments.assignAll([
          'Engineering',
          'Product',
          'Human Resources',
          'Finance',
          'Marketing',
        ]);
      }
    } catch (e) {
      print('Error loading departments: $e');
      // Fallback ke data statis
      departments.assignAll([
        'Engineering',
        'Product',
        'Human Resources',
        'Finance',
        'Marketing',
      ]);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
    );
    if (result != null && result.files.single.path != null) {
      letterPath.value = result.files.single.path!;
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
        letterPath.value == null ||
        submissionDate.value == null ||
        resignDate.value == null) {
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
        department: selectedDept.value!,
        letterPath: letterPath.value!,
        submissionDate: submissionDate.value!,
        resignDate: resignDate.value!,
      );

      if (response.success) {
        Get.snackbar(
          'Success', 
          response.message,
          backgroundColor: Colors.green[100],
          colorText: Colors.green[900],
        );
        
        // Reset form
        selectedDept.value = null;
        letterPath.value = null;
        submissionDate.value = null;
        resignDate.value = null;
        
        // Kembali ke halaman sebelumnya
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
