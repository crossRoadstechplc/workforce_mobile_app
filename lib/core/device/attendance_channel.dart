import 'package:flutter/foundation.dart';

const attendanceChannelMobile = 'MOBILE';
const attendanceChannelDesktop = 'DESKTOP';

const devicePlatformIos = 'IOS';
const devicePlatformAndroid = 'ANDROID';
const devicePlatformOther = 'OTHER';

/// Phones and tablets report MOBILE (GPS required). Laptops/desktops — including
/// Flutter web on a computer — report DESKTOP. Never send WEB; the API only
/// accepts MOBILE or DESKTOP (WEB is aliased to DESKTOP server-side).
String attendanceClientChannelFor(TargetPlatform platform) {
  return switch (platform) {
    TargetPlatform.android || TargetPlatform.iOS => attendanceChannelMobile,
    _ => attendanceChannelDesktop,
  };
}

String attendanceClientChannel() => attendanceClientChannelFor(defaultTargetPlatform);

bool get isMobileAttendanceChannel => attendanceClientChannel() == attendanceChannelMobile;

/// Actual OS, sent as `devicePlatform` so the API can apply the admin's
/// "skip location on iPhone / iPad" setting.
///
/// On Flutter web, [defaultTargetPlatform] is derived from the browser, so this
/// reports iOS for Safari *and* Chrome/Firefox/Edge on iPhone (all WebKit), and
/// for iPadOS Safari in "desktop" mode (Mac UA + touch screen).
String attendanceDevicePlatformFor(TargetPlatform platform) {
  return switch (platform) {
    TargetPlatform.iOS => devicePlatformIos,
    TargetPlatform.android => devicePlatformAndroid,
    _ => devicePlatformOther,
  };
}

String attendanceDevicePlatform() => attendanceDevicePlatformFor(defaultTargetPlatform);

bool get isIosAttendanceDevice => attendanceDevicePlatform() == devicePlatformIos;
