import 'package:get/get.dart';
import '../../../data/providers/api_service.dart';

class CourseController extends GetxController {
  final courses = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCourses();
  }

  Future<void> fetchCourses() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final api = Get.find<ApiService>();
      final response = await api.fetchCoursesFromOdoo();
      if (response.success && response.data != null) {
        courses.assignAll(response.data!);
      } else {
        errorMessage.value = response.message;
      }
    } catch (e) {
      errorMessage.value = 'Failed to fetch courses: \\${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }
  /// Fetch course detail (slides & progress) from Odoo API
  Future<Map<String, dynamic>?> fetchCourseDetail(dynamic courseId) async {
    try {
      final api = Get.find<ApiService>();
      final response = await api.fetchCourseDetailFromOdoo(courseId);
      if (response.success && response.data != null) {
        errorMessage.value = '';
        return response.data;
      } else {
        errorMessage.value = response.message;
        return null;
      }
    } catch (e) {
      errorMessage.value = 'Failed to fetch course details: \\${e.toString()}';
      return null;
    }
  }
}
