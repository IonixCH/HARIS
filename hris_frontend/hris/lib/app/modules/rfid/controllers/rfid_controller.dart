import 'package:get/get.dart';

class RfidController extends GetxController {

  final count = 0.obs;
  final scanningStatus = 'Ready to scan RFID card'.obs;


  void increment() => count.value++;
}
