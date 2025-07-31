import 'package:get/get.dart';
import '../../../services/auth_service.dart';
import '../../../services/settings_service.dart';
import '../../../data/providers/api_service.dart';
import 'dart:typed_data';

class ProfileController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final ApiService _apiService = Get.find<ApiService>();

  final userName = ''.obs;
  final userPosition = ''.obs;
  final userEmail = ''.obs;
  final userPhone = ''.obs;

  final userPhoto = Rxn<Uint8List>();

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
  }

  @override
  void onReady() {
    super.onReady();
    _loadUserPhoto();
  }

  void onPageResumed() {
    Get.log('Profile Controller: Page resumed, refreshing photo...');
    _loadUserPhoto();
  }

  void _loadUserData() {
    final user = _authService.currentUser;
    userName.value = user?.name ?? '-';
    userPosition.value = user?.position ?? '-';
    userEmail.value = user?.email ?? '-';
    userPhone.value = user?.phone ?? '-';
    Get.log('User phone: ${user?.phone}');
  }

  Future<void> _loadUserPhoto() async {
    try {
      final user = _authService.currentUser;
      if (user?.id != null) {
        Get.log('Profile Controller: Loading photo for user ${user!.id}');

        final response = await _apiService.getEmployeePhotoInfo(
          sessionToken: _authService.sessionToken,
          userId: user.id,
        );

        Get.log(
          'Profile Controller: Photo info response success: ${response.success}',
        );

        if (response.success && response.data != null) {
          final photoData = response.data!;
          final hasPhoto = photoData['has_photo'] as bool? ?? false;
          final imageUrl = photoData['image_url'] as String?;

          Get.log('Profile Controller: Has photo: $hasPhoto, URL: $imageUrl');

          if (hasPhoto && imageUrl != null && imageUrl.isNotEmpty) {
            // Download the actual image data
            await _downloadPhoto(imageUrl);
          } else {
            // No photo available, clear existing photo
            userPhoto.value = null;
            Get.log(
              'Profile Controller: No photo available, cleared userPhoto',
            );
          }
        } else {
          userPhoto.value = null;
          Get.log('Profile Controller: Failed to get photo info');
        }
      }
    } catch (e) {
      Get.log('Profile Controller: Error loading photo: $e');
      userPhoto.value = null;
    }
  }

  Future<void> _downloadPhoto(String imageUrl) async {
    try {
      Get.log('Profile Controller: Downloading photo from: $imageUrl');

      // Build full URL if needed
      String fullUrl = imageUrl;
      if (!imageUrl.startsWith('http')) {
        final settingsService = Get.find<SettingsService>();
        final baseUrl = settingsService.baseUrl;
        fullUrl = '$baseUrl$imageUrl';
      }

      // Add timestamp to bypass cache
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final separator = fullUrl.contains('?') ? '&' : '?';
      fullUrl = '$fullUrl${separator}t=$timestamp';

      Get.log('Profile Controller: Full URL with cache buster: $fullUrl');

      final response = await _apiService.downloadImage(
        fullUrl,
        sessionToken: _authService.sessionToken,
      );
      if (response != null) {
        Get.log(
          'Profile Controller: Photo downloaded successfully, size: ${response.length}',
        );
        userPhoto.value = Uint8List.fromList(response);
        Get.log('Profile Controller: userPhoto updated');
      } else {
        Get.log('Profile Controller: Failed to download photo');
        userPhoto.value = null;
      }
    } catch (e) {
      Get.log('Profile Controller: Error downloading photo: $e');
      userPhoto.value = null;
    }
  }

  // Method to manually refresh photo (can be called from UI)
  Future<void> refreshPhoto() async {
    Get.log('Profile Controller: refreshPhoto() called');

    // Force clear current photo first
    userPhoto.value = null;

    // Add longer delay to ensure backend processing is complete
    await Future.delayed(const Duration(milliseconds: 1000));

    // Try multiple times if needed
    for (int attempt = 1; attempt <= 3; attempt++) {
      Get.log('Profile Controller: Refresh attempt $attempt');
      await _loadUserPhoto();

      if (userPhoto.value != null) {
        Get.log(
          'Profile Controller: Photo loaded successfully on attempt $attempt',
        );
        break;
      }

      if (attempt < 3) {
        await Future.delayed(const Duration(milliseconds: 500));
      }
    }

    Get.log('Profile Controller: refreshPhoto() completed');
  }

  void updatePhoto(Uint8List photo) {
    userPhoto.value = photo;
  }

  void updateName(String name) {
    userName.value = name;
  }

  void updatePosition(String position) {
    userPosition.value = position;
  }

  Future<void> refreshProfile() async {
    _loadUserData();
    await _loadUserPhoto();
  }
}
