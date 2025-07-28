import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hris/app/modules/course/views/slide_detail_view.dart';
import 'package:hris/app/modules/course/views/slide_list_view.dart';
import '../../../config/app_theme.dart';
import '../../../widgets/app_widgets.dart'; // Assuming AppGradientBackground and AppEmptyState are here
import '../controllers/course_controller.dart';
// Import your course detail view if it's in a different file
// import '../../course_detail/views/course_detail_view.dart';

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
            child: const SizedBox(
              height: 180,
              width: double.infinity,
            ),
          ),
          SafeArea(
            child: Column( // Changed to Column to add a potential search bar later
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 48),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 18),
                  child: Text(
                    "Courses",
                    style: TextStyle(
                      fontSize: 28, // Slightly larger for prominence
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Expanded( // Use Expanded to ensure the ListView takes available space
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Obx(() {
                      if (controller.isLoading.value) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (controller.errorMessage.isNotEmpty) {
                        return AppEmptyState(
                          icon: Icons.error_outline,
                          title: 'Failed to load courses',
                          subtitle: controller.errorMessage.value,
                        );
                      }
                      final courses = controller.courses;
                      if (courses.isEmpty) {
                        return AppEmptyState(
                          icon: Icons.menu_book_rounded,
                          title: 'No courses available',
                          subtitle: 'There are currently no courses to display.',
                        );
                      }
                      return ListView.builder(
                        padding: EdgeInsets.zero, // Remove default ListView padding
                        itemCount: courses.length,
                        itemBuilder: (context, index) {
                          final course = courses[index];
                          return GestureDetector(
                            onTap: () {
                              final slides = course['slides'] ?? [];
                              if (slides.isNotEmpty) {
                                Get.to(() => SlideListView(
                                  slides: slides,
                                  courseName: course['name'] ?? 'Course',
                                ));
                              } else {
                                Get.snackbar('No Slides', 'This course has no slides to show.');
                              }
                            },
                            child: Card(
                              elevation: 3,
                              margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Course Image/Icon
                                    if (course['image_url'] != null && course['image_url'].toString().isNotEmpty)
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.network(
                                          course['image_url'],
                                          width: 80, // Slightly larger image
                                          height: 80,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) =>
                                              Icon(Icons.image_not_supported, size: 80, color: Colors.grey[300]),
                                        ),
                                      )
                                    else
                                      Container(
                                        width: 80,
                                        height: 80,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[200],
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Icon(Icons.menu_book, size: 50, color: Colors.grey),
                                      ),
                                    const SizedBox(width: 16),
                                    // Course Info
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            course['name']?.toString() ?? 'Unknown Course',
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            (course['description'] ?? 'No description available.').toString().replaceAll(RegExp(r'<[^>]*>'), ''),
                                            style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                                            maxLines: 3,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              const Icon(Icons.slideshow, size: 16, color: Colors.blue),
                                              const SizedBox(width: 4),
                                              Text(
                                                '${course['total_slides'] ?? 0} slides',
                                                style: const TextStyle(fontSize: 12, color: Colors.blue),
                                              ),
                                              // You can add more info here, e.g., 'total_lessons' or 'duration'
                                              // const SizedBox(width: 12),
                                              // const Icon(Icons.alarm, size: 16, color: Colors.green),
                                              // const SizedBox(width: 4),
                                              // Text(
                                              //   '${course['duration_minutes'] ?? 0} min',
                                              //   style: const TextStyle(fontSize: 12, color: Colors.green),
                                              // ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}