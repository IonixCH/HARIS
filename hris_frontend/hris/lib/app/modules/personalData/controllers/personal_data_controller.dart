import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import '../../../services/auth_service.dart'; 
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
      print('DEBUG PERSONAL DATA CONTROLLER - user.position: ${user.position}');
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
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      photoBytes.value = bytes;
    }
  }

  // Update profile to backend
  Future<void> updateProfile() async {
    // Cegah multiple calls
    if (isUpdating.value) {
      print('Update already in progress, skipping...');
      return;
    }
    
    try {
      isUpdating.value = true;
      
      final authService = Get.find<AuthService>();
      final apiService = Get.find<ApiService>();
      final user = authService.currentUser;
      
      if (user?.id == null) {
        Get.snackbar('Error', 'User ID not found', 
                     backgroundColor: Colors.red, colorText: Colors.white);
        return;
      }

      // Prepare update data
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

      if (updateData.isEmpty) {
        Get.snackbar('Info', 'No changes to update', 
                     backgroundColor: Colors.orange, colorText: Colors.white);
        return;
      }

      // Show loading
      Get.dialog(
        const Center(
          child: CircularProgressIndicator(),
        ),
        barrierDismissible: false,
      );

      // Send update to backend
      final response = await apiService.updateEmployee(
        sessionToken: authService.sessionToken,
        employeeId: user!.id,
        data: updateData,
      );

      // Close loading
      Get.back();

      if (response.success) {
        // Update local data
        final profileCtrl = Get.find<ProfileController>();
        
        // Update foto ke ProfileController jika ada
        final photo = photoBytes.value;
        if (photo != null) {
          profileCtrl.updatePhoto(photo);
        }
        
        // Update nama jika berubah
        if (updateData.containsKey('name')) {
          profileCtrl.updateName(fullName);
        }
        
        // Update username jika berubah 
        if (updateData.containsKey('username')) {
          print('Username updated to: $username');
        }

        // PENTING: Refresh data user dari server untuk sinkronisasi
        try {
          await _refreshUserData();
        } catch (e) {
          print('Failed to refresh user data: $e');
        }

        Get.snackbar('Success', 'Profile updated successfully', 
                     backgroundColor: Colors.green, colorText: Colors.white);
        Get.back();
      } else {
        Get.snackbar('Error', response.message, 
                     backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      // Close loading if still open
      if (Get.isDialogOpen == true) Get.back();
      
      Get.snackbar('Error', 'Failed to update profile:  {e.toString()}', 
                   backgroundColor: Colors.red, colorText: Colors.white);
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
        print('DEBUG REFRESH USER DATA - user.position: ${user?.position}');
        if (user.position != null && user.position!.isNotEmpty) {
          positionCtrl.text = user.position!;
        }
      }
      
      // Refresh ProfileController data
      final profileCtrl = Get.find<ProfileController>();
      profileCtrl.onInit(); // This will reload user data from AuthService
      
    } catch (e) {
      print('Error refreshing user data: $e');
    }
  }
}
