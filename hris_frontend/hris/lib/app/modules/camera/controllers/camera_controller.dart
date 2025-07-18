import 'package:get/get.dart';
import 'package:camera/camera.dart' as cam;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:developer' as developer;
import 'dart:convert';
import '../../gps/controllers/gps_controller.dart';

class CameraController extends GetxController {
  // Camera related
  cam.CameraController? cameraController;
  final RxBool isCameraInitialized = false.obs;
  final RxBool isFlashOn = false.obs;
  final RxBool isProcessing = false.obs;
  
  // Available cameras
  List<cam.CameraDescription> cameras = [];

  @override
  void onInit() {
    super.onInit();
    _initializeCamera();
  }

  // Public method for retrying camera initialization
  Future<void> retryCamera() async {
    await _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      developer.log('Initializing camera...', name: 'CameraController');
      
      // Special handling for web platform
      if (kIsWeb) {
        developer.log('Running on web platform, using alternative camera setup', name: 'CameraController');
        
        try {
          // Get available cameras
          cameras = await cam.availableCameras();
          
          if (cameras.isEmpty) {
            developer.log('No cameras available on web', name: 'CameraController');
            Get.snackbar(
              'Camera Error', 
              'No cameras found. Please ensure camera permission is granted.',
              backgroundColor: Colors.red,
              colorText: Colors.white,
            );
            return;
          }

          // Find front camera for web (better for selfie)
          cam.CameraDescription selectedCamera = cameras.first;
          for (var camera in cameras) {
            if (camera.lensDirection == cam.CameraLensDirection.front) {
              selectedCamera = camera;
              break;
            }
          }

          // Initialize camera controller for web
          cameraController = cam.CameraController(
            selectedCamera,
            cam.ResolutionPreset.medium, // Lower resolution for web
            enableAudio: false,
          );

          await cameraController!.initialize();
          isCameraInitialized.value = true;
          
          developer.log('Web camera initialized successfully', name: 'CameraController');
          
        } catch (webError) {
          developer.log('Web camera initialization failed: $webError', name: 'CameraController');
          
          // Show specific error for web
          Get.snackbar(
            'Camera Permission Required', 
            'Please allow camera access in your browser and refresh the page',
            backgroundColor: Colors.orange,
            colorText: Colors.white,
            duration: Duration(seconds: 5),
          );
          return;
        }
        
      } else {
        // Mobile platform handling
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

        // Initialize camera controller with front camera for selfie
        cam.CameraDescription selectedCamera = cameras.first;
        for (var camera in cameras) {
          if (camera.lensDirection == cam.CameraLensDirection.front) {
            selectedCamera = camera;
            break;
          }
        }

        cameraController = cam.CameraController(
          selectedCamera,
          cam.ResolutionPreset.high,
          enableAudio: false,
        );

        await cameraController!.initialize();
        isCameraInitialized.value = true;
        
        developer.log('Mobile camera initialized successfully', name: 'CameraController');
      }
      
    } catch (e) {
      developer.log('Camera initialization failed: $e', name: 'CameraController');
      Get.snackbar(
        'Camera Error', 
        'Failed to initialize camera. Please check permissions.',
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
        'Camera not ready. Please wait or refresh the page.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
    
    try {
      isProcessing.value = true;
      
      developer.log('Taking picture...', name: 'CameraController');
      
      // Take picture with error handling
      cam.XFile picture;
      try {
        picture = await cameraController!.takePicture();
        developer.log('Picture taken: ${picture.path}', name: 'CameraController');
      } catch (pictureError) {
        developer.log('Failed to take picture: $pictureError', name: 'CameraController');
        
        if (kIsWeb) {
          Get.snackbar(
            'Camera Error', 
            'Failed to capture photo. Please ensure camera permission is granted and try again.',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: Duration(seconds: 4),
          );
        } else {
          Get.snackbar(
            'Camera Error', 
            'Failed to take picture: $pictureError',
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
        return;
      }
      
      // Convert image to base64
      final bytes = await picture.readAsBytes();
      final base64Image = base64Encode(bytes);
      
      developer.log('Image converted to base64, size: ${bytes.length} bytes', name: 'CameraController');
      
      // Get GPS controller data
      GpsController gpsController;
      try {
        gpsController = Get.find<GpsController>();
      } catch (e) {
        developer.log('GPS Controller not found, creating new one', name: 'CameraController');
        gpsController = Get.put(GpsController());
        // Give some time for GPS to initialize
        await Future.delayed(Duration(seconds: 3));
      }
      
      // Ensure GPS has current location and force refresh
      await gpsController.refreshLocation();
      
      // Wait a bit more to ensure GPS is updated
      await Future.delayed(Duration(seconds: 1));
      
      developer.log('GPS Info - Current: ${gpsController.currentLocation.value.latitude}, ${gpsController.currentLocation.value.longitude}', name: 'CameraController');
      developer.log('GPS Info - Office: ${gpsController.officeLatLng.value.latitude}, ${gpsController.officeLatLng.value.longitude}', name: 'CameraController');
      developer.log('GPS Info - Distance: ${gpsController.distanceFromOffice.value}m, InRange: ${gpsController.isInRange.value}', name: 'CameraController');
      
      // Check if GPS shows we're in range but still force check
      if (!gpsController.isInRange.value) {
        Get.snackbar(
          'Check-in Failed', 
          'GPS shows you are ${gpsController.distanceFromOffice.value.toStringAsFixed(0)}m from office. Please move closer to office (max: 2km).',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
        );
        return;
      }
      
      // Save the image temporarily and navigate to selfie details
      developer.log('Navigating to selfie details page with image data', name: 'CameraController');
      developer.log('Base64 image length: ${base64Image.length}', name: 'CameraController');
      developer.log('Base64 image preview: ${base64Image.length > 100 ? base64Image.substring(0, 100) + '...' : base64Image}', name: 'CameraController');
      
      // Navigate to selfie details page for confirmation
      Get.toNamed('/selfie-details', arguments: {
        'imagePath': base64Image,
        'latitude': gpsController.currentLocation.value.latitude.toString(),
        'longitude': gpsController.currentLocation.value.longitude.toString(),
        'address': gpsController.currentAddress.value,
      });
      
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

