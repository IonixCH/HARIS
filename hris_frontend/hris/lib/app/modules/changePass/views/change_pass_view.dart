import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/change_pass_controller.dart';

class ChangePasswordView extends StatelessWidget {
  const ChangePasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ChangePassController>();
    final Color primary = const Color(0xFF4285F4);
    final formKey = GlobalKey<FormState>();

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
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Color(0xFF7C4DFF),
                            size: 20,
                          ),
                          onPressed: () => Get.back(),
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'Change Password',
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
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
                        const Text(
                          'Change Password Form',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Fill information to change your password',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        const SizedBox(height: 28),

                        // Current Password
                        Obx(
                          () => TextFormField(
                            controller: controller.currentPasswordController,
                            obscureText:
                                controller.obscureCurrentPassword.value,
                            validator: controller.validateCurrentPassword,
                            decoration: InputDecoration(
                              labelText: 'Current Password',
                              prefixIcon: const Icon(
                                Icons.lock_outline,
                                color: Color(0xFF7C4DFF),
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  controller.obscureCurrentPassword.value
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: Colors.purple[200],
                                ),
                                onPressed:
                                    controller.toggleCurrentPasswordVisibility,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              hintText: 'Enter current password',
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // New Password
                        Obx(
                          () => TextFormField(
                            controller: controller.newPasswordController,
                            obscureText: controller.obscureNewPassword.value,
                            validator: controller.validateNewPassword,
                            decoration: InputDecoration(
                              labelText: 'New Password',
                              prefixIcon: const Icon(
                                Icons.lock_outline,
                                color: Color(0xFF7C4DFF),
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  controller.obscureNewPassword.value
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: Colors.purple[200],
                                ),
                                onPressed:
                                    controller.toggleNewPasswordVisibility,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              hintText: 'Enter new password',
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Confirm New Password
                        Obx(
                          () => TextFormField(
                            controller: controller.confirmPasswordController,
                            obscureText:
                                controller.obscureConfirmPassword.value,
                            validator: controller.validateConfirmPassword,
                            decoration: InputDecoration(
                              labelText: 'Confirm New Password',
                              prefixIcon: const Icon(
                                Icons.lock_outline,
                                color: Color(0xFF7C4DFF),
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  controller.obscureConfirmPassword.value
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: Colors.purple[200],
                                ),
                                onPressed:
                                    controller.toggleConfirmPasswordVisibility,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              hintText: 'Confirm new password',
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Error Message
                        Obx(
                          () => controller.errorMessage.value.isNotEmpty
                              ? Container(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.red[100],
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.red[300]!),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.error,
                                        color: Colors.red[700],
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          controller.errorMessage.value,
                                          style: TextStyle(
                                            color: Colors.red[700],
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : const SizedBox(),
                        ),

                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: Obx(
                            () => ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                elevation: 0,
                              ),
                              onPressed: controller.isLoading.value
                                  ? null
                                  : () {
                                      if (formKey.currentState?.validate() ??
                                          false) {
                                        controller.changePassword();
                                      }
                                    },
                              child: controller.isLoading.value
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                      ),
                                    )
                                  : const Text(
                                      'Change Password',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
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
