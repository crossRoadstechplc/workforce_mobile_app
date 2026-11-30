import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workforce_employee_app/features/attendance/data/attendance_models.dart';

void main() {
  test('parses check-in preview', () {
    final preview = CheckInPreview.fromJson({
      'insideRadius': true,
      'distanceMeters': 44.2,
      'isLate': true,
      'lateMinutes': 12,
      'requiresLateReason': true,
    });

    expect(preview.insideRadius, isTrue);
    expect(preview.lateMinutes, 12);
    expect(preview.requiresLateReason, isTrue);
  });

  test('parses desktop skip location from office context', () {
    final office = OfficeContext.fromJson({
      'assigned': true,
      'name': 'HQ',
      'desktopSkipLocationEnabled': true,
    });

    expect(office.desktopSkipLocationEnabled, isTrue);
    expect(office.photoRequired, isFalse);
  });

  group('locationRequired', () {
    OfficeContext office({required bool desktopSkip, required bool iosSkip}) => OfficeContext.fromJson({
          'assigned': true,
          'name': 'HQ',
          'desktopSkipLocationEnabled': desktopSkip,
          'iosSkipLocationEnabled': iosSkip,
        });

    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('iOS skips location only when the iOS toggle is on', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(office(desktopSkip: true, iosSkip: false).locationRequired, isTrue);
      expect(office(desktopSkip: false, iosSkip: true).locationRequired, isFalse);
    });

    test('Android always requires location', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(office(desktopSkip: true, iosSkip: true).locationRequired, isTrue);
    });

    test('desktop follows the desktop toggle', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      expect(office(desktopSkip: true, iosSkip: false).locationRequired, isFalse);
      expect(office(desktopSkip: false, iosSkip: true).locationRequired, isTrue);
    });

    test('iOS toggle defaults to off when the API omits it', () {
      final ctx = OfficeContext.fromJson({'assigned': true, 'name': 'HQ'});
      expect(ctx.iosSkipLocationEnabled, isFalse);
    });
  });
}
