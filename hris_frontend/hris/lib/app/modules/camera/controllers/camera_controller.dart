import 'package:get/get.dart';
import 'package:camera/camera.dart' as cam;
import 'package:flutter/material.dart';
import 'dart:developer' as developer;

class CameraController extends GetxController {
  // Camera related
  cam.CameraController? cameraController;
  final RxBool isCameraInitialized = false.obs;
  final RxBool isFlashOn = false.obs;
  
  // Available cameras
  List<cam.CameraDescription> cameras = [];

  @override
  void onInit() {
    super.onInit();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      developer.log('Initializing camera...', name: 'CameraController');
      
      // Get available cameras
      cameras = await cam.availableCameras();
      
      if (cameras.isEmpty) {
        developer.log('No cameras available', name: 'CameraController');
        Get.snackbar(
          'Camera Error', 
          'No cameras found on this device',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      // Initialize camera controller with back camera
      cameraController = cam.CameraController(
        cameras.first, // Use first camera (usually back camera)
        cam.ResolutionPreset.high,
        enableAudio: false,  // ✅ TAMBAH INI - Disable audio/microphone
      );

      await cameraController!.initialize();
      isCameraInitialized.value = true;
      
      developer.log('Camera initialized successfully', name: 'CameraController');
    } catch (e) {
      developer.log('Camera initialization failed: $e', name: 'CameraController');
      Get.snackbar(
        'Camera Error', 
        'Failed to initialize camera: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> toggleFlash() async {
    if (cameraController == null || !isCameraInitialized.value) return;
    
    try {
      if (isFlashOn.value) {
        await cameraController!.setFlashMode(cam.FlashMode.off);
        isFlashOn.value = false;
      } else {
        await cameraController!.setFlashMode(cam.FlashMode.torch);
        isFlashOn.value = true;
      }
    } catch (e) {
      developer.log('Flash toggle failed: $e', name: 'CameraController');
      Get.snackbar(
        'Flash Error', 
        'Failed to toggle flash',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    }
  }

  Future<void> takePicture() async {
    if (cameraController == null || !isCameraInitialized.value) {
      Get.snackbar(
        'Camera Error', 
        'Camera not ready',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
    
    try {
      final cam.XFile picture = await cameraController!.takePicture();
      developer.log('Picture taken: ${picture.path}', name: 'CameraController');
      
      Get.snackbar(
        'Photo Captured', 
        'Photo saved successfully',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        icon: const Icon(Icons.camera_alt, color: Colors.white),
      );
      
      // Here you can process the image or send it to a server
      
    } catch (e) {
      developer.log('Take picture failed: $e', name: 'CameraController');
      Get.snackbar(
        'Camera Error', 
        'Failed to take picture: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  void onClose() {
    developer.log('Disposing camera controller...', name: 'CameraController');
    
    // Stop camera preview and dispose
    if (cameraController != null) {
      cameraController!.dispose();
      cameraController = null;
    }
    
    // Reset state
    isCameraInitialized.value = false;
    isFlashOn.value = false;
    
    super.onClose();
  }

  // Enhanced method to manually stop camera
  Future<void> stopCamera() async {
    try {
      developer.log('Stopping camera...', name: 'CameraController');
      
      if (cameraController != null) {
        // Turn off flash first if it's on
        if (isFlashOn.value) {
          await cameraController!.setFlashMode(cam.FlashMode.off);
        }
        
        // Dispose the camera controller
        await cameraController!.dispose();
        cameraController = null;
        
        // Reset all states
        isCameraInitialized.value = false;
        isFlashOn.value = false;
        
        developer.log('Camera stopped successfully', name: 'CameraController');
      }
    } catch (e) {
      developer.log('Error stopping camera: $e', name: 'CameraController');
      // Force reset even if there's an error
      cameraController = null;
      isCameraInitialized.value = false;
      isFlashOn.value = false;
    }
  }
}

