import '../../../core/device/attendance_channel.dart';
import '../../history/history_date_utils.dart';

class CheckInPreview {
  const CheckInPreview({
    required this.insideRadius,
    required this.distanceMeters,
    required this.isLate,
    required this.lateMinutes,
    required this.requiresLateReason,
  });

  final bool insideRadius;
  final double distanceMeters;
  final bool isLate;
  final int lateMinutes;
  final bool requiresLateReason;

  factory CheckInPreview.fromJson(Map<String, dynamic> json) => CheckInPreview(
        insideRadius: json['insideRadius'] as bool? ?? false,
        distanceMeters: (json['distanceMeters'] as num?)?.toDouble() ?? 0,
        isLate: json['isLate'] as bool? ?? false,
        lateMinutes: (json['lateMinutes'] as num?)?.toInt() ?? 0,
        requiresLateReason: json['requiresLateReason'] as bool? ?? false,
      );
}

class OfficeContext {
  const OfficeContext({
    required this.assigned,
    this.id,
    this.name,
    this.address,
    this.latitude,
    this.longitude,
    this.allowedRadiusMeters,
    this.maximumAccuracyMeters,
    this.timezone,
    this.photoRequired = false,
    this.desktopSkipLocationEnabled = true,
    this.iosSkipLocationEnabled = false,
    this.scheduledWorkMinutes = 0,
    this.reason,
    this.message,
  });

  final bool assigned;
  final String? id;
  final String? name;
  final String? address;
  final double? latitude;
  final double? longitude;
  final int? allowedRadiusMeters;
  final int? maximumAccuracyMeters;
  final String? timezone;
  final bool photoRequired;
  final bool desktopSkipLocationEnabled;
  final bool iosSkipLocationEnabled;
  final int scheduledWorkMinutes;
  final String? reason;
  final String? message;

  /// Mirrors the API rule: iOS follows the admin's iOS toggle, other phones always
  /// need GPS, and desktops follow the desktop toggle.
  bool get locationRequired {
    if (isIosAttendanceDevice && iosSkipLocationEnabled) return false;
    return isMobileAttendanceChannel || !desktopSkipLocationEnabled;
  }

  factory OfficeContext.fromJson(Map<String, dynamic> json) {
    final assigned = json['assigned'] as bool? ?? true;
    if (!assigned) {
      return OfficeContext(
        assigned: false,
        reason: json['reason'] as String?,
        message: json['message'] as String? ?? 'Work assignment is not complete yet.',
        photoRequired: json['photoRequired'] as bool? ?? false,
        desktopSkipLocationEnabled: json['desktopSkipLocationEnabled'] as bool? ?? true,
        iosSkipLocationEnabled: json['iosSkipLocationEnabled'] as bool? ?? false,
        scheduledWorkMinutes: 0,
      );
    }
    return OfficeContext(
      assigned: true,
      id: json['id'] as String?,
      name: json['name'] as String? ?? 'Office',
      address: json['address'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      allowedRadiusMeters: (json['allowedRadiusMeters'] as num?)?.toInt() ?? 150,
      maximumAccuracyMeters: (json['maximumAccuracyMeters'] as num?)?.toInt() ?? 100,
      timezone: json['timezone'] as String? ?? 'UTC',
      photoRequired: json['photoRequired'] as bool? ?? false,
      desktopSkipLocationEnabled: json['desktopSkipLocationEnabled'] as bool? ?? true,
      iosSkipLocationEnabled: json['iosSkipLocationEnabled'] as bool? ?? false,
      scheduledWorkMinutes: (json['scheduledWorkMinutes'] as num?)?.toInt() ?? 0,
    );
  }
}

class Timesheet {
  const Timesheet({
    required this.id,
    required this.status,
    required this.actualCheckIn,
    this.actualCheckOut,
    this.scheduledCheckIn,
    this.scheduledCheckOut,
    this.workDate,
    this.lateMinutes = 0,
    this.workedMinutes = 0,
    this.earlyCheckoutMinutes = 0,
    this.overtimeMinutes = 0,
    this.isOpen = false,
    this.isMissingCheckout = false,
    this.isCarriedOverOpenShift = false,
    this.checkOutSource,
  });

  final String id;
  final String status;
  final DateTime actualCheckIn;
  final DateTime? actualCheckOut;
  final DateTime? scheduledCheckIn;
  final DateTime? scheduledCheckOut;
  final DateTime? workDate;
  final int lateMinutes;
  final int workedMinutes;
  final int earlyCheckoutMinutes;
  final int overtimeMinutes;
  final bool isOpen;
  final bool isMissingCheckout;
  final bool isCarriedOverOpenShift;
  final String? checkOutSource;

  String? get checkOutSourceLabel {
    return switch (checkOutSource) {
      'EMPLOYEE' => 'You checked out',
      'SYSTEM' => 'Automatic checkout',
      'ADMIN' => 'Corrected by admin',
      _ => null,
    };
  }

  /// Same-day re-entry after an employee checkout (first check-in kept).
  bool get canReCheckIn => !isOpen && checkOutSource == 'EMPLOYEE';

  Duration displayElapsedAt(DateTime now) {
    if (!isOpen) return Duration.zero;
    final raw = now.difference(actualCheckIn);
    if (!isCarriedOverOpenShift || scheduledCheckOut == null) return raw;
    final scheduledSpan = scheduledCheckOut!.difference(actualCheckIn);
    return raw > scheduledSpan ? scheduledSpan : raw;
  }

  factory Timesheet.fromJson(Map<String, dynamic> json) => Timesheet(
        id: json['id'] as String,
        status: json['status']?.toString() ?? 'UNKNOWN',
        actualCheckIn: DateTime.parse(json['actualCheckIn'] as String).toLocal(),
        actualCheckOut: json['actualCheckOut'] == null ? null : DateTime.parse(json['actualCheckOut'] as String).toLocal(),
        scheduledCheckIn: json['scheduledCheckIn'] == null ? null : DateTime.parse(json['scheduledCheckIn'] as String).toLocal(),
        scheduledCheckOut: json['scheduledCheckOut'] == null ? null : DateTime.parse(json['scheduledCheckOut'] as String).toLocal(),
        workDate: json['workDate'] == null ? null : parseCalendarDate(json['workDate'] as String),
        lateMinutes: (json['lateMinutes'] as num?)?.toInt() ?? 0,
        workedMinutes: (json['workedMinutes'] as num?)?.toInt() ?? 0,
        earlyCheckoutMinutes: (json['earlyCheckoutMinutes'] as num?)?.toInt() ?? 0,
        overtimeMinutes: (json['overtimeMinutes'] as num?)?.toInt() ?? 0,
        isOpen: json['isOpen'] as bool? ?? false,
        isMissingCheckout: json['isMissingCheckout'] as bool? ?? false,
        isCarriedOverOpenShift: json['isCarriedOverOpenShift'] as bool? ?? false,
        checkOutSource: json['checkOutSource']?.toString(),
      );
}
