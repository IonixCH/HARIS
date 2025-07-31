import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import '../../../services/auth_service.dart';
import '../../../services/settings_service.dart';
import '../../../data/providers/api_service.dart';
import '../../profile/controllers/profile_controller.dart';

class PersonalDataController extends GetxController {
  // Controller untuk field
  final fullNameCtrl = TextEditingController();
  final usernameCtrl = TextEditingController();
  final departmentCtrl = TextEditingController();
  final positionCtrl = TextEditingController();

  // Foto profil
  final photoBytes = Rxn<Uint8List>();

  // Loading state untuk mencegah multiple API calls
  final isUpdating = false.obs;

  final count = 0.obs;
  @override
  void onInit() {
    super.onInit();
    // Ambil data user yang sudah login
    final user = Get.find<AuthService>().currentUser;
    if (user != null) {
      if (user.name.isNotEmpty) {
        fullNameCtrl.text = user.name;
      }
      if (user.username != null && user.username!.isNotEmpty) {
        usernameCtrl.text = user.username!;
      }
      // Set department & position dari user
      if (user.departmentName != null && user.departmentName!.isNotEmpty) {
        departmentCtrl.text = user.departmentName!;
      }
      if (user.position != null && user.position!.isNotEmpty) {
        positionCtrl.text = user.position!;
      }
    }

    // Load existing photo if available
    _loadExistingPhoto();
  }

  Future<void> _loadExistingPhoto() async {
    try {
      final authService = Get.find<AuthService>();
      final apiService = Get.find<ApiService>();
      final user = authService.currentUser;

      if (user?.id != null) {
        final response = await apiService.getEmployeePhotoInfo(
          sessionToken: authService.sessionToken,
          userId: user!.id,
        );

        if (response.success && response.data != null) {
          final photoData = response.data!;
          final imageUrl = photoData['image_url'] as String?;

          if (imageUrl != null && imageUrl.isNotEmpty) {
            // Download the actual image data
            await _downloadExistingPhoto(imageUrl);
          }
        }
      }
    } catch (e) {
      Get.log('Error loading existing photo: $e');
    }
  }

  Future<void> _downloadExistingPhoto(String imageUrl) async {
    try {
      final apiService = Get.find<ApiService>();

      // Build full URL if needed
      String fullUrl = imageUrl;
      if (!imageUrl.startsWith('http')) {
        final settingsService = Get.find<SettingsService>();
        final baseUrl = settingsService.baseUrl;
        fullUrl = '$baseUrl$imageUrl';
      }

      final response = await apiService.downloadImage(fullUrl);
      if (response != null) {
        photoBytes.value = Uint8List.fromList(response);
      }
    } catch (e) {
      Get.log('Error downloading existing photo: $e');
    }
  }

  @override
  void onReady() {
    super.onReady();
    // Ambil nama terbaru dari ProfileController setiap kali halaman muncul
    final profileCtrl = Get.find<ProfileController>();
    fullNameCtrl.text = profileCtrl.userName.value;
  }

  @override
  void onClose() {
    fullNameCtrl.dispose();
    usernameCtrl.dispose();
    departmentCtrl.dispose();
    positionCtrl.dispose();
    super.onClose();
  }

  void increment() => count.value++;

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) {
      final bytes = await picked.readAsBytes();

      // Check file size (max 5MB)
      if (bytes.length > 5 * 1024 * 1024) {
        Get.snackbar(
          'Error',
          'Image too large. Please select an image smaller than 5MB.',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      photoBytes.value = bytes;
      Get.snackbar(
        'Success',
        'Photo selected successfully. Don\'t forget to save your changes.',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    }
  }

  Future<void> pickImageFromGallery() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 40, // Reduced from 60 to 40 - much smaller
      maxWidth: 512, // Reduced from 800 to 512 - faster upload
      maxHeight: 512, // Reduced from 800 to 512 - faster upload
    );
    if (picked != null) {
      final bytes = await picked.readAsBytes();

      // Reduced file size limit to 1MB for faster upload
      if (bytes.length > 1 * 1024 * 1024) {
        Get.snackbar(
          'Error',
          'Image too large. Please select an image smaller than 1MB.',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      photoBytes.value = bytes;
    }
  }

  Future<void> pickImageFromCamera() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 40, // Reduced from 60 to 40 - much smaller
      maxWidth: 512, // Reduced from 800 to 512 - faster upload
      maxHeight: 512, // Reduced from 800 to 512 - faster upload
    );
    if (picked != null) {
      final bytes = await picked.readAsBytes();

      // Reduced file size limit to 1MB for faster upload
      if (bytes.length > 1 * 1024 * 1024) {
        Get.snackbar(
          'Error',
          'Image too large. Please select an image smaller than 1MB.',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      photoBytes.value = bytes;
    }
  }

  void removePhoto() {
    Get.dialog(
      AlertDialog(
        title: const Text('Remove Photo'),
        content: const Text(
          'Are you sure you want to remove your profile photo?',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              photoBytes.value = null;
              Get.snackbar(
                'Success',
                'Photo removed. Don\'t forget to save your changes.',
                backgroundColor: Colors.orange,
                colorText: Colors.white,
              );
            },
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // Update profile to backend
  Future<void> updateProfile() async {
    // Cegah multiple calls
    if (isUpdating.value) {
      return;
    }

    try {
      isUpdating.value = true;

      final authService = Get.find<AuthService>();
      final apiService = Get.find<ApiService>();
      final user = authService.currentUser;

      if (user?.id == null) {
        Get.snackbar(
          'Error',
          'User ID not found',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      bool hasChanges = false;

      // Upload photo first if exists - NO LOADING DIALOG
      if (photoBytes.value != null) {
        // Show simple snackbar instead of blocking loading
        Get.snackbar(
          'Uploading...',
          'Photo is being uploaded in background',
          backgroundColor: Colors.blue,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );

        try {
          final photoResponse = await apiService
              .uploadEmployeePhoto(
                sessionToken: authService.sessionToken,
                userId: user!.id,
                photoBytes: photoBytes.value!,
                fileName:
                    'profile_${user.id}_${DateTime.now().millisecondsSinceEpoch}.jpg',
              )
              .timeout(
                const Duration(seconds: 15),
              ); // Reduced from 30 to 15 seconds

          if (photoResponse.success) {
            hasChanges = true;

            // Add small delay to ensure backend has finished processing
            await Future.delayed(const Duration(milliseconds: 500));

            // Refresh foto di ProfileController dari server
            final profileCtrl = Get.find<ProfileController>();
            await profileCtrl.refreshPhoto();
          } else {
            Get.snackbar(
              'Upload Failed',
              'Photo upload failed. Please try again with a smaller image.',
              backgroundColor: Colors.red,
              colorText: Colors.white,
            );
            return; // Stop here if photo upload fails
          }
        } catch (e) {
          Get.snackbar(
            'Upload Failed',
            'Photo upload failed. Please check your internet connection.',
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          return; // Stop here if photo upload fails
        }
      }

      // Prepare update data for basic profile fields
      final updateData = <String, dynamic>{};

      // Update name if changed
      final fullName = fullNameCtrl.text.trim();
      if (fullName.isNotEmpty && fullName != user?.name) {
        updateData['name'] = fullName;
      }

      // Update username if changed
      final username = usernameCtrl.text.trim();
      if (username.isNotEmpty && username != user?.username) {
        updateData['username'] = username;
      }

      // Update other profile fields if needed
      if (updateData.isNotEmpty) {
        // Send update to backend
        final response = await apiService.updateEmployee(
          sessionToken: authService.sessionToken,
          employeeId: user!.id,
          data: updateData,
        );

        if (response.success) {
          hasChanges = true;

          // Update local data
          final profileCtrl = Get.find<ProfileController>();

          // Update nama jika berubah
          if (updateData.containsKey('name')) {
            profileCtrl.updateName(fullName);
          }

          // Update username jika berubah
          if (updateData.containsKey('username')) {
            Get.log('Username updated to: $username');
          }

          // PENTING: Refresh data user dari server untuk sinkronisasi
          try {
            await _refreshUserData();
          } catch (e) {
            Get.log('Failed to refresh user data: $e');
          }
        } else {
          Get.snackbar(
            'Error',
            response.message,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          return;
        }
      }

      if (hasChanges) {
        Get.snackbar(
          'Success',
          'Profile updated successfully',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        Get.back(); // Only this Get.back() to close the page
      } else {
        Get.snackbar(
          'Info',
          'No changes to update',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update profile: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isUpdating.value = false;
    }
  }

  /// Refresh user data from server after successful update
  Future<void> _refreshUserData() async {
    try {
      final authService = Get.find<AuthService>();

      // Refresh user data from server
      await authService.refreshUser();

      // Update the text controllers with fresh data
      final user = authService.currentUser;
      if (user != null) {
        if (user.name.isNotEmpty) {
          fullNameCtrl.text = user.name;
        }
        if (user.username != null && user.username!.isNotEmpty) {
          usernameCtrl.text = user.username!;
        }
        if (user.departmentName != null && user.departmentName!.isNotEmpty) {
          departmentCtrl.text = user.departmentName!;
        }
        if (user.position != null && user.position!.isNotEmpty) {
          positionCtrl.text = user.position!;
        }
      }

      // Refresh ProfileController data
      final profileCtrl = Get.find<ProfileController>();
      await profileCtrl
          .refreshProfile(); // This will reload user data and photo from server
    } catch (e) {
      Get.log('Error refreshing user data: $e');
    }
  }
}
