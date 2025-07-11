import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../data/providers/api_service.dart';
import '../../../services/auth_service.dart';

class SelfieDetailsController extends GetxController {
  final RxString imagePath = ''.obs;
  final RxString photoStatus = 'Not Valid!'.obs;
  final RxString currentTime = '08:00'.obs;
  final RxString address = 'Jl Sukapura'.obs;
  final RxString latitude = '-6.969182429129492'.obs;
  final RxString longitude = '107.629250913449445'.obs;

  @override
  void onInit() {
    super.onInit();
    // Get image path from arguments
    final args = Get.arguments;
    if (args != null && args['imagePath'] != null) {
      imagePath.value = args['imagePath'];
    }
    getCurrentTime();
    getCurrentLocation();
    // Tidak perlu validasi radius lokal, biarkan backend
  }

  void validatePhoto() {
    // Validasi foto bisa tetap ada jika ingin cek kualitas gambar, dsb
    photoStatus.value = 'Valid';
  }

  void retakePhoto() {
    Get.back(); // Go back to camera
  }

  Future<void> checkIn() async {
    // Ambil session dan user id dari AuthService
    final authService = Get.find<AuthService>();
    final apiService = Get.find<ApiService>();
    final sessionToken = authService.sessionToken;
    final userId = authService.currentUser?.id;
    if (sessionToken.isEmpty || userId == null) {
      Get.snackbar('Check-in Failed', 'Session atau data user tidak valid', backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }
    // Kirim request ke backend
    final response = await apiService.checkIn(
      sessionToken: sessionToken,
      employeeId: userId, // gunakan id user, backend handle mapping
      latitude: latitude.value,
      longitude: longitude.value,
      location: address.value,
      notes: '',
    );
    if (response.success) {
      Get.snackbar('Check-in Successful', response.message, backgroundColor: Colors.green, colorText: Colors.white);
      Get.offAllNamed('/home');
    } else {
      Get.snackbar('Check-in Failed', response.message, backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  void getCurrentTime() {
    final now = DateTime.now();
    currentTime.value = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  void getCurrentLocation() {
    address.value = 'Jl Sukapura';
    latitude.value = '-6.969182429129492';
    longitude.value = '107.629250913449445';
  }
}

