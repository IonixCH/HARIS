import 'package:get/get.dart';

import '../controllers/selfie_details_controller.dart';

class SelfieDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SelfieDetailsController>(
      () => SelfieDetailsController(),
    );
  }
}
