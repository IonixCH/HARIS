import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

class GpsController extends GetxController {
  final officeLatLng = const LatLng(-6.969182, 107.629251); // Sukapura coordinates

  final count = 0.obs;
  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  void increment() => count.value++;
}
