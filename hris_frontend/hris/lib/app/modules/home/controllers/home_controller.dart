import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';
import 'dart:developer' as developer;
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:camera/camera.dart' as cam;
import 'dart:async';
import '../../../services/auth_service.dart';
import '../../../data/models/user_model.dart';
import '../../../data/providers/api_service.dart';
import '../../../utils/time_utils.dart';

class HomeController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final ApiService _apiService = Get.find<ApiService>();
  
  // Observable variables
  final RxString currentTime = ''.obs;
  final RxString currentDate = ''.obs;
  final RxBool isCheckedIn = false.obs;
  final RxString checkInTime = '--:--'.obs;
  final RxString checkOutTime = '--:--'.obs;
  final RxString workingHours = '00:00:00'.obs;
  final RxInt selectedBottomIndex = 0.obs;
  final RxString userName = 'User'.obs;
  final RxString userLocation = 'Office Location'.obs;
  final RxBool isLoading = false.obs;
  
  // Attendance data
  final RxInt presentDays = 0.obs;
  final RxInt absentDays = 0.obs;
  final RxInt lateDays = 0.obs;
  
  // GPS and Camera
  final RxDouble currentLatitude = 0.0.obs;
  final RxDouble currentLongitude = 0.0.obs;
  final RxString currentAddress = ''.obs;
  final RxBool isLocationLoading = false.obs;
  cam.CameraController? cameraController;
  final RxBool isCameraInitialized = false.obs;
  List<cam.CameraDescription> cameras = [];
  
  // Getters
  User? get currentUser => _authService.currentUser;

  String get currentMonthName {
    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'
    ];
    final now = DateTime.now();
    return months[now.month - 1];
  }

  bool get isCheckInEnabled {
    final now = DateTime.now().toUtc().add(const Duration(hours: 7)); // WIB
    final hour = now.hour;
    // Enable hanya jam 8 pagi sampai 23:59 WIB
    return hour >= 8 && hour < 17;
  }

  @override
  void onInit() {
    super.onInit();
    developer.log('HomeController onInit started', name: 'HomeController');
    
    // Initialize camera and GPS
    _initializeCamera();
    _getCurrentLocation();
    
    // Wait for AuthService to be initialized before checking auth status
    _waitForAuthAndInitialize();

    Timer.periodic(const Duration(minutes: 1), (_) => update());
  }

  @override
  void onReady() {
    super.onReady();
    developer.log('HomeController onReady - updating user data and refreshing', name: 'HomeController');
    
    // Use Future.delayed to ensure UI is ready
    Future.delayed(Duration(milliseconds: 100), () {
      // Update user data immediately
      updateUserData();
      
      // Refresh data when the home screen is ready (after a short delay)
      Future.delayed(Duration(milliseconds: 500), () {
        if (_authService.isLoggedIn) {
          refreshDashboard();
        }
      });
    });
  }
  
  Future<void> _waitForAuthAndInitialize() async {
    try {
      developer.log('Waiting for AuthService to be initialized...', name: 'HomeController');
      
      // Wait for AuthService to be initialized (with timeout)
      int retries = 0;
      const maxRetries = 50; // 5 seconds max wait
      const retryDelay = Duration(milliseconds: 100);
      
      while (!_authService.isInitialized && retries < maxRetries) {
        await Future.delayed(retryDelay);
        retries++;
      }
      
      if (!_authService.isInitialized) {
        developer.log('AuthService initialization timeout, proceeding anyway', name: 'HomeController');
      } else {
        developer.log('AuthService initialized successfully', name: 'HomeController');
      }
      
      await _checkAuthAndInitialize();
      
    } catch (e) {
      developer.log('Error waiting for auth initialization: $e', name: 'HomeController');
      // Fallback to direct check
      await _checkAuthAndInitialize();
    }
  }
  
  Future<void> _checkAuthAndInitialize() async {
    try {
      developer.log('🏠 HomeController Auth check:', name: 'HomeController');
      
      // Simple authentication check
      final isAuthenticated = _authService.isLoggedIn;
      final hasUser = _authService.currentUser != null;
      final hasSession = _authService.sessionToken.isNotEmpty;
      final hasValidUserId = _authService.currentUser?.id != null && _authService.currentUser!.id > 0;
      
      developer.log('   - isAuthenticated: $isAuthenticated', name: 'HomeController');
      developer.log('   - hasUser: $hasUser', name: 'HomeController');
      developer.log('   - hasSession: $hasSession', name: 'HomeController');
      developer.log('   - hasValidUserId: $hasValidUserId', name: 'HomeController');
      developer.log('   - currentUser: ${currentUser?.name}', name: 'HomeController');
      
      // Only redirect to auth if completely missing authentication
      if (!isAuthenticated || !hasUser || !hasSession || !hasValidUserId) {
        developer.log('❌ Authentication missing, will delay redirect to auth', name: 'HomeController');
        
        // Use SchedulerBinding to ensure navigation happens after current frame
        SchedulerBinding.instance.addPostFrameCallback((_) {
          Future.delayed(Duration(milliseconds: 200), () {
            if (Get.currentRoute == '/home') {
              try {
                Get.offAllNamed('/auth');
              } catch (e) {
                developer.log('Navigation error: $e', name: 'HomeController');
                // Fallback navigation attempt
                SchedulerBinding.instance.addPostFrameCallback((_) {
                  Get.offAllNamed('/auth');
                });
              }
            }
          });
        });
        return;
      }
      
      // User is authenticated, proceed with initialization
      developer.log('✅ User authenticated, initializing dashboard', name: 'HomeController');
      await _initializeDashboard();
      
    } catch (e) {
      developer.log('❌ Error in auth check: $e', name: 'HomeController');
      // On error, try to initialize anyway to prevent loops
      await _initializeDashboard();
    }
  }
  
  Future<void> _initializeDashboard() async {
    try {
      // Initialize user data
      _initializeUserData();
      _updateCurrentTime();
      
      // Start time updater
      _startTimeUpdater();
      
      // Load current attendance status immediately
      await _loadCurrentAttendanceStatus();
      
      // Load full dashboard data after a short delay
      Future.delayed(Duration(milliseconds: 300), () {
        _loadDashboardData();
      });
      
    } catch (e) {
      developer.log('Error during dashboard initialization: $e', name: 'HomeController');
    }
  }
  
  void _initializeUserData() {
    // Use the current user from AuthService with better fallback
    final currentUserName = currentUser?.name ?? 'User';
    
    userName.value = currentUserName;
    userLocation.value = 'Office Location';
    
    // Initialize with zero values for new accounts - let API data determine the values
    // Remove hardcoded fallback values that cause the 15/2/1 issue
    if (presentDays.value == 0 && absentDays.value == 0 && lateDays.value == 0) {
      // Keep values at 0 until API provides real data
      developer.log('Initializing with zero values for new account', name: 'HomeController');
    }
    
    // Initialize time display
    _updateCurrentTime();
    
    developer.log('Initialized user data. User: $currentUserName', name: 'HomeController');
  }

  Future<void> _loadDashboardData() async {
    if (isLoading.value) return; // Prevent multiple concurrent calls
    
    try {
      isLoading.value = true;
      
      // Check if we have valid session
      if (!_authService.isLoggedIn || _authService.sessionToken.isEmpty) {
        developer.log('No valid session found during dashboard load', name: 'HomeController');
        return;
      }

      final sessionToken = _authService.sessionToken;
      developer.log('Loading dashboard data with session: ${sessionToken.substring(0, 10)}...', name: 'HomeController');
      final response = await _apiService.getAttendanceDashboard(sessionToken);
      
      if (response.success && response.data != null) {
        final dashboard = response.data!;
        
        // Update user name from dashboard data OR keep the current user name from AuthService
        if (dashboard.userInfo.name.isNotEmpty) {
          userName.value = dashboard.userInfo.name;
        } else if (_authService.currentUser?.name != null && _authService.currentUser!.name.isNotEmpty) {
          userName.value = _authService.currentUser!.name;
        }
        
        userLocation.value = dashboard.userInfo.location.isNotEmpty 
            ? dashboard.userInfo.location 
            : 'Office Location';
        
        // Update current status
        isCheckedIn.value = dashboard.currentStatus.isCheckedIn;
        checkInTime.value = dashboard.currentStatus.checkInTime.isNotEmpty 
            ? dashboard.currentStatus.checkInTime 
            : '--:--';
        checkOutTime.value = dashboard.currentStatus.checkOutTime.isNotEmpty 
            ? dashboard.currentStatus.checkOutTime 
            : '--:--';
        workingHours.value = dashboard.currentStatus.workingHours.isNotEmpty 
            ? dashboard.currentStatus.workingHours 
            : '00:00:00';
        
        // Update monthly summary
        presentDays.value = dashboard.monthlySummary.presentDays;
        absentDays.value = dashboard.monthlySummary.absentDays;
        lateDays.value = dashboard.monthlySummary.lateDays;
        
        developer.log('Dashboard data loaded successfully. User: ${userName.value}', name: 'HomeController');
      } else {
        developer.log('Failed to load dashboard data: ${response.message}', name: 'HomeController');
        
        // For dashboard loading errors, don't logout unless it's clearly a session issue
        // Just set some default values and continue
        if (response.message.toLowerCase().contains('invalid session') || 
            response.message.toLowerCase().contains('session expired') ||
            response.message.toLowerCase().contains('session not found')) {
          developer.log('Session-related error detected, will redirect to login', name: 'HomeController');
          await _authService.logout();
          
          // Use SchedulerBinding for safe navigation
          SchedulerBinding.instance.addPostFrameCallback((_) {
            Future.delayed(Duration(milliseconds: 200), () {
              try {
                Get.offAllNamed('/auth');
              } catch (e) {
                developer.log('Navigation error: $e', name: 'HomeController');
              }
            });
          });
        } else {
          // For other errors, set default values but don't logout
          developer.log('Dashboard API error, using fallback data: ${response.message}', name: 'HomeController');
          
          // Set fallback user data
          if (_authService.currentUser?.name != null && _authService.currentUser!.name.isNotEmpty) {
            userName.value = _authService.currentUser!.name;
          } else {
            userName.value = 'User';
          }
          
          // Set reasonable default attendance data - removed hardcoded values
          // Let the actual API data determine the values
        }
      }
    } catch (e) {
      developer.log('Exception while loading dashboard data: $e', name: 'HomeController');
      
      // Set fallback data on exception
      if (_authService.currentUser?.name != null && _authService.currentUser!.name.isNotEmpty) {
        userName.value = _authService.currentUser!.name;
      } else {
        userName.value = 'User';
      }
      
      // Set default attendance data - removed hardcoded values
      // Let the actual API data determine the values
    } finally {
      isLoading.value = false;
    }
  }

  // Load current attendance status specifically
  Future<void> _loadCurrentAttendanceStatus() async {
    try {
      if (!_authService.isLoggedIn || _authService.sessionToken.isEmpty) {
        developer.log('No valid session for attendance status check', name: 'HomeController');
        return;
      }

      final sessionToken = _authService.sessionToken;
      developer.log('Loading current attendance status...', name: 'HomeController');
      
      // Try to get today's attendance status
      final response = await _apiService.getAttendanceDashboard(sessionToken);
      
      if (response.success && response.data != null) {
        final dashboard = response.data!;
        
        // Update only the attendance status with proper time formatting
        isCheckedIn.value = dashboard.currentStatus.isCheckedIn;
        
        // Format check-in time to WIB
        if (dashboard.currentStatus.checkInTime.isNotEmpty) {
          checkInTime.value = _formatTimeToWIB(dashboard.currentStatus.checkInTime);
        } else {
          checkInTime.value = '--:--';
        }
        
        // Format check-out time to WIB
        if (dashboard.currentStatus.checkOutTime.isNotEmpty) {
          checkOutTime.value = _formatTimeToWIB(dashboard.currentStatus.checkOutTime);
        } else {
          checkOutTime.value = '--:--';
        }
        
        workingHours.value = dashboard.currentStatus.workingHours.isNotEmpty 
            ? dashboard.currentStatus.workingHours 
            : '00:00:00';
        
        // Debug logging for dashboard working hours
        developer.log('Dashboard working hours received: ${dashboard.currentStatus.workingHours}', name: 'HomeController');
        developer.log('Working hours value set to: ${workingHours.value}', name: 'HomeController');
        
        developer.log('✅ Attendance status loaded: CheckedIn=${isCheckedIn.value}, CheckIn=${checkInTime.value}', name: 'HomeController');
      } else {
        developer.log('Failed to load attendance status: ${response.message}', name: 'HomeController');
      }
    } catch (e) {
      developer.log('Exception loading attendance status: $e', name: 'HomeController');
    }
  }

  void _updateCurrentTime() {
    final now = DateTime.now();
    currentTime.value = TimeUtils.formatTime12Hour(now);
    currentDate.value = TimeUtils.formatDate(now);
  }
  
  void _startTimeUpdater() {
    Future.delayed(const Duration(seconds: 1), () {
      if (!isClosed) {
        _updateCurrentTime();
        _startTimeUpdater();
      }
    });
  }

  Future<void> toggleCheckInOut() async {
    if (isLoading.value) return; // Prevent multiple concurrent calls
    
    try {
      isLoading.value = true;
      
      if (!_authService.isLoggedIn || _authService.sessionToken.isEmpty) {
        developer.log('No valid session found during check-in/out', name: 'HomeController');
        
        // Use SchedulerBinding for safe navigation
        SchedulerBinding.instance.addPostFrameCallback((_) {
          Future.delayed(Duration(milliseconds: 200), () {
            try {
              Get.offAllNamed('/auth');
            } catch (e) {
              developer.log('Navigation error: $e', name: 'HomeController');
            }
          });
        });
        return;
      }

      // Step 1: Get current location
      await _getCurrentLocation();
      if (currentLatitude.value == 0.0 || currentLongitude.value == 0.0) {
        developer.log('Location not available, using default office location', name: 'HomeController');
      }

      // Step 2: Take selfie photo
      final cameraImage = await _takeSelfie();
      if (cameraImage == null || cameraImage.isEmpty) {
        developer.log('Camera not available, using dummy image', name: 'HomeController');
        // Use dummy image instead of returning
      }

      final sessionToken = _authService.sessionToken;
      
      // Ensure we have camera image (use dummy if needed)
      final finalCameraImage = cameraImage ?? 'data:image/jpeg;base64,/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAYEBQYFBAYGBQYHBwYIChAKCgkJChQODwwQFxQYGBcUFhYaHSUfGhsjHBYWICwgIyYnKSopGR8tMC0oMCUoKSj/2wBDAQcHBwoIChMKChMoGhYaKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCj/wAARCAABAAEDASIAAhEBAxEB/8QAFQABAQAAAAAAAAAAAAAAAAAAAAv/xAAUEAEAAAAAAAAAAAAAAAAAAAAA/8QAFQEBAQAAAAAAAAAAAAAAAAAAAAX/xAAUEQEAAAAAAAAAAAAAAAAAAAAA/9oADAMBAAIRAxEAPwCdABmX/9k=';
      
      // Step 3: Send attendance request with GPS and camera data
      final response = await _apiService.toggleCheckInOutWithLocation(
        sessionToken: sessionToken,
        latitude: currentLatitude.value.toString(),
        longitude: currentLongitude.value.toString(),
        location: currentAddress.value,
        cameraImage: finalCameraImage,
        notes: 'Mobile attendance check-in/out',
      );
      
      if (response.success && response.data != null) {
        final result = response.data!;
        
        // Update UI based on the response
        isCheckedIn.value = result.isCheckedIn;
        
        if (result.action == 'check_in') {
          // Use backend time if available, otherwise use WIB formatted current time
          String checkInTimeFormatted;
          if (result.checkInTime?.isNotEmpty == true) {
            checkInTimeFormatted = result.checkInTime!;
            developer.log('Using backend time: $checkInTimeFormatted', name: 'HomeController');
          } else {
            // Format current time to WIB 12-hour format as fallback
            final now = DateTime.now();
            developer.log('System time: $now, timezone offset: ${now.timeZoneOffset.inHours}h', name: 'HomeController');
            
            final wibTime = now.add(Duration(hours: 7 - now.timeZoneOffset.inHours));
            final hour = wibTime.hour;
            final minute = wibTime.minute;
            final period = hour >= 12 ? 'PM' : 'AM';
            final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
            checkInTimeFormatted = '${hour12.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
            
            developer.log('Using fallback WIB time: $checkInTimeFormatted', name: 'HomeController');
          }
          
          checkInTime.value = checkInTimeFormatted;
          checkOutTime.value = '--:--'; // Clear check out time
          workingHours.value = '00:00:00'; // Reset working hours
          
          developer.log('Check-in successful at ${checkInTime.value}', name: 'HomeController');
          
          // Single success snackbar only
          Get.snackbar(
            'Check In Successful',
            'Checked in at ${checkInTime.value}',
            backgroundColor: Colors.green,
            colorText: Colors.white,
            duration: const Duration(seconds: 2),
          );
          
        } else {
          checkOutTime.value = result.checkOutTime?.isNotEmpty == true 
              ? result.checkOutTime! 
              : TimeUtils.formatTime12Hour(DateTime.now());
          workingHours.value = result.workingHours?.isNotEmpty == true 
              ? result.workingHours! 
              : '00:00:00';
          
          // Debug logging for check-out working hours
          developer.log('Check-out successful at ${checkOutTime.value}', name: 'HomeController');
          developer.log('Working hours received from toggle: ${result.workingHours}', name: 'HomeController');
          developer.log('Working hours value set to: ${workingHours.value}', name: 'HomeController');
          
          // Single success snackbar only
          Get.snackbar(
            'Check Out Successful',
            'Working hours: ${workingHours.value}',
            backgroundColor: Colors.orange,
            colorText: Colors.white,
            duration: const Duration(seconds: 2),
          );
        }
        
        // Force refresh dashboard data to get updated stats (silently)
        Future.delayed(Duration(milliseconds: 500), () {
          _loadDashboardData();
        });
        
      } else {
        developer.log('Check-in/out failed: ${response.message}', name: 'HomeController');
        Get.snackbar(
          'Error', 
          response.message,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      developer.log('Exception during check-in/out: $e', name: 'HomeController');
      Get.snackbar(
        'Network Error', 
        'Failed to process. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Refresh dashboard data
  Future<void> refreshDashboard() async {
    developer.log('Refreshing dashboard data...', name: 'HomeController');
    
    // Update user data first from current AuthService state
    _initializeUserData();
    
    // Load current attendance status immediately
    await _loadCurrentAttendanceStatus();
    
    // Then load fresh dashboard data
    await _loadDashboardData();
  }

  // Force update user data - can be called when returning to home screen
  void updateUserData() {
    if (_authService.currentUser?.name != null && _authService.currentUser!.name.isNotEmpty) {
      userName.value = _authService.currentUser!.name;
      developer.log('Updated user name to: ${userName.value}', name: 'HomeController');
    }
  }

  // Bottom navigation
  void onBottomNavTap(int index) {
    selectedBottomIndex.value = index;
    // Optional: refresh data only when kembali ke Home
    if (index == 0) {
      developer.log('Returning to home, refreshing data...', name: 'HomeController');
      updateUserData();
      Future.delayed(Duration(milliseconds: 200), () {
        if (_authService.isLoggedIn) {
          refreshDashboard();
        }
      });
    }
  }

  void goToAttendanceTab() {
    selectedBottomIndex.value = 1; // 0: Home, 1: Attendance, dst
  }

  // Request actions
  void onRequestTap() {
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
              'Request Options',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            _buildRequestOption(
              icon: Icons.sick,
              title: 'Leave Request',
              subtitle: 'Request time off',
              onTap: () => Get.toNamed("/leave"),
            ),
            _buildRequestOption(
              icon: Icons.access_time,
              title: 'Overtime Request',
              subtitle: 'Request overtime work',
              onTap: () => Get.toNamed("/overtime"),
            ),
           /* UNTUK ATTENDANCE CORRECTION 
           _buildRequestOption(
              icon: Icons.error_outline,
              title: 'Correction Request',
              subtitle: 'Request attendance correction',
              onTap: () {
                Get.back();
                Get.toNamed('/correction');
              },
            ),*/
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: const Color.fromRGBO(102, 126, 234, 1).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: const Color(0xFF667eea)),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: onTap,
    );
  }

  // Logout
  Future<void> logout() async {
    try {
      developer.log('Logout initiated', name: 'HomeController');
      await _authService.logout();
      developer.log('Logout successful', name: 'HomeController');
      
      // Use SchedulerBinding for safe logout navigation
      SchedulerBinding.instance.addPostFrameCallback((_) {
        Future.delayed(Duration(milliseconds: 200), () {
          try {
            Get.offAllNamed('/auth');
          } catch (e) {
            developer.log('Logout navigation error: $e', name: 'HomeController');
            // Fallback navigation
            SchedulerBinding.instance.addPostFrameCallback((_) {
              Get.offAllNamed('/auth');
            });
          }
        });
      });
    } catch (e) {
      developer.log('Logout failed: $e', name: 'HomeController');
      Get.snackbar(
        'Logout Error',
        'Failed to logout properly. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  void onClose() {
    developer.log('HomeController disposing', name: 'HomeController');
    // Dispose camera controller
    cameraController?.dispose();
    super.onClose();
  }

  // GPS Location Methods
  Future<void> _getCurrentLocation() async {
    try {
      isLocationLoading.value = true;
      
      // Special handling for web
      if (kIsWeb) {
        try {
          // For web, use simplified approach
          developer.log('Getting location on web platform', name: 'HomeController');
          
          Position position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 15),
          );
          
          currentLatitude.value = position.latitude;
          currentLongitude.value = position.longitude;
          currentAddress.value = '${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';
          
          developer.log('Web location updated: ${position.latitude}, ${position.longitude}', name: 'HomeController');
          return;
        } catch (webError) {
          developer.log('Web location error: $webError', name: 'HomeController');
          // Fallback to default office location for web testing
          currentLatitude.value = -6.969182;
          currentLongitude.value = 107.629251;
          currentAddress.value = 'Office Location (Default)';
          developer.log('Using default office location for web', name: 'HomeController');
          return;
        }
      }
      
      // Mobile handling
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          developer.log('Location permission denied', name: 'HomeController');
          // Use default location as fallback
          currentLatitude.value = -6.969182;
          currentLongitude.value = 107.629251;
          currentAddress.value = 'Office Location (Permission Denied)';
          Get.snackbar('Permission Required', 'Using default location. Please enable location permission for accurate attendance.');
          return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        developer.log('Location permission denied forever', name: 'HomeController');
        // Use default location as fallback
        currentLatitude.value = -6.969182;
        currentLongitude.value = 107.629251;
        currentAddress.value = 'Office Location (Permission Denied Forever)';
        Get.snackbar('Permission Required', 'Using default location. Please enable location permission in settings for accurate attendance.');
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
        timeLimit: Duration(seconds: 10),
      );
      
      currentLatitude.value = position.latitude;
      currentLongitude.value = position.longitude;
      currentAddress.value = '${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';
      
      developer.log('Mobile location updated: ${position.latitude}, ${position.longitude}', name: 'HomeController');
      
    } catch (e) {
      developer.log('Error getting location: $e', name: 'HomeController');
      // Fallback to default office location
      currentLatitude.value = -6.969182;
      currentLongitude.value = 107.629251;
      currentAddress.value = 'Office Location (Error Fallback)';
      Get.snackbar('Location Error', 'Using default location. GPS may not be available.');
    } finally {
      isLocationLoading.value = false;
    }
  }

  // Camera Methods
  Future<void> _initializeCamera() async {
    try {
      // Skip camera initialization on web for now
      if (kIsWeb) {
        developer.log('Camera initialization skipped on web platform', name: 'HomeController');
        isCameraInitialized.value = true; // Mark as initialized to avoid errors
        return;
      }
      
      // Get available cameras
      cameras = await cam.availableCameras();
      
      if (cameras.isEmpty) {
        developer.log('No cameras available', name: 'HomeController');
        return;
      }

      // Initialize camera controller with front camera for selfie
      final frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == cam.CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      
      cameraController = cam.CameraController(
        frontCamera,
        cam.ResolutionPreset.medium,
        enableAudio: false,
      );

      await cameraController!.initialize();
      isCameraInitialized.value = true;
      
      developer.log('Camera initialized successfully', name: 'HomeController');
    } catch (e) {
      developer.log('Error initializing camera: $e', name: 'HomeController');
      // Mark as initialized to avoid errors
      isCameraInitialized.value = true;
    }
  }

  Future<String?> _takeSelfie() async {
    try {
      // For web, return a dummy image
      if (kIsWeb) {
        developer.log('Using dummy selfie for web platform', name: 'HomeController');
        // Return a minimal base64 encoded 1x1 pixel image
        return 'data:image/jpeg;base64,/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAYEBQYFBAYGBQYHBwYIChAKCgkJChQODwwQFxQYGBcUFhYaHSUfGhsjHBYWICwgIyYnKSopGR8tMC0oMCUoKSj/2wBDAQcHBwoIChMKChMoGhYaKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCj/wAARCAABAAEDASIAAhEBAxEB/8QAFQABAQAAAAAAAAAAAAAAAAAAAAv/xAAUEAEAAAAAAAAAAAAAAAAAAAAA/8QAFQEBAQAAAAAAAAAAAAAAAAAAAAX/xAAUEQEAAAAAAAAAAAAAAAAAAAAA/9oADAMBAAIRAxEAPwCdABmX/9k=';
      }
      
      if (cameraController == null || !cameraController!.value.isInitialized) {
        await _initializeCamera();
        if (cameraController == null || !cameraController!.value.isInitialized) {
          developer.log('Camera not available, using dummy image', name: 'HomeController');
          // Return dummy image as fallback
          return 'data:image/jpeg;base64,/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAYEBQYFBAYGBQYHBwYIChAKCgkJChQODwwQFxQYGBcUFhYaHSUfGhsjHBYWICwgIyYnKSopGR8tMC0oMCUoKSj/2wBDAQcHBwoIChMKChMoGhYaKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCj/wAARCAABAAEDASIAAhEBAxEB/8QAFQABAQAAAAAAAAAAAAAAAAAAAAv/xAAUEAEAAAAAAAAAAAAAAAAAAAAA/8QAFQEBAQAAAAAAAAAAAAAAAAAAAAX/xAAUEQEAAAAAAAAAAAAAAAAAAAAA/9oADAMBAAIRAxEAPwCdABmX/9k=';
        }
      }

      final image = await cameraController!.takePicture();
      final bytes = await image.readAsBytes();
      final base64Image = base64Encode(bytes);
      
      developer.log('Selfie captured successfully', name: 'HomeController');
      return base64Image;
      
    } catch (e) {
      developer.log('Error taking selfie: $e', name: 'HomeController');
      // Return dummy image as fallback
      return 'data:image/jpeg;base64,/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAYEBQYFBAYGBQYHBwYIChAKCgkJChQODwwQFxQYGBcUFhYaHSUfGhsjHBYWICwgIyYnKSopGR8tMC0oMCUoKSj/2wBDAQcHBwoIChMKChMoGhYaKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCj/wAARCAABAAEDASIAAhEBAxEB/8QAFQABAQAAAAAAAAAAAAAAAAAAAAv/xAAUEAEAAAAAAAAAAAAAAAAAAAAA/8QAFQEBAQAAAAAAAAAAAAAAAAAAAAX/xAAUEQEAAAAAAAAAAAAAAAAAAAAA/9oADAMBAAIRAxEAPwCdABmX/9k=';
    }
  }
  
  // Method to update check-in status (called from external controllers like camera)
  void updateCheckInStatus({
    required bool isCheckedInStatus,
    required String checkInTimeValue,
    String? checkOutTimeValue,
    String? workingHoursValue,
  }) {
    isCheckedIn.value = isCheckedInStatus;
    checkInTime.value = checkInTimeValue;
    checkOutTime.value = checkOutTimeValue ?? '--:--';
    workingHours.value = workingHoursValue ?? '00:00:00';
    
    developer.log('✅ Check-in status updated externally: CheckedIn=${isCheckedIn.value}, CheckIn=${checkInTime.value}', name: 'HomeController');
    
    // Force UI update
    update();
  }

  // Format time to WIB (UTC+7) 12-hour format
  String _formatTimeToWIB(String? timeString) {
    if (timeString == null || timeString.isEmpty) {
      return '--:--';
    }
    
    // If the time is already in the correct format (contains AM/PM), return it as is
    if (timeString.contains('AM') || timeString.contains('PM')) {
      developer.log('Time already formatted: $timeString', name: 'HomeController');
      return timeString;
    }
    
    // If it's in 24-hour format, convert to 12-hour format
    if (timeString.contains(':') && !timeString.contains('AM') && !timeString.contains('PM')) {
      try {
        final parts = timeString.split(':');
        if (parts.length >= 2) {
          final hour = int.parse(parts[0]);
          final minute = int.parse(parts[1]);
          final period = hour >= 12 ? 'PM' : 'AM';
          final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
          
          final formatted = '${hour12.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
          developer.log('Converted 24h to 12h: $timeString -> $formatted', name: 'HomeController');
          return formatted;
        }
      } catch (e) {
        developer.log('Error parsing 24h time: $e', name: 'HomeController');
      }
    }
    
    // Try to parse as ISO datetime
    try {
      final parsedTime = DateTime.parse(timeString);
      final wibTime = parsedTime.add(Duration(hours: 7 - parsedTime.timeZoneOffset.inHours));
      
      final hour = wibTime.hour;
      final minute = wibTime.minute;
      final period = hour >= 12 ? 'PM' : 'AM';
      final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
      
      final formatted = '${hour12.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
      developer.log('Converted ISO to WIB: $timeString -> $formatted', name: 'HomeController');
      return formatted;
    } catch (e) {
      developer.log('Error parsing ISO time: $e', name: 'HomeController');
      return timeString; // Return original if all parsing fails
    }
  }
}
