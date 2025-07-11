import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dart:developer' as developer;
import '../../../data/providers/api_service.dart';
import '../../../services/auth_service.dart';

class GpsController extends GetxController {
  // Lokasi kantor - akan diload dari Odoo saat init
  var officeLatLng = const LatLng(-6.969182, 107.629251).obs; // Will be updated from Odoo
  
  // Observable variables
  var currentLocation = const LatLng(-6.969182, 107.629251).obs;
  var currentAddress = 'Getting location...'.obs;
  var isLocationLoading = false.obs;
  var isInRange = false.obs;
  var distanceFromOffice = 0.0.obs;
  var isOfficeLocationLoading = false.obs;
  
  // Services
  final ApiService _apiService = Get.find<ApiService>();
  final AuthService _authService = Get.find<AuthService>();

  @override
  void onInit() {
    super.onInit();
    _loadOfficeLocation(); // Load office location from Odoo first
    _getCurrentLocation();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  // Load office location from Odoo
  Future<void> _loadOfficeLocation() async {
    try {
      isOfficeLocationLoading.value = true;
      
      final response = await _apiService.getOfficeLocation(
        sessionToken: _authService.sessionToken,
      );
      
      if (response.success && response.data != null) {
        final lat = response.data!['latitude'] as double;
        final lng = response.data!['longitude'] as double;
        
        officeLatLng.value = LatLng(lat, lng);
        developer.log('Office location loaded from Odoo: $lat, $lng', name: 'GpsController');
        
        // Recalculate distance if current location is already available
        if (currentLocation.value.latitude != -6.969182 || 
            currentLocation.value.longitude != 107.629251) {
          _calculateDistance();
        }
      } else {
        developer.log('Failed to load office location from Odoo, using default', name: 'GpsController');
      }
      
    } catch (e) {
      developer.log('Error loading office location: $e', name: 'GpsController');
    } finally {
      isOfficeLocationLoading.value = false;
    }
  }

  // Get current GPS location
  Future<void> _getCurrentLocation() async {
    try {
      isLocationLoading.value = true;
      
      // Special handling for web
      if (kIsWeb) {
        try {
          developer.log('Getting location on web platform', name: 'GpsController');
          
          Position position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 15),
          );
          
          currentLocation.value = LatLng(position.latitude, position.longitude);
          currentAddress.value = '${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';
          
          developer.log('Web location updated: ${position.latitude}, ${position.longitude}', name: 'GpsController');
          _calculateDistance();
          return;
        } catch (webError) {
          developer.log('Web location error: $webError', name: 'GpsController');
          // Use default office location for web testing
          currentLocation.value = officeLatLng.value;
          currentAddress.value = 'Jl Sukapura (Default Location)';
          isInRange.value = true;
          distanceFromOffice.value = 0.0;
          developer.log('Using default office location for web', name: 'GpsController');
          return;
        }
      }
      
      // Mobile handling
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          developer.log('Location permission denied', name: 'GpsController');
          currentLocation.value = officeLatLng.value;
          currentAddress.value = 'Jl Sukapura (Permission Denied)';
          isInRange.value = true;
          distanceFromOffice.value = 0.0;
          Get.snackbar('Permission Required', 'Using default location. Please enable location permission for accurate attendance.');
          return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        developer.log('Location permission denied forever', name: 'GpsController');
        currentLocation.value = officeLatLng.value;
        currentAddress.value = 'Jl Sukapura (Permission Denied Forever)';
        isInRange.value = true;
        distanceFromOffice.value = 0.0;
        Get.snackbar('Permission Required', 'Using default location. Please enable location permission in settings for accurate attendance.');
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
        timeLimit: Duration(seconds: 10),
      );
      
      currentLocation.value = LatLng(position.latitude, position.longitude);
      currentAddress.value = '${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';
      
      developer.log('Mobile location updated: ${position.latitude}, ${position.longitude}', name: 'GpsController');
      _calculateDistance();
      
    } catch (e) {
      developer.log('Error getting location: $e', name: 'GpsController');
      // Fallback to default office location
      currentLocation.value = officeLatLng.value;
      currentAddress.value = 'Jl Sukapura (Error Fallback)';
      isInRange.value = true;
      distanceFromOffice.value = 0.0;
      Get.snackbar('Location Error', 'Using default location. GPS may not be available.');
    } finally {
      isLocationLoading.value = false;
    }
  }

  // Calculate distance from office and check if in range
  void _calculateDistance() {
    final Distance distance = Distance();
    final double distanceInMeters = distance.as(LengthUnit.Meter, 
        currentLocation.value, officeLatLng.value);
    
    distanceFromOffice.value = distanceInMeters;
    
    // Check if within 2km range
    isInRange.value = distanceInMeters <= 2000;
    
    developer.log('Distance from office: ${distanceInMeters.toStringAsFixed(2)} meters', name: 'GpsController');
    developer.log('Is in range: ${isInRange.value}', name: 'GpsController');
  }

  // Refresh location
  Future<void> refreshLocation() async {
    await _getCurrentLocation();
  }

  // Method untuk set lokasi kantor berdasarkan lokasi saat ini
  Future<void> setOfficeLocationToCurrent() async {
    if (currentLocation.value.latitude != -6.969182 || 
        currentLocation.value.longitude != 107.629251) {
      
      try {
        // Show loading
        Get.dialog(
          Center(
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Updating office location in Odoo...'),
                  ],
                ),
              ),
            ),
          ),
          barrierDismissible: false,
        );
        
        // Update via API
        final response = await _apiService.updateOfficeLocation(
          sessionToken: _authService.sessionToken,
          latitude: currentLocation.value.latitude,
          longitude: currentLocation.value.longitude,
        );
        
        // Close loading dialog
        Get.back();
        
        if (response.success) {
          // Update office location locally
          officeLatLng.value = currentLocation.value;
          
          developer.log('Office location updated to current location: ${currentLocation.value.latitude}, ${currentLocation.value.longitude}', name: 'GpsController');
          
          // Recalculate distance dengan lokasi kantor baru
          _calculateDistance();
          
          Get.snackbar(
            'Office Location Updated', 
            'Office location set to your current position in Odoo system',
            backgroundColor: Colors.green,
            colorText: Colors.white,
            duration: Duration(seconds: 4),
          );
        } else {
          Get.snackbar(
            'Update Failed', 
            response.message,
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: Duration(seconds: 4),
          );
        }
        
      } catch (e) {
        // Close loading dialog if still open
        if (Get.isDialogOpen == true) Get.back();
        
        developer.log('Error updating office location: $e', name: 'GpsController');
        Get.snackbar(
          'Update Error', 
          'Failed to update office location: ${e.toString()}',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: Duration(seconds: 4),
        );
      }
      
    } else {
      Get.snackbar(
        'Location Required', 
        'Please wait for GPS to get your current location first',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        duration: Duration(seconds: 3),
      );
    }
  }
}
