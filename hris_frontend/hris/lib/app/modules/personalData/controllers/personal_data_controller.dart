import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import '../../../services/auth_service.dart'; 
import '../../profile/controllers/profile_controller.dart';

class PersonalDataController extends GetxController {
  // Controller untuk field
  final fullNameCtrl = TextEditingController();

  // Date of birth
  final dob = Rxn<DateTime>();

  // Position
  final positions = <String>["Software Developer", "UI Designer", "Project Manager", "QA Engineer"].obs;
  final selectedPos = RxnString();

  // Foto profil
  final photoBytes = Rxn<Uint8List>();

  final count = 0.obs;
  @override
  void onInit() {
    super.onInit();
    // Ambil nama user yang sudah login
    final user = Get.find<AuthService>().currentUser;
    if (user != null && user.name.isNotEmpty) {
      fullNameCtrl.text = user.name;
    }
    selectedPos.value = positions.first;
    dob.value = DateTime(1997, 12, 10);
  }

  @override
  void onReady() {
    super.onReady();
    // Ambil nama terbaru dari ProfileController setiap kali halaman muncul
    final profileCtrl = Get.find<ProfileController>();
    fullNameCtrl.text = profileCtrl.userName.value;
  }

  @override
  void onClose() {
    fullNameCtrl.dispose();
    super.onClose();
  }

  void increment() => count.value++;

  String formatDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('dd MMMM yyyy').format(date);
  }

  Future<void> pickDate(BuildContext context) async {
    final initialDate = dob.value ?? DateTime(2000, 1, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) dob.value = picked;
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      photoBytes.value = bytes;
    }
  }
}
