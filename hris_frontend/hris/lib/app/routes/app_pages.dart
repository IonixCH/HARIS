import 'package:get/get.dart';

import '../modules/attendance/views/attendance_view.dart';
import '../modules/auth/bindings/auth_binding.dart';
import '../modules/auth/views/auth_view.dart';
import '../modules/changePass/bindings/change_pass_binding.dart';
import '../modules/changePass/views/change_pass_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/personalData/bindings/personal_data_binding.dart';
import '../modules/personalData/views/personal_data_view.dart';
import '../modules/profile/controllers/profile_controller.dart';
import '../modules/profile/views/profile_view.dart';
import '../modules/reports/views/reports_view.dart';
import '../modules/resign/bindings/resign_binding.dart';
import '../modules/resign/views/resign_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.AUTH;

  static final routes = [
    GetPage(
      name: _Paths.AUTH,
      page: () => const AuthView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: _Paths.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.PROFILE,
      page: () => const ProfileView(),
      binding: BindingsBuilder(() {
        Get.put(ProfileController());
      }),
    ),
    GetPage(
      name: _Paths.ATTENDANCE,
      page: () => const AttendanceView(),
    ),
    GetPage(
      name: _Paths.REPORTS,
      page: () => const ReportsView(),
    ),
    GetPage(
      name: _Paths.PERSONAL_DATA,
      page: () => const PersonalDataView(),
      binding: PersonalDataBinding(),
    ),
    GetPage(
      name: _Paths.RESIGN,
      page: () => const ResignView(),
      binding: ResignBinding(),
    ),
    GetPage(
      name: _Paths.CHANGE_PASS,
      page: () => const ChangePasswordView(),
      binding: ChangePassBinding(),
    ),
  ];
}
