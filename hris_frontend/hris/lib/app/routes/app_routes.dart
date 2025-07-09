part of 'app_pages.dart';

abstract class Routes {
  Routes._();
  static const HOME = _Paths.HOME;
  static const AUTH = _Paths.AUTH;
  static const PROFILE = _Paths.PROFILE;
  static const PERSONAL_DATA = _Paths.PERSONAL_DATA;
  static const RESIGN = _Paths.RESIGN;
  static const CHANGE_PASS = _Paths.CHANGE_PASS;
  static const ATTENDANCE = _Paths.ATTENDANCE;
  static const REPORTS = _Paths.REPORTS;
  static const LEAVE = _Paths.LEAVE;
  static const OVERTIME = _Paths.OVERTIME;
  static const RFID = _Paths.RFID;
  static const QR = _Paths.QR;
  static const GPS = _Paths.GPS;
  static const CAMERA = _Paths.CAMERA;
  static const SELFIE_DETAILS = _Paths.SELFIE_DETAILS;
  static const CORRECTION = _Paths.CORRECTION;
}

abstract class _Paths {
  _Paths._();
  static const HOME = '/home';
  static const AUTH = '/auth';
  static const PROFILE = '/profile';
  static const PERSONAL_DATA = '/personal-data';
  static const RESIGN = '/resign';
  static const CHANGE_PASS = '/change-pass';
  static const ATTENDANCE = '/attendance';
  static const REPORTS = '/reports';
  static const LEAVE = '/leave';
  static const OVERTIME = '/overtime';
  static const RFID = '/rfid';
  static const QR = '/qr';
  static const GPS = '/gps';
  static const CAMERA = '/camera';
  static const SELFIE_DETAILS = '/selfie-details';
  static const CORRECTION = '/correction';
}
