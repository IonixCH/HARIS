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
                              onTap: controller.pickImage,
                              child: Obx(() {
                                final photo = controller.photoBytes.value;
                                if (photo != null) {
                                  return ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.memory(
                                      photo,
                                      width: 140,
                                      height: 140,
                                      fit: BoxFit.cover,
                                    ),
                                  );
                                } else {
                                  return Container(
                                    width: 140,
                                    height: 140,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE9E9E9),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.photo_camera_outlined,
                                      size: 40,
                                      color: Colors.grey,
                                    ),
                                  );
                                }
                              }),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Upload Photo',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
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
                      // DATE OF BIRTH
                      Obx(() {
                        final d = controller.dob.value;
                        final display = d == null ? '' : controller.formatDate(d);
                        return TextFormField(
                          readOnly: true,
                          controller: TextEditingController(text: display),
                          onTap: () => controller.pickDate(context),
                          decoration: InputDecoration(
                            labelText: 'Date of Birth',
                            prefixIcon: const Icon(Icons.calendar_today_outlined, color: Color(0xFF7C4DFF)),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            hintText: '',
                          ),
                        );
                      }),
                      const SizedBox(height: 16),
                      // POSITION
                      Obx(
                        () => DropdownButtonFormField<String>(
                          value: controller.selectedPos.value,
                          icon: const Icon(Icons.expand_more),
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
                          ),
                          items: controller.positions
                              .map(
                                (pos) => DropdownMenuItem(
                                  value: pos,
                                  child: Text(pos),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) controller.selectedPos.value = val;
                          },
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
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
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
}
