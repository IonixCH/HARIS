import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../config/app_theme.dart';
import '../../../widgets/app_widgets.dart';
import '../controllers/course_controller.dart';

class CourseView extends GetView<CourseController> {
  const CourseView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Header gradasi ungu
          AppGradientBackground(
            colors: AppTheme.primaryGradient,
            child: SizedBox(
              height: 180,
              width: double.infinity,
            ),
          ),
          SafeArea(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                const SizedBox(height: 48),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    children: const [
                      Text(
                        "Courses",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Obx(() {
                    final courses = controller.courses;
                    if (courses.isEmpty) {
                      return AppEmptyState(
                        icon: Icons.menu_book_rounded,
                        title: 'No courses available',
                        subtitle: 'There are currently no courses to display.',
                      );
                    }
                    return Column(
                      children: courses.map((course) => AppCard(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: ListTile(
                          leading: const Icon(Icons.menu_book_rounded, color: Colors.deepPurple),
                          title: Text(course['title'] ?? '-', style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(course['description'] ?? ''),
                          onTap: () {},
                        ),
                      )).toList(),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
