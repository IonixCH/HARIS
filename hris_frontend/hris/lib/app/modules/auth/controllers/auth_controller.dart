import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/auth_service.dart';
import '../../../data/models/user_model.dart';

class AuthController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final dobController = TextEditingController();
  final phoneController = TextEditingController();

  final RxBool isLoginMode = true.obs;
  final RxBool obscurePassword = true.obs;
  final RxBool obscureConfirmPassword = true.obs;
  final RxString errorMessage = ''.obs;
  final RxBool rememberMe = false.obs;

  bool get isLoading => _authService.isLoading;
  bool get isLoggedIn => _authService.isLoggedIn;
  User? get currentUser => _authService.currentUser;

  @override
  void onInit() {
    super.onInit();
    _checkInitialAuthState();
  }

  Future<void> _checkInitialAuthState() async {
    try {
      int retries = 0;
      const maxRetries = 50;
      const retryDelay = Duration(milliseconds: 100);

      while (!_authService.isInitialized && retries < maxRetries) {
        await Future.delayed(retryDelay);
        retries++;
      }

      Get.log('🔍 AuthController: Checking initial auth state...');
      Get.log('🔍 AuthService.isInitialized: ${_authService.isInitialized}');
      Get.log('🔍 AuthService.isLoggedIn: ${_authService.isLoggedIn}');
      Get.log('🔍 CurrentUser: ${_authService.currentUser?.name}');
      Get.log(
        '🔍 SessionToken: ${_authService.sessionToken.isNotEmpty ? "Present" : "Missing"}',
      );

      if (_authService.isLoggedIn &&
          _authService.currentUser != null &&
          _authService.sessionToken.isNotEmpty &&
          _authService.currentUser!.id > 0) {
        Get.log('✅ User fully authenticated, redirecting to home');
        Future.delayed(Duration(milliseconds: 100), () {
          try {
            Get.offAllNamed('/home');
          } catch (e) {
            Get.log('Navigation error: $e');
          }
        });
      } else {
        Get.log('ℹ️ User not authenticated, staying on auth page');
      }
    } catch (e) {
      Get.log('❌ Error checking initial auth state: $e');
    }
  }

  @override
  void onClose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    confirmPasswordController.dispose();
    dobController.dispose();
    phoneController.dispose();
    super.onClose();
  }

  void toggleAuthMode() {
    isLoginMode.toggle();
    clearForm();
    errorMessage.value = '';
  }

  void togglePasswordVisibility() {
    obscurePassword.toggle();
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.toggle();
  }

  void clearForm() {
    usernameController.clear();
    emailController.clear();
    passwordController.clear();
    nameController.clear();
    confirmPasswordController.clear();
    dobController.clear();
    phoneController.clear();
    errorMessage.value = '';
  }

  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    if (!GetUtils.isEmail(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  String? validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return 'Username is required';
    }
    if (value.length < 3) {
      return 'Username must be at least 3 characters';
    }
    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(value)) {
      return 'Username can only contain letters, numbers, and underscores';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  Future<void> login() async {
    errorMessage.value = '';

    try {
      Get.log('🔐 Starting login process...');
      final response = await _authService.login(
        emailController.text.trim(),
        passwordController.text,
      );

      Get.log('🔐 Login response: ${response.success} - ${response.message}');

      if (response.success) {
        Get.log('✅ Login successful, user: ${response.data?.name}');

        // Use Future.delayed for safe navigation after login
        Future.delayed(Duration(milliseconds: 100), () {
          try {
            Get.offAllNamed('/home');
          } catch (e) {
            Get.log('Login navigation error: $e');
            // Fallback navigation
            Future.delayed(Duration(milliseconds: 200), () {
              Get.offAllNamed('/home');
            });
          }
        });
      } else {
        Get.log('❌ Login failed: ${response.message}');
        // Deteksi jika pesan error mengandung HTML atau response tidak sesuai JSON
        final msg = response.message;
        if (msg != null &&
            (msg.contains('<!DOCTYPE html>') ||
                msg.contains('<html') ||
                msg.contains('Server mengembalikan HTML'))) {
          errorMessage.value =
              'Login failed: Username or password is incorrect.';
          Get.snackbar(
            'Login Failed',
            'Login failed: Username or password is incorrect.',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: const Duration(seconds: 3),
          );
        } else {
          errorMessage.value =
              msg ?? 'Login failed: Username or password is incorrect.';
          Get.snackbar(
            'Login Failed',
            errorMessage.value,
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: const Duration(seconds: 3),
          );
        }
      }
    } catch (e) {
      errorMessage.value = 'Login gagal: Password salah atau Username Salah.';
      Get.snackbar(
        'Login Failed',
        errorMessage.value,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  // Register
  Future<void> register() async {
    errorMessage.value = '';

    // Tambahkan print di sini
    Get.log('Register phone: ${phoneController.text.trim()}');

    try {
      final response = await _authService.register(
        usernameController.text.trim(),
        nameController.text.trim(),
        emailController.text.trim(),
        passwordController.text,
        confirmPasswordController.text,
        phoneController.text.trim(),
      );

      if (response.success) {
        // Navigate to home or dashboard
        Future.delayed(Duration(milliseconds: 100), () {
          try {
            Get.offAllNamed('/home');
          } catch (e) {
            Get.log('Registration navigation error: $e');
          }
        });
      } else {
        // Deteksi jika pesan error mengandung HTML atau response tidak sesuai JSON
        final msg = response.message;
        if (msg != null &&
            (msg.contains('<!DOCTYPE html>') ||
                msg.contains('<html') ||
                msg.contains('Server mengembalikan HTML'))) {
          errorMessage.value = 'Please Fill all field';
          Get.snackbar(
            'Registration Failed',
            'Please Fill all field',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: const Duration(seconds: 3),
          );
        } else {
          errorMessage.value = msg ?? 'Please fill all field';
          Get.snackbar(
            'Registration Failed',
            errorMessage.value,
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: const Duration(seconds: 3),
          );
        }
      }
    } catch (e) {
      errorMessage.value = 'Please Fill all field';
      Get.snackbar(
        'Registration Failed',
        errorMessage.value,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _authService.logout();

      // Navigate to login
      Get.offAllNamed('/auth');
    } catch (e) {
      // Just log error, don't show snackbar during logout
      Get.log('Logout error: $e');
      // Still redirect to login even if logout fails
      Get.offAllNamed('/auth');
    }
  }

  void toggleRememberMe(bool? value) {
    if (value != null) rememberMe.value = value;
  }

  void forgotPassword() {
    // TODO: Implementasi reset password
    Get.snackbar('Info', 'Fitur lupa password belum tersedia');
  }

  void loginWithGoogle() {
    // TODO: Implementasi login Google
    Get.snackbar('Info', 'Login dengan Google belum tersedia');
  }

  void registerWithGoogle() {
    // TODO: Implementasi register Google
    Get.snackbar('Info', 'Register dengan Google belum tersedia');
  }

  // Validator untuk nomor telepon
  String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }
    if (!RegExp(r'^[0-9()+ -]{8,}$').hasMatch(value)) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  // Fungsi pickDate untuk date picker
  Future<void> pickDate(BuildContext context) async {
    FocusScope.of(context).unfocus();
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(Duration(days: 365 * 18)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      dobController.text =
          '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
    }
  }
}
