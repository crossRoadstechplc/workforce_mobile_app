/// Employee report models. The snapshot mirrors `EmployeeReportSnapshotV1` in
/// workforce-backend/src/modules/employee-reports/snapshot.ts. The employee copy never
/// contains admin private notes.
library;

String? _s(Object? v) => v is String && v.trim().isNotEmpty ? v : null;
int _i(Object? v) => v is num ? v.toInt() : 0;
double _d(Object? v) => v is num ? v.toDouble() : 0;
double? _dn(Object? v) => v is num ? v.toDouble() : null;
Map<String, dynamic> _m(Object? v) => v is Map<String, dynamic> ? v : const {};
List<Map<String, dynamic>> _l(Object? v) =>
    v is List ? v.whereType<Map<String, dynamic>>().toList() : const [];

class EmployeeReportSummary {
  const EmployeeReportSummary({
    required this.id,
    required this.number,
    required this.periodStart,
    required this.periodEnd,
    required this.createdAt,
    required this.createdByName,
    this.remarks,
    this.viewedAt,
  });

  final String id;
  final String number;
  final String periodStart;
  final String periodEnd;
  final DateTime createdAt;
  final String createdByName;
  final String? remarks;
  final DateTime? viewedAt;

  bool get isNew => viewedAt == null;

  factory EmployeeReportSummary.fromJson(Map<String, dynamic> j) => EmployeeReportSummary(
        id: j['id'] as String,
        number: (j['number'] as String?) ?? '',
        periodStart: (j['periodStart'] as String?) ?? '',
        periodEnd: (j['periodEnd'] as String?) ?? '',
        createdAt: DateTime.tryParse('${j['createdAt']}')?.toLocal() ?? DateTime.now(),
        createdByName: _s(_m(j['createdBy'])['name']) ?? '',
        remarks: _s(j['remarks']),
        viewedAt: DateTime.tryParse('${j['viewedAt']}')?.toLocal(),
      );
}

class EmployeeReportPage {
  const EmployeeReportPage({required this.items, required this.unviewedCount});
  final List<EmployeeReportSummary> items;
  final int unviewedCount;
}

class EmployeeReportDetail {
  const EmployeeReportDetail({required this.summary, required this.snapshot});
  final EmployeeReportSummary summary;
  final ReportSnapshot snapshot;

  factory EmployeeReportDetail.fromJson(Map<String, dynamic> j) => EmployeeReportDetail(
        summary: EmployeeReportSummary.fromJson(j),
        snapshot: ReportSnapshot.fromJson(_m(j['snapshot'])),
      );
}

class ReportSnapshot {
  const ReportSnapshot({
    required this.version,
    required this.generatedAt,
    required this.from,
    required this.to,
    required this.days,
    required this.organizationName,
    required this.createdByName,
    required this.remarks,
    required this.employee,
    required this.attendance,
    required this.leave,
    required this.worksheet,
  });

  /// 1 = original layout data; 2 adds worksheet descriptions and the work-day unit.
  final int version;
  final String generatedAt;
  final String from;
  final String to;
  final int days;
  final String organizationName;
  final String createdByName;
  final String? remarks;
  final ReportEmployee employee;
  final ReportAttendance attendance;
  final ReportLeave leave;
  final List<WorksheetRow> worksheet;

  factory ReportSnapshot.fromJson(Map<String, dynamic> j) {
    final period = _m(j['period']);
    return ReportSnapshot(
      version: j['version'] is num ? (j['version'] as num).toInt() : 1,
      generatedAt: (j['generatedAt'] as String?) ?? '',
      from: (period['from'] as String?) ?? '',
      to: (period['to'] as String?) ?? '',
      days: _i(period['days']),
      organizationName: _s(_m(j['organization'])['name']) ?? '',
      createdByName: _s(_m(j['createdBy'])['name']) ?? '',
      remarks: _s(j['remarks']),
      employee: ReportEmployee.fromJson(_m(j['employee'])),
      attendance: ReportAttendance.fromJson(_m(j['attendance'])),
      leave: ReportLeave.fromJson(_m(j['leave'])),
      worksheet: _l(j['worksheet']).map(WorksheetRow.fromJson).toList(),
    );
  }
}

class ReportEmployee {
  const ReportEmployee({
    required this.code,
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.initials,
    required this.email,
    required this.phone,
    required this.jobTitle,
    required this.status,
    required this.department,
    required this.office,
    required this.officeTimezone,
    required this.supervisor,
    required this.hireDate,
    required this.serviceLabel,
    required this.scheduleName,
    required this.scheduleSummary,
    required this.lateGraceMinutes,
  });

  final String code;
  final String firstName;
  final String? middleName;
  final String lastName;
  final String initials;
  final String? email;
  final String? phone;
  final String? jobTitle;
  final String status;
  final String? department;
  final String? office;
  final String? officeTimezone;
  final String? supervisor;
  final String hireDate;
  final String serviceLabel;
  final String? scheduleName;
  final String? scheduleSummary;
  final int? lateGraceMinutes;

  String get fullName => [firstName, middleName, lastName].whereType<String>().where((s) => s.isNotEmpty).join(' ');

  factory ReportEmployee.fromJson(Map<String, dynamic> j) {
    final schedule = j['schedule'] is Map<String, dynamic> ? j['schedule'] as Map<String, dynamic> : null;
    return ReportEmployee(
      code: (j['code'] as String?) ?? '',
      firstName: (j['firstName'] as String?) ?? '',
      middleName: _s(j['middleName']),
      lastName: (j['lastName'] as String?) ?? '',
      initials: (j['initials'] as String?) ?? '',
      email: _s(j['email']),
      phone: _s(j['phone']),
      jobTitle: _s(j['jobTitle']),
      status: (j['status'] as String?) ?? '',
      department: _s(j['department']),
      office: _s(j['office']),
      officeTimezone: _s(j['officeTimezone']),
      supervisor: _s(j['supervisor']),
      hireDate: (j['hireDate'] as String?) ?? '',
      serviceLabel: _s(_m(j['service'])['label']) ?? '—',
      scheduleName: schedule == null ? null : _s(schedule['name']),
      scheduleSummary: schedule == null ? null : _s(schedule['summary']),
      lateGraceMinutes: schedule == null ? null : _i(schedule['lateGraceMinutes']),
    );
  }
}

class ReportAttendance {
  const ReportAttendance({
    required this.workingDays,
    required this.presentDays,
    required this.absentDays,
    required this.lateDays,
    required this.holidayDays,
    required this.leaveDays,
    required this.leaveFullDays,
    required this.leaveHalfDays,
    required this.earlyCheckinMinutes,
    required this.missingCheckoutDays,
    required this.lateMinutes,
    required this.earlyCheckoutMinutes,
    required this.overtimeMinutes,
    required this.workedMinutes,
    required this.dayMinutes,
    required this.attendanceRate,
    required this.approvedLeaves,
    required this.corrections,
  });

  final int workingDays;
  final int presentDays;
  final int absentDays;
  final int lateDays;
  final int holidayDays;
  /// v3: FULL = 1, half session = 0.5. Older snapshots stored schedule-weighted fractions.
  final double leaveDays;
  final int leaveFullDays;
  final int leaveHalfDays;

  /// v3: minutes checked in before the scheduled start; null for older snapshots.
  final int? earlyCheckinMinutes;
  final int missingCheckoutDays;
  final int lateMinutes;
  final int earlyCheckoutMinutes;
  final int overtimeMinutes;
  final int workedMinutes;

  /// Full scheduled working day in minutes (unit for "Worked"); 480 for v1 snapshots.
  final int dayMinutes;
  final double? attendanceRate;
  final List<ApprovedLeave> approvedLeaves;
  final List<ReportCorrection> corrections;

  factory ReportAttendance.fromJson(Map<String, dynamic> j) => ReportAttendance(
        workingDays: _i(j['workingDays']),
        presentDays: _i(j['presentDays']),
        absentDays: _i(j['absentDays']),
        lateDays: _i(j['lateDays']),
        holidayDays: _i(j['holidayDays']),
        leaveDays: _d(j['leaveDays']),
        leaveFullDays: _i(j['leaveFullDays']),
        leaveHalfDays: _i(j['leaveHalfDays']),
        earlyCheckinMinutes: j['earlyCheckinMinutes'] is num ? (j['earlyCheckinMinutes'] as num).toInt() : null,
        missingCheckoutDays: _i(j['missingCheckoutDays']),
        lateMinutes: _i(j['lateMinutes']),
        earlyCheckoutMinutes: _i(j['earlyCheckoutMinutes']),
        overtimeMinutes: _i(j['overtimeMinutes']),
        workedMinutes: _i(j['workedMinutes']),
        dayMinutes: j['dayMinutes'] is num && (j['dayMinutes'] as num) > 0 ? (j['dayMinutes'] as num).toInt() : 480,
        attendanceRate: _dn(j['attendanceRate']),
        approvedLeaves: _l(j['approvedLeaves']).map(ApprovedLeave.fromJson).toList(),
        corrections: _l(j['corrections']).map(ReportCorrection.fromJson).toList(),
      );
}

class ApprovedLeave {
  const ApprovedLeave({
    required this.type,
    required this.from,
    required this.to,
    required this.days,
    required this.daysInRange,
    required this.reason,
    this.decisionReason,
  });

  final String type;
  final String from;
  final String to;
  final double days;
  final double daysInRange;
  final String reason;
  final String? decisionReason;

  factory ApprovedLeave.fromJson(Map<String, dynamic> j) => ApprovedLeave(
        type: (j['type'] as String?) ?? '',
        from: (j['from'] as String?) ?? '',
        to: (j['to'] as String?) ?? '',
        days: _d(j['days']),
        daysInRange: _d(j['daysInRange']),
        reason: (j['reason'] as String?) ?? '',
        decisionReason: _s(j['decisionReason']),
      );
}

class ReportCorrection {
  const ReportCorrection({required this.date, required this.kind, required this.status, required this.reason, this.adminNote});

  final String date;
  final String kind;
  final String status;
  final String reason;
  final String? adminNote;

  factory ReportCorrection.fromJson(Map<String, dynamic> j) => ReportCorrection(
        date: (j['date'] as String?) ?? '',
        kind: (j['kind'] as String?) ?? '',
        status: (j['status'] as String?) ?? '',
        reason: (j['reason'] as String?) ?? '',
        adminNote: _s(j['adminNote']),
      );
}

class ReportLeave {
  const ReportLeave({required this.annual, required this.byType, required this.approved, required this.pending, required this.rejected});

  final AnnualBalance? annual;
  final List<LeaveByType> byType;
  final int approved;
  final int pending;
  final int rejected;

  factory ReportLeave.fromJson(Map<String, dynamic> j) {
    final rq = _m(j['requestsInRange']);
    return ReportLeave(
      annual: j['annual'] is Map<String, dynamic> ? AnnualBalance.fromJson(j['annual'] as Map<String, dynamic>) : null,
      byType: _l(j['byType']).map(LeaveByType.fromJson).toList(),
      approved: _i(rq['approved']),
      pending: _i(rq['pending']),
      rejected: _i(rq['rejected']),
    );
  }
}

class AnnualBalance {
  const AnnualBalance({
    required this.completedYears,
    required this.currentYearGrant,
    required this.carriedIn,
    required this.entitledTotal,
    required this.used,
    required this.pending,
    required this.expired,
    required this.available,
    required this.nextAnniversary,
  });

  final int completedYears;
  final double currentYearGrant;
  final double carriedIn;
  final double entitledTotal;
  final double used;
  final double pending;
  final double expired;
  final double available;
  final String nextAnniversary;

  factory AnnualBalance.fromJson(Map<String, dynamic> j) => AnnualBalance(
        completedYears: _i(j['completedYears']),
        currentYearGrant: _d(j['currentYearGrant']),
        carriedIn: _d(j['carriedIn']),
        entitledTotal: _d(j['entitledTotal']),
        used: _d(j['used']),
        pending: _d(j['pending']),
        expired: _d(j['expired']),
        available: _d(j['available']),
        nextAnniversary: (j['nextAnniversary'] as String?) ?? '',
      );
}

class LeaveByType {
  const LeaveByType({required this.type, required this.tracksBalance, required this.takenInRange, required this.takenThisYear});

  final String type;
  final bool tracksBalance;
  final double takenInRange;
  final double takenThisYear;

  factory LeaveByType.fromJson(Map<String, dynamic> j) => LeaveByType(
        type: (j['type'] as String?) ?? '',
        tracksBalance: j['tracksBalance'] == true,
        takenInRange: _d(j['takenInRange']),
        takenThisYear: _d(j['takenThisYear']),
      );
}

class WorksheetRow {
  const WorksheetRow({
    required this.date,
    required this.weekday,
    required this.state,
    this.scheduledIn,
    this.scheduledOut,
    this.checkIn,
    this.checkOut,
    required this.workedMinutes,
    required this.lateMinutes,
    required this.overtimeMinutes,
    this.leaveType,
    this.leaveFraction,
    this.leaveSession,
    this.description,
    this.lateReason,
    this.note,
  });

  final String date;
  final String weekday;
  final String state;
  final String? scheduledIn;
  final String? scheduledOut;
  final String? checkIn;
  final String? checkOut;
  final int workedMinutes;
  final int lateMinutes;
  final int overtimeMinutes;
  final String? leaveType;
  final double? leaveFraction;

  /// v3: FULL / MORNING / AFTERNOON on leave days.
  final String? leaveSession;
  final String? description;
  final String? lateReason;
  final String? note;

  factory WorksheetRow.fromJson(Map<String, dynamic> j) => WorksheetRow(
        date: (j['date'] as String?) ?? '',
        weekday: (j['weekday'] as String?) ?? '',
        state: (j['state'] as String?) ?? 'OFF',
        scheduledIn: _s(j['scheduledIn']),
        scheduledOut: _s(j['scheduledOut']),
        checkIn: _s(j['checkIn']),
        checkOut: _s(j['checkOut']),
        workedMinutes: _i(j['workedMinutes']),
        lateMinutes: _i(j['lateMinutes']),
        overtimeMinutes: _i(j['overtimeMinutes']),
        leaveType: _s(j['leaveType']),
        leaveFraction: _dn(j['leaveFraction']),
        leaveSession: _s(j['leaveSession']),
        description: _s(j['description']),
        lateReason: _s(j['lateReason']),
        note: _s(j['note']),
      );
}
