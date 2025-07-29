import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/personal_data_controller.dart';

class PersonalDataView extends GetView<PersonalDataController> {
  const PersonalDataView({super.key});

  @override
  Widget build(BuildContext context) {
    final Color primary = const Color(0xFF4285F4);
    return Scaffold(
      backgroundColor: primary,
      body: Stack(
        children: [
          Positioned.fill(
            top: 120,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
            ),
          ),
          Column(
            children: [
              // AppBar custom
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 40,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.white,
                        radius: 18,
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back, color: Color(0xFF7C4DFF), size: 20),
                          onPressed: Get.back,
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'Personal Data',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48), 
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      const Text(
                        'My Personal Data',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Details about my personal data',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 28),
                      Center(
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: _showPhotoOptions,
                              child: Obx(() {
                                final photo = controller.photoBytes.value;
                                if (photo != null) {
                                  return ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Stack(
                                      children: [
                                        Container(
                                          width: 140,
                                          height: 140,
                                          child: Image.memory(
                                            photo,
                                            width: 140,
                                            height: 140,
                                            fit: BoxFit.cover,
                                            gaplessPlayback: true,
                                            excludeFromSemantics: true,
                                          ),
                                        ),
                                        // Edit overlay
                                        Positioned(
                                          bottom: 0,
                                          right: 0,
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: const BoxDecoration(
                                              color: Colors.black54,
                                              borderRadius: BorderRadius.only(
                                                topLeft: Radius.circular(8),
                                              ),
                                            ),
                                            child: const Icon(
                                              Icons.edit,
                                              color: Colors.white,
                                              size: 16,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                } else {
                                  return Container(
                                    width: 140,
                                    height: 140,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE9E9E9),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.grey.shade300),
                                    ),
                                    child: const Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.photo_camera_outlined,
                                          size: 40,
                                          color: Colors.grey,
                                        ),
                                        SizedBox(height: 8),
                                        Text(
                                          'Tap to add photo',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }
                              }),
                            ),
                            const SizedBox(height: 8),
                            // Photo action buttons
                            Obx(() {
                              final photo = controller.photoBytes.value;
                              return Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (photo == null) ...[
                                    TextButton.icon(
                                      onPressed: () => controller.pickImageFromGallery(),
                                      icon: const Icon(Icons.photo_library, size: 16),
                                      label: const Text('Gallery'),
                                      style: TextButton.styleFrom(
                                        foregroundColor: const Color(0xFF7C4DFF),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    TextButton.icon(
                                      onPressed: () => controller.pickImageFromCamera(),
                                      icon: const Icon(Icons.camera_alt, size: 16),
                                      label: const Text('Camera'),
                                      style: TextButton.styleFrom(
                                        foregroundColor: const Color(0xFF7C4DFF),
                                      ),
                                    ),
                                  ] else ...[
                                    TextButton.icon(
                                      onPressed: _showPhotoOptions,
                                      icon: const Icon(Icons.edit, size: 16),
                                      label: const Text('Change'),
                                      style: TextButton.styleFrom(
                                        foregroundColor: const Color(0xFF7C4DFF),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    TextButton.icon(
                                      onPressed: controller.removePhoto,
                                      icon: const Icon(Icons.delete, size: 16),
                                      label: const Text('Remove'),
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.red,
                                      ),
                                    ),
                                  ],
                                ],
                              );
                            }),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      // FULL NAME
                      TextFormField(
                        controller: controller.fullNameCtrl,
                        decoration: InputDecoration(
                          labelText: 'Full Name',
                          prefixIcon: const Icon(Icons.person_outline, color: Color(0xFF7C4DFF)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          hintText: 'Enter Full Name',
                        ),
                      ),
                      const SizedBox(height: 20),
                      // USERNAME
                      TextFormField(
                        controller: controller.usernameCtrl,
                        decoration: InputDecoration(
                          labelText: 'Username',
                          prefixIcon: const Icon(Icons.person_outline, color: Color(0xFF7C4DFF)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          hintText: 'Enter Username',
                        ),
                      ),
                      const SizedBox(height: 20),
                      // DEPARTMENT (READ-ONLY)
                      TextFormField(
                        controller: controller.departmentCtrl,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: 'Department',
                          prefixIcon: const Icon(Icons.apartment, color: Color(0xFF7C4DFF)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          hintText: 'Department',
                        ),
                      ),
                      const SizedBox(height: 20),
                      // POSITION (READ-ONLY)
                      TextFormField(
                        controller: controller.positionCtrl,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: 'Position',
                          prefixIcon: const Icon(Icons.work_outline, color: Color(0xFF7C4DFF)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          hintText: 'Position',
                        ),
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: Obx(() => ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: controller.isUpdating.value ? Colors.grey : primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            elevation: 0,
                          ),
                          onPressed: controller.isUpdating.value ? null : () async {
                            await controller.updateProfile();
                          },
                          child: controller.isUpdating.value 
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Saving...',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              )
                            : const Text(
                                'Update',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                        )),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showPhotoOptions() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Select Photo Source',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            
            // Gallery Option
            ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xFF7C4DFF)),
              title: const Text('Choose from Gallery'),
              subtitle: const Text('Select an existing photo'),
              onTap: () {
                Get.back();
                controller.pickImageFromGallery();
              },
            ),
            
            // Camera Option
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFF7C4DFF)),
              title: const Text('Take a Photo'),
              subtitle: const Text('Use camera to take new photo'),
              onTap: () {
                Get.back();
                controller.pickImageFromCamera();
              },
            ),
            
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
