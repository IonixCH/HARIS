import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:camera/camera.dart';
import '../controllers/qr_controller.dart';

class QrView extends GetView<QrController> {
  const QrView({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera preview or black background fallback
          Obx(() {
            if (controller.isCameraInitialized.value && 
                controller.cameraController != null) {
              return SizedBox(
                width: double.infinity,
                height: double.infinity,
                child: CameraPreview(controller.cameraController!),
              );
            } else {
              // Fallback to black background with gradient
              return Container(
                width: double.infinity,
                height: double.infinity,
                color: Colors.black,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color.fromARGB(255, 0, 0, 0).withValues(alpha: 0.8),
                        const Color.fromARGB(255, 0, 0, 0).withValues(alpha: 0.6),
                        const Color.fromARGB(255, 0, 0, 0).withValues(alpha: 0.8),
                      ],
                    ),
                  ),
                ),
              );
            }
          }),
          
          // Scanning overlay with cutout
          Container(
            width: double.infinity,
            height: double.infinity,
            child: CustomPaint(
              painter: QRScannerOverlay(),
            ),
          ),
          
          // Top blue header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 70,
              decoration: const BoxDecoration(
                color: Color(0xFF4285F4),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Get.back(),
                      ),
                      const Expanded(
                        child: Text(
                          'Scan QR',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(width: 48), // Balance the back button
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          // Scanning frame
          Center(
            child: GestureDetector(
              onTap: controller.simulateQRScan,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.blue,
                    width: 3,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Stack(
                  children: [
                    // Corner indicators
                    Positioned(
                      top: -3,
                      left: -3,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: const BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: -3,
                      right: -3,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: const BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -3,
                      left: -3,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: const BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -3,
                      right: -3,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: const BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.only(
                            bottomRight: Radius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    // Scanning line animation
                    Obx(() => AnimatedPositioned(
                      duration: const Duration(milliseconds: 100),
                      top: controller.scanLinePosition.value,
                      left: 10,
                      right: 10,
                      child: Container(
                        height: 2,
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          boxShadow: [
                            BoxShadow(
                              color: const Color.fromRGBO(33, 150, 243, 1).withValues(alpha: 0.5),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    )),
                    // Instruction text
                    const Center(
                      child: Text(
                        'Tap to simulate scan',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Bottom cancel button
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: ElevatedButton(
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4285F4),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Cancel',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
          
          // Flash toggle button (optional)
          Positioned(
            bottom: 140,
            right: 30,
            child: Obx(() => FloatingActionButton(
              mini: true,
              backgroundColor: Colors.white.withValues(alpha: 0.8),
              onPressed: controller.toggleFlash,
              child: Icon(
                controller.isFlashOn.value ? Icons.flash_on : Icons.flash_off,
                color: Colors.black,
              ),
            )),
          ),
        ],
      ),
    );
  }
}

// Custom painter for QR scanner overlay
class QRScannerOverlay extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color.fromARGB(255, 0, 0, 0).withValues(alpha: 0.7);
    
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    const cutoutSize = 250.0;
    
    final cutoutRect = Rect.fromCenter(
      center: Offset(centerX, centerY),
      width: cutoutSize,
      height: cutoutSize,
    );
    
    final outerRect = Rect.fromLTWH(0, 0, size.width, size.height);
    
    final path = Path()
      ..addRect(outerRect)
      ..addRRect(RRect.fromRectAndRadius(cutoutRect, const Radius.circular(12)))
      ..fillType = PathFillType.evenOdd;
    
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
