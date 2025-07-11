import 'package:get/get.dart';

import '../controllers/camera_controller.dart';
import '../../gps/controllers/gps_controller.dart';

class CameraBinding extends Bindings {
  @override
  void dependencies() {
    // Ensure GPS controller is available
    if (!Get.isRegistered<GpsController>()) {
      Get.put<GpsController>(GpsController());
    }
    
    Get.lazyPut<CameraController>(
      () => CameraController(),
    );
  }
}
