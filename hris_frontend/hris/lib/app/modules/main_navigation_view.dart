import '../modules/course/views/course_view.dart';
import '../modules/course/controllers/course_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../modules/home/controllers/home_controller.dart';
import '../modules/home/views/home_view.dart';
import '../modules/attendance/views/attendance_view.dart';
import '../modules/attendance/controllers/attendance_controller.dart';
import '../modules/profile/views/profile_view.dart';
import '../modules/profile/controllers/profile_controller.dart';
import '../modules/home/widgets/home_bottom_navigation.dart';


class MainNavigationView extends GetView<HomeController> {
  MainNavigationView({Key? key}) : super(key: key) {
    Get.put(AttendanceController());
    Get.put(CourseController());
    Get.put(ProfileController());
  }

  List<Widget> get _pages {
    final now = DateTime.now().toUtc().add(const Duration(hours: 7)); // WIB
    final hour = now.hour;
    final attendanceEnabled = hour >= 8 && hour < 17;
    return [
      HomeView(),
      attendanceEnabled ? AttendanceView() : _attendanceDisabledWidget(),
      CourseView(),
      ProfileView(),
    ];
  }

  Widget _attendanceDisabledWidget() {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.lock_clock, size: 64, color: Colors.white),
            SizedBox(height: 16),
            Text(
              'Attendance only available between 08:00 - 17:00 WIB',
              style: TextStyle(fontSize: 16, color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
          body: _pages[controller.selectedBottomIndex.value],
          bottomNavigationBar: const HomeBottomNavigation(),
        ));
  }
}
