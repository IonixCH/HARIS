part of 'app_pages.dart';

abstract class Routes {
  Routes._();
  static const HOME = _Paths.HOME;
  static const AUTH = _Paths.AUTH;
  static const PROFILE = _Paths.PROFILE;
  static const ATTENDANCE = _Paths.ATTENDANCE;
  static const REPORTS = _Paths.REPORTS;
  static const PERSONAL_DATA = _Paths.PERSONAL_DATA;
  static const RESIGN = _Paths.RESIGN;
  static const CHANGE_PASS = _Paths.CHANGE_PASS;
}

abstract class _Paths {
  _Paths._();
  static const HOME = '/home';
  static const AUTH = '/auth';
  static const PROFILE = '/profile';
  static const ATTENDANCE = '/attendance';
  static const REPORTS = '/reports';
  static const PERSONAL_DATA = '/personal-data';
  static const RESIGN = '/resign';
  static const CHANGE_PASS = '/change-pass';
}
