import 'package:get/get.dart';
import '../../../services/auth_service.dart';

class ProfileController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  // Observable user data
  final userName = ''.obs;
  final userPosition = ''.obs;
  final userEmail = ''.obs;
  final userPhone = ''.obs;

  @override
  void onInit() {
    super.onInit();
    final user = _authService.currentUser;
    userName.value = user?.name ?? '-';
    userPosition.value = user?.position ?? '-';
    userEmail.value = user?.email ?? '-';
    userPhone.value = user?.phone ?? '08324139134';
  }
}
