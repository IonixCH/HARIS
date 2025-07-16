import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/auth_service.dart';
import '../../../data/models/user_model.dart';

class AuthController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  
  // Form controllers
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final dobController = TextEditingController();
  final phoneController = TextEditingController();
  
  // Database settings controllers
  final hostController = TextEditingController();
  final portController = TextEditingController();
  final databaseNameController = TextEditingController();
  
  // Form keys
  final loginFormKey = GlobalKey<FormState>();
  final registerFormKey = GlobalKey<FormState>();
  final databaseFormKey = GlobalKey<FormState>();
  
  // Observable variables
  final RxBool isLoginMode = true.obs;
  final RxBool obscurePassword = true.obs;
  final RxBool obscureConfirmPassword = true.obs;
  final RxString errorMessage = ''.obs;
  final RxBool rememberMe = false.obs;
  final RxBool showDatabaseSettings = false.obs;

  // Getters
  bool get isLoading => _authService.isLoading;
  bool get isLoggedIn => _authService.isLoggedIn;
  User? get currentUser => _authService.currentUser;

  @override
  void onInit() {
    super.onInit();
    // Check if user is already logged in after AuthService is initialized
    _checkInitialAuthState();
  }
  
  Future<void> _checkInitialAuthState() async {
    try {
      // Wait for AuthService to be initialized
      int retries = 0;
      const maxRetries = 50; // 5 seconds max wait
      const retryDelay = Duration(milliseconds: 100);
      
      while (!_authService.isInitialized && retries < maxRetries) {
        await Future.delayed(retryDelay);
        retries++;
      }
      
      print('🔍 AuthController: Checking initial auth state...');
      print('🔍 AuthService.isInitialized: ${_authService.isInitialized}');
      print('🔍 AuthService.isLoggedIn: ${_authService.isLoggedIn}');
      print('🔍 CurrentUser: ${_authService.currentUser?.name}');
      print('🔍 SessionToken: ${_authService.sessionToken.isNotEmpty ? "Present" : "Missing"}');
      
      // Simple check - only redirect if we have ALL required auth data
      if (_authService.isLoggedIn && 
          _authService.currentUser != null && 
          _authService.sessionToken.isNotEmpty &&
          _authService.currentUser!.id > 0) {
        
        print('✅ User fully authenticated, redirecting to home');
        // Use Future.delayed to ensure navigation happens after build
        Future.delayed(Duration(milliseconds: 100), () {
          try {
            Get.offAllNamed('/home');
          } catch (e) {
            print('Navigation error: $e');
          }
        });
      } else {
        print('ℹ️ User not authenticated, staying on auth page');
      }
    } catch (e) {
      print('❌ Error checking initial auth state: $e');
      // Stay on auth page if error
    }
  }

  @override
  void onClose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    confirmPasswordController.dispose();
    // Tambahan dispose
    dobController.dispose();
    phoneController.dispose();
    hostController.dispose();
    portController.dispose();
    databaseNameController.dispose();
    super.onClose();
  }

  // Toggle between login and register
  void toggleAuthMode() {
    isLoginMode.toggle();
    clearForm();
    errorMessage.value = '';
  }

  // Toggle password visibility
  void togglePasswordVisibility() {
    obscurePassword.toggle();
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.toggle();
  }

  // Toggle database settings visibility
  void toggleDatabaseSettings() {
    showDatabaseSettings.toggle();
  }

  // Save database settings
  void saveDatabaseSettings() {
    if (databaseFormKey.currentState!.validate()) {
      // Here you can save the database settings to local storage or send to server
      Get.snackbar(
        'Success',
        'Database settings saved successfully',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      showDatabaseSettings.value = false;
    }
  }

  // Clear form
  void clearForm() {
    usernameController.clear();
    emailController.clear();
    passwordController.clear();
    nameController.clear();
    confirmPasswordController.clear();
    dobController.clear();
    phoneController.clear();
    hostController.clear();
    portController.clear();
    databaseNameController.clear();
    errorMessage.value = '';
  }

  // Validate email
  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    if (!GetUtils.isEmail(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  // Validate username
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

  // Validate password
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  // Validate name
  String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  // Validate confirm password
  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }
  // Login
  Future<void> login() async {
    if (!loginFormKey.currentState!.validate()) return;
    
    errorMessage.value = '';
    
    try {
      print('🔐 Starting login process...');
      final response = await _authService.login(
        emailController.text.trim(),
        passwordController.text,
      );
      
      print('🔐 Login response: ${response.success} - ${response.message}');
      
      if (response.success) {
        print('✅ Login successful, user: ${response.data?.name}');
        
        // Use Future.delayed for safe navigation after login
        Future.delayed(Duration(milliseconds: 100), () {
          try {
            Get.offAllNamed('/home');
          } catch (e) {
            print('Login navigation error: $e');
            // Fallback navigation
            Future.delayed(Duration(milliseconds: 200), () {
              Get.offAllNamed('/home');
            });
          }
        });
      } else {
        print('❌ Login failed: ${response.message}');
        errorMessage.value = response.message;
        Get.snackbar(
          'Login Failed',
          response.message,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      errorMessage.value = 'An unexpected error occurred';
      // Remove extra snackbar - error is already shown via errorMessage
    }
  }

  // Register
  Future<void> register() async {
    if (!registerFormKey.currentState!.validate()) return;
    
    errorMessage.value = '';
    
    try {
      final response = await _authService.register(
        usernameController.text.trim(),
        nameController.text.trim(),
        emailController.text.trim(),
        passwordController.text,
        confirmPasswordController.text,
      );
      
      if (response.success) {
        
        // Navigate to home or dashboard
        Future.delayed(Duration(milliseconds: 100), () {
          try {
            Get.offAllNamed('/home');
          } catch (e) {
            print('Registration navigation error: $e');
          }
        });
      } else {
        errorMessage.value = response.message;
        Get.snackbar(
          'Registration Failed',
          response.message,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      errorMessage.value = 'An unexpected error occurred';
      // Remove extra snackbar - error is already shown via errorMessage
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
      print('Logout error: $e');
      // Still redirect to login even if logout fails
      Get.offAllNamed('/auth');
    }
  }

  void toggleRememberMe(bool? value) {
    if (value != null) rememberMe.value = value;
  }

  void forgotPassword() {
    Get.snackbar('Info', 'Fitur lupa password belum tersedia');
  }

  void loginWithGoogle() {
    Get.snackbar('Info', 'Login dengan Google belum tersedia');
  }

  void registerWithGoogle() {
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
      initialDate: DateTime.now().subtract(Duration(days: 365*18)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      dobController.text = '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
    }
  }
}
