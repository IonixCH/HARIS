import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class ResignController extends GetxController {
  final departments = <String>[
    'Engineering',
    'Product',
    'Human Resources',
    'Finance',
    'Marketing',
  ];

  final selectedDept   = RxnString();     
  final letterPath     = RxnString();     
  final submissionDate = Rxn<DateTime>(); 
  final resignDate     = Rxn<DateTime>(); 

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

  void submit() {
    if (selectedDept.value == null ||
        letterPath.value == null ||
        submissionDate.value == null ||
        resignDate.value == null) {
      Get.snackbar('Incomplete', 'Please complete all fields');
      return;
    }
    Get.snackbar('Success', 'Resignation request submitted');
  }
}
