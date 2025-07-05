import 'package:get/get.dart';

import '../controllers/correction_controller.dart';

class CorrectionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CorrectionController>(
      () => CorrectionController(),
    );
  }
}
