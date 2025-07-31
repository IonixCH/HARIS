import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../data/providers/api_service.dart';
import '../../../services/auth_service.dart';
import '../../home/controllers/home_controller.dart';

class SelfieDetailsController extends GetxController {
  final RxString imagePath = ''.obs;
  final RxString photoStatus = 'Not Valid!'.obs;
  final RxString currentTime = '08:00'.obs;
  final RxString address = 'Jl Sukapura'.obs;
  final RxString latitude = '-6.969182429129492'.obs;
  final RxString longitude = '107.629250913449445'.obs;

  @override
  void onInit() {
    super.onInit();
    // Get image path from arguments
    final args = Get.arguments;
    Get.log('SelfieDetailsController onInit - Arguments: $args'); // Debug

    if (args != null) {
      if (args['imagePath'] != null) {
        imagePath.value = args['imagePath'];
        Get.log(
          'SelfieDetailsController - Image path received, length: ${imagePath.value.length}',
        ); // Debug
      }
      if (args['latitude'] != null) {
        latitude.value = args['latitude'];
        Get.log(
          'SelfieDetailsController - Latitude: ${latitude.value}',
        ); // Debug
      }
      if (args['longitude'] != null) {
        longitude.value = args['longitude'];
        Get.log(
          'SelfieDetailsController - Longitude: ${longitude.value}',
        ); // Debug
      }
      if (args['address'] != null) {
        address.value = args['address'];
        Get.log('SelfieDetailsController - Address: ${address.value}'); // Debug
      }
    }

    // Set current time first
    getCurrentTime();

    // Validate photo after getting all data
    validatePhoto();

    // Force update to ensure UI refreshes
    ever(imagePath, (value) {
      Get.log(
        'SelfieDetailsController - imagePath changed: ${value.length} chars',
      ); // Debug
      validatePhoto();
    });
  }

  void validatePhoto() {
    Get.log('SelfieDetailsController - Validating photo...'); // Debug
    Get.log(
      'SelfieDetailsController - imagePath.value length: ${imagePath.value.length}',
    ); // Debug
    Get.log(
      'SelfieDetailsController - imagePath.value preview: ${imagePath.value.length > 100 ? imagePath.value.substring(0, 100) + '...' : imagePath.value}',
    ); // Debug

    // Check if we have valid base64 image data
    if (imagePath.value.isNotEmpty && imagePath.value.length > 100) {
      // Additional validation - check if it looks like base64
      try {
        if (imagePath.value.contains('data:') ||
            imagePath.value.length > 1000) {
          // Looks like valid image data
          photoStatus.value = 'Valid';
          Get.log(
            'SelfieDetailsController - Photo status set to: Valid ✓',
          ); // Debug
        } else {
          photoStatus.value = 'Not Valid!';
          Get.log(
            'SelfieDetailsController - Photo status set to: Not Valid! (format issue)',
          ); // Debug
        }
      } catch (e) {
        photoStatus.value = 'Not Valid!';
        Get.log(
          'SelfieDetailsController - Photo status set to: Not Valid! (error: $e)',
        ); // Debug
      }
    } else {
      photoStatus.value = 'Not Valid!';
      Get.log(
        'SelfieDetailsController - Photo status set to: Not Valid! (empty or too short)',
      ); // Debug
    }

    // Force UI update
    update();
    Get.log(
      'SelfieDetailsController - Final photo status: ${photoStatus.value}',
    ); // Debug
  }

  void retakePhoto() {
    Get.back(); // Go back to camera
  }

  Future<void> checkIn() async {
    Get.log('SelfieDetailsController - Starting check-in process...'); // Debug

    // Ambil session dari AuthService
    final authService = Get.find<AuthService>();
    final apiService = Get.find<ApiService>();
    final sessionToken = authService.sessionToken;

    if (sessionToken.isEmpty) {
      Get.snackbar(
        'Check-in Failed',
        'Session tidak valid',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    Get.log('SelfieDetailsController - Check-in data:'); // Debug
    Get.log('  - Latitude: ${latitude.value}'); // Debug
    Get.log('  - Longitude: ${longitude.value}'); // Debug
    Get.log('  - Address: ${address.value}'); // Debug
    Get.log('  - Image length: ${imagePath.value.length}'); // Debug

    // Kirim request ke backend dengan image data
    final response = await apiService.toggleCheckInOutWithLocation(
      sessionToken: sessionToken,
      latitude: latitude.value,
      longitude: longitude.value,
      location: address.value,
      cameraImage: imagePath.value, // This contains the base64 image
      notes: 'Check-in via Face recognition',
    );

    Get.log(
      'SelfieDetailsController - API response: ${response.success}',
    ); // Debug
    Get.log(
      'SelfieDetailsController - API message: ${response.message}',
    ); // Debug
    if (response.data != null) {
      Get.log('SelfieDetailsController - API data: ${response.data}'); // Debug
      Get.log(
        'SelfieDetailsController - Raw checkInTime from backend: "${response.data!.checkInTime}"',
      ); // Debug
    }

    if (response.success && response.data != null) {
      final result = response.data!;

      // Format the check-in time to ensure it's in WIB
      final formattedCheckInTime = formatTimeToWIB(result.checkInTime);
      Get.log(
        'SelfieDetailsController - Final formatted time: $formattedCheckInTime',
      ); // Debug

      // Update home controller status
      try {
        final homeController = Get.find<HomeController>();
        homeController.updateCheckInStatus(
          isCheckedInStatus: result.isCheckedIn,
          checkInTimeValue:
              formattedCheckInTime, // Use properly formatted WIB time
          checkOutTimeValue: '--:--',
          workingHoursValue: '00:00:00',
        );
        Get.log(
          'SelfieDetailsController - Updated home controller with check-in time: $formattedCheckInTime',
        ); // Debug
      } catch (e) {
        Get.log(
          'SelfieDetailsController - Home controller not found: $e',
        ); // Debug
      }

      Get.snackbar(
        'Check-in Successful',
        'Welcome! You have been checked in at $formattedCheckInTime',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        icon: const Icon(Icons.check_circle, color: Colors.white),
        duration: const Duration(seconds: 3),
      );
      Get.offAllNamed('/home');
    } else {
      Get.snackbar(
        'Check-in Failed',
        response.message,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void getCurrentTime() {
    // Get current time and convert to WIB (UTC+7)
    final now = DateTime.now();

    // Log current system time for debugging
    Get.log('SelfieDetailsController - System time: $now');
    Get.log(
      'SelfieDetailsController - System timezone offset hours: ${now.timeZoneOffset.inHours}',
    );

    // Calculate WIB time (UTC+7)
    // WIB is UTC+7, so if system is in UTC (0), add 7 hours
    // If system is in different timezone, adjust accordingly
    final wibTime = now.add(Duration(hours: 7 - now.timeZoneOffset.inHours));

    Get.log('SelfieDetailsController - Calculated WIB time: $wibTime');

    // Format time as HH:MM in 12-hour format with AM/PM
    final hour = wibTime.hour;
    final minute = wibTime.minute;
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

    currentTime.value =
        '${hour12.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';

    Get.log(
      'SelfieDetailsController - Current time set to: ${currentTime.value} (WIB)',
    ); // Debug
  }

  String formatTimeToWIB(String? timeString) {
    if (timeString == null || timeString.isEmpty) {
      return getCurrentTimeFormatted();
    }

    // If the time is already in the correct format (contains AM/PM), return it as is
    // Backend should already send this in WIB format
    if (timeString.contains('AM') || timeString.contains('PM')) {
      Get.log(
        'SelfieDetailsController - Time already formatted: $timeString',
      ); // Debug
      return timeString;
    }

    // If it's in 24-hour format, convert to 12-hour format
    if (timeString.contains(':') &&
        !timeString.contains('AM') &&
        !timeString.contains('PM')) {
      try {
        final parts = timeString.split(':');
        if (parts.length >= 2) {
          final hour = int.parse(parts[0]);
          final minute = int.parse(parts[1]);
          final period = hour >= 12 ? 'PM' : 'AM';
          final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

          final formatted =
              '${hour12.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
          Get.log(
            'SelfieDetailsController - Converted 24h to 12h: $timeString -> $formatted',
          ); // Debug
          return formatted;
        }
      } catch (e) {
        Get.log('SelfieDetailsController - Error parsing 24h time: $e');
      }
    }

    // If it's an ISO datetime string, parse and format it
    try {
      final parsedTime = DateTime.parse(timeString);
      // Convert to WIB if needed
      final wibTime = parsedTime.add(
        Duration(hours: 7 - parsedTime.timeZoneOffset.inHours),
      );

      final hour = wibTime.hour;
      final minute = wibTime.minute;
      final period = hour >= 12 ? 'PM' : 'AM';
      final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

      final formatted =
          '${hour12.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
      Get.log(
        'SelfieDetailsController - Converted ISO to WIB: $timeString -> $formatted',
      ); // Debug
      return formatted;
    } catch (e) {
      Get.log('SelfieDetailsController - Error parsing ISO time: $e');
      return getCurrentTimeFormatted();
    }
  }

  String getCurrentTimeFormatted() {
    // Get current time and convert to WIB (UTC+7)
    final now = DateTime.now();

    // Log current system time and timezone
    Get.log('SelfieDetailsController - System time: $now');
    Get.log(
      'SelfieDetailsController - System timezone offset: ${now.timeZoneOffset}',
    );

    // Calculate WIB time (UTC+7)
    // If system is already in WIB, this should be no change
    // If system is in UTC, this adds 7 hours
    final wibTime = now.add(Duration(hours: 7 - now.timeZoneOffset.inHours));

    Get.log('SelfieDetailsController - Calculated WIB time: $wibTime');

    final hour = wibTime.hour;
    final minute = wibTime.minute;
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

    final formatted =
        '${hour12.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';

    Get.log('SelfieDetailsController - Formatted WIB time: $formatted');

    return formatted;
  }

  void getCurrentLocation() {
    address.value = 'Jl Sukapura';
    latitude.value = '-6.969182429129492';
    longitude.value = '107.629250913449445';
  }
}
