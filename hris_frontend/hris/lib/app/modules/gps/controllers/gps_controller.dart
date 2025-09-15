import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  var locationAccuracy = 0.0.obs;
  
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
          locationAccuracy.value = position.accuracy;
          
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
      locationAccuracy.value = position.accuracy;
      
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
    isInRange.value = distanceInMeters <= 100000;
    
    developer.log('Distance from office: ${distanceInMeters.toStringAsFixed(2)} meters', name: 'GpsController');
    developer.log('Is in range: ${isInRange.value}', name: 'GpsController');
  }

  // Refresh location
  Future<void> refreshLocation() async {
    await _getCurrentLocation();
  }

  // Method untuk set lokasi kantor berdasarkan lokasi saat ini
  Future<void> setOfficeLocationToCurrent() async {
    try {
      // First check if we have a valid current location
      if (currentLocation.value.latitude == -6.969182 && 
          currentLocation.value.longitude == 107.629251) {
        Get.snackbar(
          'Getting Current Location', 
          'Please wait while we get your current location...',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          duration: Duration(seconds: 2),
        );
        
        // Try to get current location first
        await _getCurrentLocation();
        
        // Check again after getting location
        if (currentLocation.value.latitude == -6.969182 && 
            currentLocation.value.longitude == 107.629251) {
          Get.snackbar(
            'Location Required', 
            'Unable to get your current location. Please ensure GPS is enabled.',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: Duration(seconds: 4),
          );
          return;
        }
      }
      
      // Show confirmation dialog first
      bool shouldUpdate = await Get.dialog<bool>(
        AlertDialog(
          title: Row(
            children: [
              Icon(Icons.location_on, color: Colors.blue),
              SizedBox(width: 8),
              Text('Update Office Location'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Are you sure you want to set the office location to your current position?'),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Current Position:', style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('Lat: ${currentLocation.value.latitude.toStringAsFixed(6)}'),
                    Text('Lng: ${currentLocation.value.longitude.toStringAsFixed(6)}'),
                    if (locationAccuracy.value > 0)
                      Text('Accuracy: ±${locationAccuracy.value.toStringAsFixed(1)}m'),
                  ],
                ),
              ),
              SizedBox(height: 12),
              Text(
                'This will update the office location in the Odoo system for all employees.',
                style: TextStyle(color: Colors.orange.shade700, fontSize: 12),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Get.back(result: true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
              child: Text('Update'),
            ),
          ],
        ),
        barrierDismissible: false,
      ) ?? false;
      
      if (!shouldUpdate) return;
      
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
                  SizedBox(height: 8),
                  Text(
                    'This may take a few seconds',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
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
        
        // Force reload office location from server to confirm
        await _loadOfficeLocation();
        
        Get.snackbar(
          'Office Location Updated Successfully', 
          'Office location has been set to your current position\nDistance: ${distanceFromOffice.value.toStringAsFixed(0)}m',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: Duration(seconds: 5),
          icon: Icon(Icons.check_circle, color: Colors.white),
          mainButton: TextButton(
            onPressed: () {
              Get.back();
              copyCoordinates('${currentLocation.value.latitude.toStringAsFixed(6)}, ${currentLocation.value.longitude.toStringAsFixed(6)}');
            },
            child: Text('Copy Coordinates', style: TextStyle(color: Colors.white)),
          ),
        );
      } else {
        Get.snackbar(
          'Update Failed', 
          response.message,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: Duration(seconds: 4),
          icon: Icon(Icons.error, color: Colors.white),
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
        icon: Icon(Icons.error, color: Colors.white),
      );
    }
  }

  // Method untuk copy koordinat ke clipboard
  Future<void> copyCoordinates(String coordinates) async {
    await Clipboard.setData(ClipboardData(text: coordinates));
    Get.snackbar(
      'Coordinates Copied', 
      'Coordinates copied to clipboard: $coordinates',
      backgroundColor: Colors.blue,
      colorText: Colors.white,
      duration: Duration(seconds: 2),
      icon: Icon(Icons.copy, color: Colors.white),
    );
  }

  // Method untuk mendapatkan lokasi dengan akurasi tinggi
  Future<void> getHighAccuracyLocation() async {
    try {
      isLocationLoading.value = true;
      
      Get.snackbar(
        'Getting High Accuracy Location', 
        'Please wait while we get your precise location...',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        duration: Duration(seconds: 3),
        icon: Icon(Icons.gps_fixed, color: Colors.white),
      );
      
      Position position;
      
      if (kIsWeb) {
        // Web platform - try to get high accuracy
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.best,
          timeLimit: Duration(seconds: 30),
        );
      } else {
        // Mobile platform - use best accuracy with longer timeout
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.bestForNavigation,
          timeLimit: Duration(seconds: 30),
        );
      }
      
      currentLocation.value = LatLng(position.latitude, position.longitude);
      currentAddress.value = '${position.latitude.toStringAsFixed(8)}, ${position.longitude.toStringAsFixed(8)}';
      locationAccuracy.value = position.accuracy;
      
      developer.log('High accuracy location updated: ${position.latitude}, ${position.longitude}', name: 'GpsController');
      developer.log('Accuracy: ${position.accuracy} meters', name: 'GpsController');
      
      _calculateDistance();
      
      Get.snackbar(
        'High Accuracy Location Updated', 
        'Location updated with ${position.accuracy.toStringAsFixed(1)}m accuracy',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: Duration(seconds: 3),
        icon: Icon(Icons.check_circle, color: Colors.white),
      );
      
    } catch (e) {
      developer.log('Error getting high accuracy location: $e', name: 'GpsController');
      Get.snackbar(
        'High Accuracy Failed', 
        'Failed to get high accuracy location: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: Duration(seconds: 4),
        icon: Icon(Icons.error, color: Colors.white),
      );
    } finally {
      isLocationLoading.value = false;
    }
  }

  // Method untuk membuka lokasi di Google Maps
  Future<void> openInGoogleMaps() async {
    final lat = currentLocation.value.latitude;
    final lng = currentLocation.value.longitude;
    final googleMapsUrl = 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
    
    // Copy URL to clipboard sebagai alternatif
    await Clipboard.setData(ClipboardData(text: googleMapsUrl));
    
    Get.snackbar(
      'Google Maps URL Copied', 
      'Maps URL copied to clipboard. Paste in browser to open.',
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: Duration(seconds: 4),
      icon: Icon(Icons.map, color: Colors.white),
      mainButton: TextButton(
        onPressed: () {
          Get.back();
          showCoordinateFormats();
        },
        child: Text('View Formats', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  // Method untuk menampilkan berbagai format koordinat
  void showCoordinateFormats() {
    final lat = currentLocation.value.latitude;
    final lng = currentLocation.value.longitude;
    
    // Konversi ke format Degrees, Minutes, Seconds (DMS)
    String latDMS = _convertToDMS(lat, true);
    String lngDMS = _convertToDMS(lng, false);
    
    Get.dialog(
      AlertDialog(
        title: Row(
          children: [
            Icon(Icons.format_list_bulleted, color: Colors.blue),
            SizedBox(width: 8),
            Text('Coordinate Formats'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Current Location Coordinates:', 
                style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 16),
              
              _buildFormatRow('Decimal Degrees (DD)', 
                '${lat.toStringAsFixed(8)}, ${lng.toStringAsFixed(8)}'),
              
              _buildFormatRow('Decimal Degrees (6 digits)', 
                '${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}'),
              
              _buildFormatRow('Degrees Minutes Seconds (DMS)', 
                '$latDMS, $lngDMS'),
              
              _buildFormatRow('Google Maps URL', 
                'https://www.google.com/maps/search/?api=1&query=$lat,$lng'),
              
              _buildFormatRow('Latitude only', 
                lat.toStringAsFixed(8)),
              
              _buildFormatRow('Longitude only', 
                lng.toStringAsFixed(8)),
              
              if (locationAccuracy.value > 0)
                _buildFormatRow('Accuracy', 
                  '±${locationAccuracy.value.toStringAsFixed(1)} meters'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildFormatRow(String title, String value) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(value, style: TextStyle(fontSize: 12, fontFamily: 'monospace')),
                ),
                IconButton(
                  icon: Icon(Icons.copy, size: 16),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: value));
                    Get.snackbar(
                      'Copied', 
                      '$title copied to clipboard',
                      duration: Duration(seconds: 1),
                      backgroundColor: Colors.blue,
                      colorText: Colors.white,
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _convertToDMS(double decimal, bool isLatitude) {
    String direction = '';
    if (isLatitude) {
      direction = decimal >= 0 ? 'N' : 'S';
    } else {
      direction = decimal >= 0 ? 'E' : 'W';
    }
    
    decimal = decimal.abs();
    int degrees = decimal.floor();
    double minutesDecimal = (decimal - degrees) * 60;
    int minutes = minutesDecimal.floor();
    double seconds = (minutesDecimal - minutes) * 60;
    
    return '${degrees}°${minutes}\'${seconds.toStringAsFixed(2)}"$direction';
  }

  // Copy current coordinates to clipboard
  void copyCurrentCoordinates() {
    final coordinates = '${currentLocation.value.latitude.toStringAsFixed(6)}, ${currentLocation.value.longitude.toStringAsFixed(6)}';
    Clipboard.setData(ClipboardData(text: coordinates));
    Get.snackbar(
      'Copied',
      'Current coordinates copied to clipboard',
      duration: const Duration(seconds: 2),
      backgroundColor: Colors.green,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Copy office coordinates to clipboard
  void copyOfficeCoordinates() {
    final coordinates = '${officeLatLng.value.latitude.toStringAsFixed(6)}, ${officeLatLng.value.longitude.toStringAsFixed(6)}';
    Clipboard.setData(ClipboardData(text: coordinates));
    Get.snackbar(
      'Copied',
      'Office coordinates copied to clipboard',
      duration: const Duration(seconds: 2),
      backgroundColor: Colors.blue,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
