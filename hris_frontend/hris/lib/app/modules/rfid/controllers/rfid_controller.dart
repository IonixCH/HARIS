import 'package:get/get.dart';

class RfidController extends GetxController {
  //TODO: Implement RfidController

  final count = 0.obs;
  final scanningStatus = 'Ready to scan RFID card'.obs;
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
