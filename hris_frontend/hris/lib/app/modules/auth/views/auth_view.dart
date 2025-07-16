import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../../../config/app_theme.dart';
import '../../../widgets/app_widgets.dart';

class AuthView extends GetView<AuthController> {
  const AuthView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: AppTheme.primaryColor,
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24.0),
            child: Obx(() {
              if (controller.isLoginMode.value) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // HAPUS: Logo, judul, subjudul di luar card
                    // Card putih berisi header dan form
                    AppCard(
                      padding: EdgeInsets.symmetric(vertical: 32.0, horizontal: 20.0),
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
                                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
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
                              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 12.0),
                            Text(
                              'Enter your email and password to log in',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppTheme.textSecondary,
                              ),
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
                            _buildLoginForm(),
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
                                  child: Text('Forgot Password', style: TextStyle(color: Colors.blue, fontSize: 13)),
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
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    if (controller.isLoginMode.value) controller.toggleAuthMode();
                                  },
                                  child: Text(
                                    'Sign Up Here',
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: AppTheme.primaryColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16.0),
                            AppButton(
                              text: 'Database Settings',
                              onPressed: controller.toggleDatabaseSettings,
                              width: double.infinity,
                              type: ButtonType.secondary,
                            ),
                            if (controller.showDatabaseSettings.value)
                              Container(
                                margin: EdgeInsets.only(top: 16.0),
                                child: _buildDatabaseSettingsForm(),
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
                        padding: EdgeInsets.symmetric(vertical: 32.0, horizontal: 20.0),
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
                                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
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
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  color: AppTheme.textPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 8.0),
                              Text(
                                'Fill the form below to create your account',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppTheme.textSecondary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 24.0),
                              _buildRegisterFormCustom(context),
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
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: controller.toggleAuthMode,
                                    child: Text(
                                      'Log In',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: AppTheme.primaryColor,
                                        fontWeight: FontWeight.w600,
                                        decoration: TextDecoration.underline,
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
      ),
    );
  }

  Widget _buildLoginForm() {
    return Form(
      key: controller.loginFormKey,
      child: Column(
        children: [
          // Email/Username Field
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
          
          // Password Field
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

  Widget _buildRegisterFormCustom(BuildContext context) {
    return Form(
      key: controller.registerFormKey,
      child: Column(
        children: [
          // Name Field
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

  Widget _buildDatabaseSettingsForm() {
    return Form(
      key: controller.databaseFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Database Configuration',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          SizedBox(height: 16.0),
          AppTextField(
            label: 'Host Name',
            hint: 'Enter database host',
            controller: controller.hostController,
            prefixIcon: Icons.dns,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Host name is required';
              }
              return null;
            },
          ),
          SizedBox(height: 12.0),
          AppTextField(
            label: 'Port',
            hint: 'Enter port number',
            controller: controller.portController,
            prefixIcon: Icons.settings_ethernet,
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Port is required';
              }
              if (int.tryParse(value) == null) {
                return 'Please enter a valid port number';
              }
              return null;
            },
          ),
          SizedBox(height: 12.0),
          AppTextField(
            label: 'Database Name',
            hint: 'Enter database name',
            controller: controller.databaseNameController,
            prefixIcon: Icons.storage,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Database name is required';
              }
              return null;
            },
          ),
          SizedBox(height: 16.0),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: 'Cancel',
                  onPressed: () => controller.showDatabaseSettings.value = false,
                  type: ButtonType.secondary,
                ),
              ),
              SizedBox(width: 12.0),
              Expanded(
                child: AppButton(
                  text: 'Save',
                  onPressed: controller.saveDatabaseSettings,
                  type: ButtonType.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
