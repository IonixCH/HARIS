import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'dart:io';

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
    validatePhoto();
  }

  void validatePhoto() {
    // Add your photo validation logic here
    // For now, we'll set it as "Not Valid!" as shown in the screenshot
    photoStatus.value = 'Not Valid!';
  }

  void retakePhoto() {
    Get.back(); // Go back to camera
  }

  void checkIn() {
    if (photoStatus.value == 'Not Valid!') {
      Get.snackbar(
        'Check-in Failed',
        'Please retake your photo within the check-in area',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        icon: const Icon(Icons.error, color: Colors.white),
      );
      return;
    }
    
    Get.snackbar(
      'Check-in Successful',
      'You have successfully checked in',
      backgroundColor: Colors.green,
      colorText: Colors.white,
      icon: const Icon(Icons.check_circle, color: Colors.white),
    );
    
    Get.offAllNamed('/home');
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

