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

  final List<Widget> _pages = [
    HomeView(),
    AttendanceView(),
    CourseView(),
    ProfileView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
          body: _pages[controller.selectedBottomIndex.value],
          bottomNavigationBar: const HomeBottomNavigation(),
        ));
  }
}
