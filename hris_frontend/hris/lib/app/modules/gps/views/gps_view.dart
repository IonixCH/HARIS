import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import '../../../config/app_theme.dart';
import '../controllers/gps_controller.dart';

class GpsView extends GetView<GpsController> {
  const GpsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Check-in Location'),
        backgroundColor:
            AppTheme.accentColor, // Ubah jadi ungu agar tidak putih
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: controller.refreshLocation,
          ),
        ],
      ),
      body: Obx(
        () => SingleChildScrollView(
          child: Column(
            children: [
              // Map container
              Container(
                height: 300,
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: controller.currentLocation.value,
                    initialZoom: 14.0,
                    keepAlive: true,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.app',
                    ),
                    // Office marker
                    MarkerLayer(
                      markers: [
                        Marker(
                          width: 40,
                          height: 40,
                          point: controller.officeLatLng.value,
                          child: const Icon(
                            Icons.business,
                            color: Colors.blue,
                            size: 40,
                          ),
                        ),
                        // Current location marker
                        Marker(
                          width: 40,
                          height: 40,
                          point: controller.currentLocation.value,
                          child: const Icon(
                            Icons.my_location,
                            color: Colors.red,
                            size: 40,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Loading indicator
              if (controller.isLocationLoading.value)
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: CircularProgressIndicator(color: Colors.white),
                ),

              // Content area with rounded corners
              Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18.0),
                  child: Column(
                    children: [
                      // Status box
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: controller.isInRange.value
                              ? const Color(0xFF247BFF)
                              : Colors.red,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              controller.isInRange.value
                                  ? "You are inside of the check-in area!"
                                  : "You are outside of the check-in area!",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              controller.isInRange.value
                                  ? "You are now able to check-in"
                                  : "Please move closer to the office location",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Distance: ${controller.distanceFromOffice.value.toStringAsFixed(0)} meters",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Current Location box
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F6FE),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Current Location",
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              controller.currentAddress.value,
                              style: const TextStyle(fontSize: 14),
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    "${controller.currentLocation.value.latitude.toStringAsFixed(6)}, ${controller.currentLocation.value.longitude.toStringAsFixed(6)}",
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.copy,
                                    size: 18,
                                    color: Colors.blue,
                                  ),
                                  onPressed: () =>
                                      controller.copyCurrentCoordinates(),
                                  tooltip: 'Copy coordinates',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Office Location box
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE3F2FD),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Office Location",
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: Colors.blue,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              "PT. Example Company",
                              style: TextStyle(fontSize: 14),
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    "${controller.officeLatLng.value.latitude.toStringAsFixed(6)}, ${controller.officeLatLng.value.longitude.toStringAsFixed(6)}",
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.copy,
                                    size: 18,
                                    color: Colors.blue,
                                  ),
                                  onPressed: () =>
                                      controller.copyOfficeCoordinates(),
                                  tooltip: 'Copy office coordinates',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Tombol Check-in
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: controller.isInRange.value
                                ? const Color(0xFF247BFF)
                                : Colors.grey,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed: controller.isInRange.value
                              ? () async {
                                  final result = await Get.toNamed('/camera');
                                  if (result != null) {
                                    Get.log('Image path: $result');
                                  }
                                }
                              : null,
                          child: Text(
                            controller.isInRange.value
                                ? "Check In using Selfie"
                                : "Move Closer to Office",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Set Office Location Button
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.business,
                                size: 40,
                                color: Colors.blue,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Set Office Location',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Click below to set office location to your current position',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton.icon(
                                onPressed: () =>
                                    controller.setOfficeLocationToCurrent(),
                                icon: const Icon(Icons.my_location),
                                label: const Text('Set as Office Location'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
