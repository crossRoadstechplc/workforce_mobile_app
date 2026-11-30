import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:workforce_employee_app/features/notifications/data/notification_models.dart';
import 'package:workforce_employee_app/features/notifications/notification_navigation.dart';
import 'package:workforce_employee_app/features/reports/data/report_models.dart';
import 'package:workforce_employee_app/features/reports/pdf/employee_report_pdf.dart';

Map<String, dynamic> _fixture({int days = 45}) {
  const wd = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final start = DateTime.utc(2026, 9, 7);
  final rows = <Map<String, dynamic>>[];
  for (var i = 0; i < days; i++) {
    final d = start.add(Duration(days: i));
    final working = d.weekday <= 5;
    var state = working ? 'PRESENT' : 'OFF';
    if (working && i % 11 == 3) state = 'LATE';
    if (working && i % 17 == 5) state = 'ABSENT';
    if (working && i % 23 == 8) state = 'LEAVE';
    final present = state == 'PRESENT' || state == 'LATE';
    rows.add({
      'date': d.toIso8601String().substring(0, 10),
      'weekday': wd[d.weekday - 1],
      'state': state,
      'scheduledIn': working ? '08:30' : null,
      'scheduledOut': working ? '17:30' : null,
      'checkIn': present ? (state == 'LATE' ? '09:02' : '08:24') : null,
      'checkOut': present ? '17:41' : null,
      'workedMinutes': present ? 517 : 0,
      'lateMinutes': state == 'LATE' ? 32 : 0,
      'overtimeMinutes': present && i % 5 == 0 ? 11 : 0,
      'leaveType': state == 'LEAVE' ? 'Annual' : null,
      'leaveFraction': state == 'LEAVE' ? 1 : null,
      'description': present && i % 3 != 2
          ? (i.isEven
              ? '- Preparing IQA plans for upcoming inspections. - Collecting the Barista students portfolios and checking assessment evidence against the unit standards before the external verifier visit.'
              : 'Weekly sync with the operations team; updated the attendance dashboard.')
          : null,
      'lateReason': state == 'LATE' ? 'Heavy traffic on the ring road near Bole' : null,
      'note': state == 'LATE' ? 'Heavy traffic on the ring road near Bole, delayed by an accident' : null,
    });
  }
  return {
    'id': 'r1',
    'number': 'RPT-000042',
    'periodStart': rows.first['date'],
    'periodEnd': rows.last['date'],
    'remarks': 'Consistent performer. Please keep late arrivals under control.',
    'viewedAt': null,
    'createdAt': '2026-11-30T09:00:00.000Z',
    'createdBy': {'name': 'Selam Admin'},
    'snapshot': {
      'version': 3,
      'generatedAt': '2026-11-30T09:00:00.000Z',
      'period': {'from': rows.first['date'], 'to': rows.last['date'], 'days': days},
      'organization': {'name': 'Jibbl Technologies'},
      'createdBy': {'name': 'Selam Admin'},
      'remarks': 'Consistent performer. Please keep late arrivals under control.',
      'employee': {
        'code': 'WF-0012',
        'firstName': 'Hanna',
        'middleName': 'Girma',
        'lastName': 'Tesfaye',
        'initials': 'HT',
        'email': 'hanna@example.com',
        'phone': '+251 911 000 000',
        'jobTitle': 'Senior Software Engineer',
        'status': 'ACTIVE',
        'department': 'Engineering',
        'office': 'Addis Ababa HQ',
        'officeTimezone': 'Africa/Addis_Ababa',
        'supervisor': 'Dawit Bekele',
        'hireDate': '2022-03-14',
        'service': {'years': 4, 'months': 7, 'label': '4y 7m'},
        'schedule': {'name': 'Standard', 'summary': 'Mon–Fri 08:30–17:30', 'lateGraceMinutes': 10},
      },
      'attendance': {
        'workingDays': 33,
        'presentDays': 29,
        'absentDays': 2,
        'lateDays': 3,
        'holidayDays': 0,
        'leaveDays': 9,
        'leaveFullDays': 8,
        'leaveHalfDays': 2,
        'earlyCheckinMinutes': 1897,
        'missingCheckoutDays': 0,
        'lateMinutes': 96,
        'earlyCheckoutMinutes': 0,
        'overtimeMinutes': 99,
        'workedMinutes': 14993,
        'dayMinutes': 540,
        'attendanceRate': 93.55,
        'approvedLeaves': [
          {'type': 'Annual', 'from': '2026-09-15', 'to': '2026-09-15', 'days': 1, 'daysInRange': 1, 'reason': 'Family event', 'decisionReason': null},
        ],
        'corrections': [
          {'date': '2026-09-22', 'kind': 'REQUEST', 'status': 'APPROVED', 'reason': 'Phone battery died', 'adminNote': 'Verified'},
        ],
      },
      'leave': {
        'annual': {
          'hireDate': '2022-03-14',
          'completedYears': 4,
          'currentYearGrant': 17,
          'carriedIn': 6,
          'entitledTotal': 23,
          'used': 5,
          'pending': 1,
          'expired': 0,
          'available': 17,
          'nextAnniversary': '2027-03-14',
        },
        'byType': [
          {'type': 'Annual', 'code': 'ANNUAL', 'tracksBalance': true, 'takenInRange': 1, 'takenThisYear': 5},
        ],
        'requestsInRange': {'approved': 1, 'pending': 1, 'rejected': 0, 'cancelled': 0},
      },
      'worksheet': rows,
    },
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('parses the report snapshot', () {
    final d = EmployeeReportDetail.fromJson(_fixture());
    expect(d.summary.isNew, isTrue);
    expect(d.snapshot.employee.fullName, 'Hanna Girma Tesfaye');
    expect(d.snapshot.worksheet, hasLength(45));
    expect(d.snapshot.leave.annual?.available, 17);
    expect(d.snapshot.version, 3);
    expect(d.snapshot.attendance.leaveHalfDays, 2);
    expect(d.snapshot.attendance.earlyCheckinMinutes, 1897);
    expect(d.snapshot.attendance.dayMinutes, 540);
    expect(employeeReportFilename(d), 'Hanna_Girma_Tesfaye_2026-09-07_to_2026-10-21_report.pdf');
  });


  test('shows leave values in whole or half days', () {
    expect(fmtDays(11.84), '12');
    expect(fmtDays(4.16), '4');
    expect(fmtDays(20.16), '20');
    expect(fmtDays(8.34), '8.5');
    expect(fmtDays(9), '9');
  });

  test('builds a multi-page PDF', () async {
    final bytes = await buildEmployeeReportPdf(EmployeeReportDetail.fromJson(_fixture()));
    expect(String.fromCharCodes(bytes.sublist(0, 4)), '%PDF');
    final out = Platform.environment['REPORT_PDF_OUT'];
    if (out != null) File('$out/employee-copy.pdf').writeAsBytesSync(bytes);
  });

  test('report notifications open the report, not the evaluation screen', () {
    AppNotification n(String type, String? entity, String? id) => AppNotification.fromJson({
          'id': 'n1',
          'type': type,
          'title': 't',
          'message': 'm',
          'relatedEntityType': entity,
          'relatedEntityId': id,
          'isRead': false,
          'createdAt': '2026-11-30T09:00:00.000Z',
        });
    expect(notificationRoute(n('EMPLOYEE_REPORT_ISSUED', 'EmployeeReport', 'r1')), '/reports/r1');
    expect(notificationRoute(n('EMPLOYEE_REPORT_ISSUED', null, null)), '/reports');
    expect(notificationRoute(n('EVALUATION_OPENED', 'Evaluation', 'e1')), '/evaluations/e1');
  });
}
