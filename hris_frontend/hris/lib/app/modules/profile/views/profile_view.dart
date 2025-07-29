import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/profile_controller.dart';
import '../../../config/app_theme.dart';
import '../../../widgets/app_widgets.dart';
import '../../../routes/app_pages.dart';
import '../../../services/auth_service.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  static const purple = Color(0xFF7C4DFF);

  @override
  Widget build(BuildContext context) {
    // Refresh photo when view is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.onPageResumed();
    });
    
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Header gradasi ungu
          AppGradientBackground(
            colors: AppTheme.primaryGradient,
            child: SizedBox(
              height: 220,
              width: double.infinity,
            ),
          ),
          // Konten utama
          Positioned.fill(
            top: 140,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
            ),
          ),
          Column(
            children: [
              Container(
                height: 220,
                alignment: Alignment.topCenter,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      top: 40,
                      left: 0,
                      right: 0,
                      child: Row(
                        children: const [
                          Expanded(
                            child: Text(
                              'My Profile',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 100,
                      left: 0,
                      right: 0,
                      child: Obx(() {
                        final photo = controller.userPhoto.value;
                        if (photo != null) {
                          return IgnorePointer(
                            child: CircleAvatar(
                              radius: 60,
                              backgroundColor: Colors.grey[300],
                              child: Container(
                                padding: const EdgeInsets.all(8), 
                                child: ClipOval(
                                  child: Image.memory(
                                    photo,
                                    width: 104, // Reduced size for zoom out
                                    height: 104, // Reduced size for zoom out
                                    fit: BoxFit.cover,
                                    gaplessPlayback: true,
                                    excludeFromSemantics: true,
                                  ),
                                ),
                              ),
                            ),
                          );
                        } else {
                          return CircleAvatar(
                            radius: 60,
                            backgroundColor: Colors.grey[300],
                            child: const Icon(
                              Icons.person,
                              size: 80, 
                              color: Colors.white,
                            ),
                          );
                        }
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Obx(() => Text(
                    controller.userName.value,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  )),
              Obx(() => Text(
                    controller.userPosition.value,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 14,
                    ),
                  )),
            ],
          ),
          Positioned.fill(
            top: 270,
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    const Text(
                      'Contact',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F6FA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        children: [
                          Obx(() => ListTile(
                                leading:
                                    const Icon(Icons.email, color: purple),
                                title: Text(
                                  controller.userEmail.value,
                                  style: const TextStyle(
                                      fontSize: 16, color: Colors.black87),
                                ),
                                dense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 0),
                                visualDensity: VisualDensity.compact,
                              )),
                          Obx(() => ListTile(
                                leading:
                                    const Icon(Icons.phone, color: purple),
                                title: Text(
                                  controller.userPhone.value,
                                  style: const TextStyle(
                                      fontSize: 16, color: Colors.black87),
                                ),
                                dense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 0),
                                visualDensity: VisualDensity.compact,
                              )),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Account',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F6FA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          _accountMenu(
                            icon: Icons.person,
                            label: 'Personal Data',
                            onTap: () {
                              Get.toNamed(Routes.PERSONAL_DATA);
                            },
                          ),
                          _accountMenu(
                            icon: Icons.folder,
                            label: 'Resign',
                            onTap: () {
                              Get.toNamed(Routes.RESIGN);
                            },
                          ),
                          _accountMenu(
                            icon: Icons.lock,
                            label: 'Change Password',
                            onTap: () {
                              Get.toNamed(Routes.CHANGE_PASS);
                            },
                          ),
                          const Divider(
                              height: 0,
                              thickness: 1,
                              color: Color(0xFFE0E0E0)),
                          ListTile(
                            leading:
                                const Icon(Icons.logout, color: Colors.red),
                            title: const Text(
                              'Logout',
                              style: TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            onTap: () async {
                              final confirm = await Get.dialog<bool>(
                                AlertDialog(
                                  title: const Text('Logout'),
                                  content: const Text(
                                      'Are you sure you want to logout?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Get.back(result: false),
                                      child: const Text('Cancel'),
                                    ),
                                    ElevatedButton(
                                      onPressed: () => Get.back(result: true),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                        foregroundColor: Colors.white,
                                      ),
                                      child: const Text('Logout'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                try {
                                  final authService = Get.find<AuthService>();
                                  await authService.logout();
                                  Get.offAllNamed('/auth');
                                } catch (e) {
                                  Get.snackbar(
                                    'Error',
                                    'Logout failed: ${e.toString()}',
                                    backgroundColor: Colors.red,
                                    colorText: Colors.white,
                                  );
                                }
                              }
                            },
                            dense: true,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _accountMenu({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: purple),
      title: Text(
        label,
        style: const TextStyle(fontSize: 16, color: Colors.black87),
      ),
      trailing:
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: onTap,
      dense: true,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      visualDensity: VisualDensity.compact,
    );
  }
}
