import 'package:get/get.dart';

class CourseController extends GetxController {
  // Dummy list of courses
  final courses = <Map<String, String>>[
    {
      'title': 'Flutter for Beginners',
      'description': 'Learn the basics of Flutter and Dart.'
    },
    {
      'title': 'Advanced Dart',
      'description': 'Deep dive into Dart programming language.'
    },
    {
      'title': 'UI/UX Design',
      'description': 'Principles of good mobile app design.'
    },
  ].obs;
}
