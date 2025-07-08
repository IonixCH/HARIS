import 'package:get/get.dart';

import '../controllers/rfid_controller.dart';

class RfidBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RfidController>(
      () => RfidController(),
    );
  }
}
