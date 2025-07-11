import 'package:get/get.dart';
import 'package:camera/camera.dart' as cam;
import 'package:flutter/material.dart';
import 'dart:developer' as developer;
import 'dart:convert';
import '../../../services/auth_service.dart';
import '../../../data/providers/api_service.dart';
import '../../../utils/time_utils.dart';
import '../../home/controllers/home_controller.dart';
import '../../gps/controllers/gps_controller.dart';

class CameraController extends GetxController {
  // Camera related
  cam.CameraController? cameraController;
  final RxBool isCameraInitialized = false.obs;
  final RxBool isFlashOn = false.obs;
  final RxBool isProcessing = false.obs;
  
  // Available cameras
  List<cam.CameraDescription> cameras = [];
  
  // Services
  final AuthService _authService = Get.find();
  final ApiService _apiService = Get.find();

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
      isProcessing.value = true;
      
      final cam.XFile picture = await cameraController!.takePicture();
      developer.log('Picture taken: ${picture.path}', name: 'CameraController');
      
      // Convert image to base64
      final bytes = await picture.readAsBytes();
      final base64Image = base64Encode(bytes);
      
      // Get GPS controller data
      GpsController gpsController;
      try {
        gpsController = Get.find<GpsController>();
      } catch (e) {
        developer.log('GPS Controller not found, creating new one', name: 'CameraController');
        gpsController = Get.put(GpsController());
        // Give some time for GPS to initialize
        await Future.delayed(Duration(seconds: 2));
      }
      
      // Ensure GPS has current location
      if (gpsController.currentLocation.value.latitude == -6.969182 && 
          gpsController.currentLocation.value.longitude == 107.629251) {
        developer.log('GPS still using default location, refreshing...', name: 'CameraController');
        await gpsController.refreshLocation();
      }
      
      // Perform check-in with location and photo
      final response = await _apiService.toggleCheckInOutWithLocation(
        sessionToken: _authService.sessionToken,
        latitude: gpsController.currentLocation.value.latitude.toString(),
        longitude: gpsController.currentLocation.value.longitude.toString(),
        location: gpsController.currentAddress.value,
        cameraImage: base64Image,
        notes: 'Check-in via Face recognition',
      );
      
      if (response.success && response.data != null) {
        final result = response.data!;
        
        // Update home controller using dedicated method
        final homeController = Get.find<HomeController>();
        final checkInTimeFormatted = result.checkInTime?.isNotEmpty == true 
            ? result.checkInTime! 
            : TimeUtils.formatTime12Hour(DateTime.now());
            
        homeController.updateCheckInStatus(
          isCheckedInStatus: result.isCheckedIn,
          checkInTimeValue: checkInTimeFormatted,
          checkOutTimeValue: '--:--',
          workingHoursValue: '00:00:00',
        );
        
        developer.log('Camera check-in successful, updated HomeController state', name: 'CameraController');
        
        Get.snackbar(
          'Check-in Successful', 
          'Welcome! You have been checked in at $checkInTimeFormatted',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          icon: const Icon(Icons.check_circle, color: Colors.white),
          duration: const Duration(seconds: 3),
        );
        
        // Navigate back to home
        Get.offAllNamed('/home');
        
      } else {
        Get.snackbar(
          'Check-in Failed', 
          response.message,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      
    } catch (e) {
      developer.log('Take picture failed: $e', name: 'CameraController');
      Get.snackbar(
        'Camera Error', 
        'Failed to process check-in: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isProcessing.value = false;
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

