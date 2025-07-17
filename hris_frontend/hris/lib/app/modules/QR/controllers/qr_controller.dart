import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/services.dart';

class QrController extends GetxController {
  late MobileScannerController scannerController;
  
  RxBool isScanning = true.obs;
  RxBool isCameraInitialized = false.obs;
  RxBool hasPermission = false.obs;
  RxString scannedResult = ''.obs;
  RxString errorMessage = ''.obs;
  RxBool isFlashOn = false.obs;
  RxBool isFrontCamera = false.obs;

  @override
  void onInit() {
    super.onInit();
    if (kIsWeb) {
      // Web platform - show not supported message
      errorMessage.value = 'QR Scanner is not supported on web platform. Please use mobile app.';
      return;
    }
    initializeQRScanner();
  }

  Future<void> initializeQRScanner() async {
    try {
      print('🔵 Initializing QR Scanner...');
      
      // Check if running on web
      if (kIsWeb) {
        errorMessage.value = 'QR Scanner is not supported on web platform. Please use mobile app.';
        print('❌ QR Scanner not supported on web');
        return;
      }
      
      // Check and request camera permission
      await checkCameraPermission();
      
      if (!hasPermission.value) {
        errorMessage.value = 'Camera permission is required to scan QR codes';
        print('❌ Camera permission denied');
        return;
      }

      // Initialize scanner controller
      scannerController = MobileScannerController(
        detectionSpeed: DetectionSpeed.normal,
        facing: CameraFacing.back,
        torchEnabled: false,
        returnImage: false,
        useNewCameraSelector: true,
      );

      print('✅ QR Scanner initialized successfully');
      isCameraInitialized.value = true;
      
    } catch (e) {
      print('❌ Error initializing QR Scanner: $e');
      errorMessage.value = 'Failed to initialize camera: $e';
      isCameraInitialized.value = false;
    }
  }

  Future<void> checkCameraPermission() async {
    try {
      PermissionStatus permission = await Permission.camera.status;
      
      if (permission.isDenied) {
        permission = await Permission.camera.request();
      }
      
      hasPermission.value = permission.isGranted;
      
      if (permission.isPermanentlyDenied) {
        errorMessage.value = 'Camera permission permanently denied. Please enable it in app settings.';
      }
      
      print('📱 Camera permission status: ${permission.toString()}');
    } catch (e) {
      print('❌ Error checking camera permission: $e');
      hasPermission.value = false;
    }
  }

  void onDetect(BarcodeCapture capture) {
    try {
      if (capture.barcodes.isNotEmpty) {
        final String code = capture.barcodes.first.rawValue ?? '';
        
        if (code.isNotEmpty && isScanning.value) {
          print('🎯 QR Code detected: $code');
          scannedResult.value = code;
          isScanning.value = false;
          
          // Provide haptic feedback
          HapticFeedback.mediumImpact();
          
          // Show success dialog or navigate
          Get.dialog(
            AlertDialog(
              title: Text('QR Code Scanned'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Result:'),
                  SizedBox(height: 8),
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Text(
                      code,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: code));
                    Get.back();
                    Get.snackbar('Copied', 'QR code copied to clipboard');
                  },
                  child: Text('Copy'),
                ),
                TextButton(
                  onPressed: () {
                    Get.back();
                    startScanning();
                  },
                  child: Text('Scan Again'),
                ),
                TextButton(
                  onPressed: () => Get.back(),
                  child: Text('Close'),
                ),
              ],
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Error processing QR code: $e');
      errorMessage.value = 'Error processing QR code: $e';
    }
  }

  void startScanning() {
    print('🔄 Starting QR scanning...');
    isScanning.value = true;
    scannedResult.value = '';
    errorMessage.value = '';
  }

  void stopScanning() {
    print('⏹️ Stopping QR scanning...');
    isScanning.value = false;
  }

  Future<void> toggleFlash() async {
    try {
      await scannerController.toggleTorch();
      isFlashOn.value = !isFlashOn.value;
      print('💡 Flash toggled: ${isFlashOn.value}');
    } catch (e) {
      print('❌ Error toggling flash: $e');
    }
  }

  Future<void> switchCamera() async {
    try {
      await scannerController.switchCamera();
      isFrontCamera.value = !isFrontCamera.value;
      print('📷 Camera switched: ${isFrontCamera.value ? 'Front' : 'Back'}');
    } catch (e) {
      print('❌ Error switching camera: $e');
    }
  }

  void resetScanner() {
    print('🔄 Resetting QR scanner...');
    scannedResult.value = '';
    errorMessage.value = '';
    startScanning();
  }

  Future<void> retryInitialization() async {
    print('🔄 Retrying QR scanner initialization...');
    isCameraInitialized.value = false;
    errorMessage.value = '';
    await initializeQRScanner();
  }

  @override
  void onClose() {
    try {
      scannerController.dispose();
      print('🗑️ QR Scanner disposed');
    } catch (e) {
      print('❌ Error disposing scanner: $e');
    }
    super.onClose();
  }
}
