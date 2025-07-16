import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:camera/camera.dart';

class QrController extends GetxController with GetTickerProviderStateMixin {
  final isFlashOn = false.obs;
  final scannedResult = ''.obs;
  final scanLinePosition = 10.0.obs;
  final isCameraInitialized = false.obs;
  
  late AnimationController animationController;
  late Animation<double> animation;
  CameraController? cameraController;
  List<CameraDescription>? cameras;

  @override
  void onInit() {
    super.onInit();
    initializeCamera();
    
    // Initialize animation for scan line
    animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    animation = Tween<double>(begin: 10.0, end: 230.0).animate(
      CurvedAnimation(parent: animationController, curve: Curves.linear),
    );
    
    animation.addListener(() {
      scanLinePosition.value = animation.value;
    });
    
    // Start the scanning animation
    animationController.repeat(reverse: true);
  }

  Future<void> initializeCamera() async {
    try {
      cameras = await availableCameras();
      if (cameras != null && cameras!.isNotEmpty) {
        cameraController = CameraController(
          cameras![0], // Use the first camera (usually back camera)
          ResolutionPreset.high,
          enableAudio: false,
        );
        
        await cameraController!.initialize();
        isCameraInitialized.value = true;
      }
    } catch (e) {
      print('Error initializing camera: $e');
      // If camera fails, we'll show black background as fallback
      isCameraInitialized.value = false;
    }
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    animationController.dispose();
    cameraController?.dispose();
    super.onClose();
  }

  void toggleFlash() async {
    if (cameraController != null && isCameraInitialized.value) {
      try {
        if (isFlashOn.value) {
          await cameraController!.setFlashMode(FlashMode.off);
        } else {
          await cameraController!.setFlashMode(FlashMode.torch);
        }
        isFlashOn.toggle();
      } catch (e) {
        print('Error toggling flash: $e');
      }
    }
    
    Get.snackbar(
      'Flash',
      isFlashOn.value ? 'Flash turned on' : 'Flash turned off',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 1),
    );
  }

  void simulateQRScan() {
    // TODO: Implement real QR scanning functionality
    // For now, show message that this feature is not yet implemented
    Get.snackbar(
      'QR Scanner',
      'QR Scanner feature is currently under development. Please use alternative check-in methods.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.orange,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
    
    // Don't return fake data, just go back
    Get.back();
  }
}
