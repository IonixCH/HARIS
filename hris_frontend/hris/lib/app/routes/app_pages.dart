import 'package:get/get.dart';

import '../modules/QR/bindings/qr_binding.dart';
import '../modules/QR/views/qr_view.dart';
import '../modules/attendance/bindings/attendance_binding.dart';
import '../modules/attendance/views/attendance_view.dart';
import '../modules/auth/bindings/auth_binding.dart';
import '../modules/auth/views/auth_view.dart';
import '../modules/camera/bindings/camera_binding.dart';
import '../modules/camera/views/camera_view.dart';
import '../modules/correction/bindings/correction_binding.dart';
import '../modules/correction/views/correction_view.dart';
import '../modules/gps/bindings/gps_binding.dart';
import '../modules/gps/views/gps_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/leave/bindings/leave_binding.dart';
import '../modules/leave/views/leave_view.dart';
import '../modules/overtime/bindings/overtime_binding.dart';
import '../modules/overtime/views/overtime_view.dart';
import '../modules/profile/views/profile_view.dart';
import '../modules/profile/controllers/profile_controller.dart';
import '../modules/personalData/views/personal_data_view.dart';
import '../modules/personalData/bindings/personal_data_binding.dart';
import '../modules/resign/views/resign_view.dart';
import '../modules/resign/bindings/resign_binding.dart';
import '../modules/changePass/views/change_pass_view.dart';
import '../modules/changePass/bindings/change_pass_binding.dart';
import '../modules/reports/views/reports_view.dart';
import '../modules/reports/bindings/reports_binding.dart';
import '../modules/rfid/bindings/rfid_binding.dart';
import '../modules/rfid/views/rfid_view.dart';
import '../modules/selfie_details/bindings/selfie_details_binding.dart';
import '../modules/selfie_details/views/selfie_details_view.dart';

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
    GetPage(
      name: _Paths.ATTENDANCE,
      page: () => const AttendanceView(),
      binding: AttendanceBinding(),
    ),
    GetPage(
      name: _Paths.REPORTS,
      page: () => const ReportsView(),
      binding: ReportsBinding(),
    ),
    GetPage(
      name: _Paths.LEAVE,
      page: () => const LeaveView(),
      binding: LeaveBinding(),
    ),
    GetPage(
      name: _Paths.OVERTIME,
      page: () => const OvertimeView(),
      binding: OvertimeBinding(),
    ),
    GetPage(
      name: _Paths.RFID,
      page: () => const RfidView(),
      binding: RfidBinding(),
    ),
    GetPage(
      name: _Paths.QR,
      page: () => const QrView(),
      binding: QrBinding(),
    ),
    GetPage(
      name: _Paths.GPS,
      page: () => const GpsView(),
      binding: GpsBinding(),
    ),
    GetPage(
      name: _Paths.CAMERA,
      page: () => const CameraView(),
      binding: CameraBinding(),
    ),
    GetPage(
      name: _Paths.SELFIE_DETAILS,
      page: () => const SelfieDetailsView(),
      binding: SelfieDetailsBinding(),
    ),
    GetPage(
      name: _Paths.CORRECTION,
      page: () => const CorrectionView(),
      binding: CorrectionBinding(),
    ),
  ];
}
