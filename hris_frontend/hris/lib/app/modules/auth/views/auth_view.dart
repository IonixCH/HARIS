import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../../../config/app_theme.dart';
import '../../../widgets/app_widgets.dart';
import '../../../widgets/simple_server_dialog.dart';
import '../../../widgets/connection_status_widget.dart';
import '../../../services/settings_service.dart';

class AuthView extends StatelessWidget {
  const AuthView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AuthController>();
    final loginFormKey = GlobalKey<FormState>();
    final registerFormKey = GlobalKey<FormState>();
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: AppTheme.primaryColor,
        child: Stack(
          children: [
            // Settings button in top right
            Positioned(
              top: 50,
              right: 20,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(25),
                  onTap: () => _showServerSettings(context),
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Icon(Icons.settings, color: Colors.white, size: 24),
                  ),
                ),
              ),
            ),

            // Server status indicator in top left
            Positioned(top: 50, left: 20, child: ConnectionStatusWidget()),

            // Main content
            Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(24.0),
                child: Obx(() {
                  if (controller.isLoginMode.value) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppCard(
                          padding: EdgeInsets.symmetric(
                            vertical: 32.0,
                            horizontal: 20.0,
                          ),
                          margin: EdgeInsets.zero,
                          elevation: 8,
                          child: Container(
                            constraints: const BoxConstraints(maxWidth: 400),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  margin: EdgeInsets.only(bottom: 24),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black12,
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Icon(
                                      Icons.shield_outlined,
                                      color: AppTheme.primaryColor,
                                      size: 36,
                                    ),
                                  ),
                                ),
                                // Judul di dalam card
                                Text(
                                  'Sign in to your\nAccount',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineLarge
                                      ?.copyWith(
                                        color: AppTheme.textPrimary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 12.0),
                                Text(
                                  'Enter your email and password to log in',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: AppTheme.textSecondary),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 32.0),
                                if (controller.errorMessage.value.isNotEmpty)
                                  Padding(
                                    padding: EdgeInsets.only(bottom: 16.0),
                                    child: AppErrorMessage(
                                      message: controller.errorMessage.value,
                                    ),
                                  ),
                                _buildLoginForm(loginFormKey),
                                SizedBox(height: 8.0),
                                Row(
                                  children: [
                                    Checkbox(
                                      value: controller.rememberMe.value,
                                      onChanged: controller.toggleRememberMe,
                                    ),
                                    Text('Remember me'),
                                    Spacer(),
                                    GestureDetector(
                                      onTap: controller.forgotPassword,
                                      child: Text(
                                        'Forgot Password',
                                        style: TextStyle(
                                          color: Colors.blue,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 16.0),
                                AppButton(
                                  text: 'Log in',
                                  onPressed: controller.login,
                                  isLoading: controller.isLoading,
                                  width: double.infinity,
                                  type: ButtonType.primary,
                                ),
                                SizedBox(height: 16.0),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "Don't have an account? ",
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: AppTheme.textSecondary,
                                          ),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        if (controller.isLoginMode.value)
                                          controller.toggleAuthMode();
                                      },
                                      child: Text(
                                        'Sign Up Here',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: AppTheme.primaryColor,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  } else {
                    // REGISTER MODE
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: AppCard(
                            padding: EdgeInsets.symmetric(
                              vertical: 32.0,
                              horizontal: 20.0,
                            ),
                            margin: EdgeInsets.zero,
                            elevation: 8,
                            child: Container(
                              constraints: const BoxConstraints(maxWidth: 400),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Logo di dalam card
                                  Container(
                                    width: 56,
                                    height: 56,
                                    margin: EdgeInsets.only(bottom: 24),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black12,
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: Icon(
                                        Icons.shield_outlined,
                                        color: AppTheme.primaryColor,
                                        size: 36,
                                      ),
                                    ),
                                  ),
                                  // Judul di dalam card
                                  Text(
                                    'Create an account',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(
                                          color: AppTheme.textPrimary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: 8.0),
                                  Text(
                                    'Fill the form below to create your account',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: AppTheme.textSecondary,
                                        ),
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: 24.0),
                                  _buildRegisterFormCustom(
                                    context,
                                    registerFormKey,
                                  ),
                                  SizedBox(height: 16.0),
                                  AppButton(
                                    text: 'Sign Up',
                                    onPressed: controller.register,
                                    isLoading: controller.isLoading,
                                    width: double.infinity,
                                    type: ButtonType.primary,
                                  ),
                                  SizedBox(height: 16.0),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Already have an account? ',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: AppTheme.textSecondary,
                                            ),
                                      ),
                                      GestureDetector(
                                        onTap: controller.toggleAuthMode,
                                        child: Text(
                                          'Log In',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                color: AppTheme.primaryColor,
                                                fontWeight: FontWeight.w600,
                                                decoration:
                                                    TextDecoration.underline,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }
                }),
              ),
            ),
          ], // Close Stack children
        ), // Close Stack
      ), // Close Scaffold body
    );
  }

  void _showServerSettings(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => SimpleServerDialog(),
    );

    // If settings were updated, the API service will automatically use new settings
    if (result == true) {
      Get.log(
        'Server settings updated to: ${Get.find<SettingsService>().baseUrl}',
      );
    }
  }

  Widget _buildLoginForm(GlobalKey<FormState> formKey) {
    final controller = Get.find<AuthController>();
    return Form(
      key: formKey,
      child: Column(
        children: [
          AppTextField(
            label: 'Username or Email',
            hint: 'Enter your username or email',
            controller: controller.emailController,
            prefixIcon: Icons.account_circle_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Username or email is required';
              }
              return null;
            },
          ),

          AppTextField(
            label: 'Password',
            hint: 'Enter your password',
            controller: controller.passwordController,
            prefixIcon: Icons.lock_outline,
            suffixIcon: controller.obscurePassword.value
                ? Icons.visibility_off
                : Icons.visibility,
            onSuffixTap: controller.togglePasswordVisibility,
            obscureText: controller.obscurePassword.value,
            validator: controller.validatePassword,
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterFormCustom(
    BuildContext context,
    GlobalKey<FormState> formKey,
  ) {
    final controller = Get.find<AuthController>();
    return Form(
      key: formKey,
      child: Column(
        children: [
          AppTextField(
            label: 'Full Name',
            hint: 'Enter your full name',
            controller: controller.nameController,
            prefixIcon: Icons.person_outline,
            validator: controller.validateName,
          ),
          AppTextField(
            label: 'Username',
            hint: 'Enter your Username',
            controller: controller.usernameController,
            prefixIcon: Icons.person_outline,
            validator: controller.validateUsername,
          ),
          SizedBox(height: 12.0),
          AppTextField(
            label: 'Email',
            hint: 'Enter your email',
            controller: controller.emailController,
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: controller.validateEmail,
          ),
          SizedBox(height: 12.0),
          AppTextField(
            label: 'Phone Number',
            hint: '(XXX) XXX-XXXX',
            controller: controller.phoneController,
            prefixIcon: Icons.flag,
            keyboardType: TextInputType.phone,
            validator: controller.validatePhone,
          ),
          SizedBox(height: 12.0),
          // Password Field
          AppTextField(
            label: 'Password',
            hint: 'Create a password',
            controller: controller.passwordController,
            prefixIcon: Icons.lock_outline,
            suffixIcon: controller.obscurePassword.value
                ? Icons.visibility_off
                : Icons.visibility,
            onSuffixTap: controller.togglePasswordVisibility,
            obscureText: controller.obscurePassword.value,
            validator: controller.validatePassword,
          ),
          SizedBox(height: 12.0),
          AppTextField(
            label: 'Confirm Password',
            hint: 'Confirm your password',
            controller: controller.confirmPasswordController,
            prefixIcon: Icons.lock_outline,
            suffixIcon: controller.obscurePassword.value
                ? Icons.visibility_off
                : Icons.visibility,
            onSuffixTap: controller.togglePasswordVisibility,
            obscureText: controller.obscurePassword.value,
            validator: controller.validateConfirmPassword,
          ),
        ],
      ),
    );
  }
}
