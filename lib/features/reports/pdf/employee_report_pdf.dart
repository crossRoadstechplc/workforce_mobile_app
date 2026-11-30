import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../data/report_models.dart';

/// Employee copy of the report PDF (A4). Mirrors the admin renderer in
/// workforce_admin_portal/src/lib/reports/employee-report-pdf.ts — keep both layouts in sync.
/// The employee copy never contains admin private notes.

const _logoAsset = 'assets/brand/report-logo.png';

/// "Prepared by" on every report (matches REPORT_PREPARER in the backend snapshot).
const reportPreparer = 'Workforce System';

const _text = PdfColor.fromInt(0xFF0F172A);
const _body = PdfColor.fromInt(0xFF334155);
const _muted = PdfColor.fromInt(0xFF64748B);
const _subtle = PdfColor.fromInt(0xFF94A3B8);
const _border = PdfColor.fromInt(0xFFE2E8F0);
const _hairline = PdfColor.fromInt(0xFFF1F5F9);
const _fill = PdfColor.fromInt(0xFFF8FAFC);
const _primary = PdfColor.fromInt(0xFF2563EB);

class _Tone {
  const _Tone(this.fg, this.bg);
  final PdfColor fg;
  final PdfColor bg;
}

const _toneDefault = _Tone(_text, _fill);
const _tonePrimary = _Tone(_primary, PdfColor.fromInt(0xFFEFF6FF));
const _toneSuccess = _Tone(PdfColor.fromInt(0xFF16A34A), PdfColor.fromInt(0xFFF0FDF4));
const _toneWarning = _Tone(PdfColor.fromInt(0xFFB45309), PdfColor.fromInt(0xFFFFFBEB));
const _toneDanger = _Tone(PdfColor.fromInt(0xFFDC2626), PdfColor.fromInt(0xFFFEF2F2));
const _toneNeutral = _Tone(_muted, _hairline);

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

String fmtDate(String? key) {
  if (key == null || key.length < 10) return '—';
  final p = key.substring(0, 10).split('-');
  return '${p[2]} ${_months[int.parse(p[1]) - 1]} ${p[0]}';
}

String _fmtShort(String key) {
  final p = key.split('-');
  return '${p[2]} ${_months[int.parse(p[1]) - 1]}';
}

String fmtMinutes(int min) {
  if (min <= 0) return '—';
  final h = min ~/ 60;
  final m = min % 60;
  return h > 0 ? '${h}h ${m.toString().padLeft(2, '0')}m' : '${m}m';
}

/// Leave / day values in whole or half days. Ledger balances can hold schedule-weighted fractions
/// (e.g. 11.84); they are rounded to the nearest half day for display.
String fmtDays(double n) {
  final half = (n * 2).round() / 2;
  return half == half.roundToDouble() ? half.toInt().toString() : half.toStringAsFixed(1);
}

String _fmtPercent(double n) => n == n.roundToDouble() ? n.toInt().toString() : n.toStringAsFixed(2).replaceFirst(RegExp(r'0$'), '');

/// `First_Middle_Last_<from>_to_<to>_report.pdf`
String employeeReportFilename(EmployeeReportDetail d) {
  final e = d.snapshot.employee;
  final name = [e.firstName, e.middleName, e.lastName]
      .whereType<String>()
      .where((x) => x.isNotEmpty)
      .join('_')
      .replaceAll(RegExp(r'[<>:"/\\|?*\s]+'), '_');
  return '${name}_${d.snapshot.from}_to_${d.snapshot.to}_report.pdf';
}

/// Fonts: bundled Roboto (works offline, full Latin punctuation) with Noto Sans Ethiopic as a
/// fallback for Amharic names. The Ethiopic font is fetched once and cached by `printing`;
/// when offline the report still renders, only Ethiopic glyphs are missing.
Future<pw.ThemeData> _theme() async {
  Future<pw.Font> bundled(String file) async => pw.Font.ttf(await rootBundle.load('assets/fonts/report/$file'));
  final base = await bundled('Roboto-Regular.ttf');
  final bold = await bundled('Roboto-Bold.ttf');
  var fallback = <pw.Font>[];
  try {
    fallback = await Future.wait([PdfGoogleFonts.notoSansEthiopicRegular(), PdfGoogleFonts.notoSansEthiopicBold()])
        .timeout(const Duration(seconds: 6));
  } catch (_) {
    // Offline: keep Roboto only.
  }
  return pw.ThemeData.withFont(base: base, bold: bold, fontFallback: fallback);
}

Future<pw.MemoryImage?> _logo() async {
  try {
    final bytes = await rootBundle.load(_logoAsset);
    return pw.MemoryImage(bytes.buffer.asUint8List());
  } catch (_) {
    return null;
  }
}

Future<Uint8List> buildEmployeeReportPdf(EmployeeReportDetail detail) async {
  final s = detail.snapshot;
  final theme = await _theme();
  final logo = await _logo();
  final doc = pw.Document(title: '${detail.summary.number} ${s.employee.fullName}', author: s.organizationName);

  doc.addPage(
    pw.MultiPage(
      theme: theme,
      pageFormat: PdfPageFormat.a4.copyWith(
        marginLeft: 12 * PdfPageFormat.mm,
        marginRight: 12 * PdfPageFormat.mm,
        marginTop: 12 * PdfPageFormat.mm,
        marginBottom: 10 * PdfPageFormat.mm,
      ),
      footer: (ctx) => _footer(ctx, detail),
      build: (ctx) => [
        _header(detail, logo),
        pw.SizedBox(height: 10),
        _identity(s),
        pw.SizedBox(height: 8),
        ..._attendanceBox(s),
        pw.SizedBox(height: 10),
        ..._leaveBox(s),
        if (s.remarks != null) ...[pw.SizedBox(height: 10), ..._remarksBox(s)],
        pw.SizedBox(height: 12),
        ..._worksheet(s),
        pw.SizedBox(height: 10),
        ..._attendanceDetails(s),
        _signatures(s),
      ],
    ),
  );
  return doc.save();
}

// ---------- building blocks ----------

pw.TextStyle _st(double size, {bool bold = false, PdfColor color = _text, double spacing = 0}) =>
    pw.TextStyle(fontSize: size, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal, color: color, letterSpacing: spacing);

pw.Widget _header(EmployeeReportDetail d, pw.MemoryImage? logo) {
  final s = d.snapshot;
  return pw.Container(
    padding: const pw.EdgeInsets.only(bottom: 8),
    decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: _primary, width: 1.6))),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        if (logo != null) ...[pw.Image(logo, width: 40, height: 40), pw.SizedBox(width: 6)],
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.SizedBox(height: 4),
              pw.Text(s.organizationName, style: _st(12, bold: true), maxLines: 1),
              pw.SizedBox(height: 2),
              pw.Text('Workforce · Employee performance & attendance', style: _st(7, color: _muted)),
            ],
          ),
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.SizedBox(height: 4),
            pw.Text('EMPLOYEE REPORT', style: _st(13, bold: true, color: _primary, spacing: 0.8)),
            pw.SizedBox(height: 2),
            pw.Text('${d.summary.number} · Generated ${fmtDate(s.generatedAt)} by $reportPreparer', style: _st(7, color: _muted)),
            pw.SizedBox(height: 2),
            pw.Text('Period: ${fmtDate(s.from)} – ${fmtDate(s.to)} (${s.days} days)', style: _st(7.2, bold: true, color: _body)),
          ],
        ),
      ],
    ),
  );
}

pw.Widget _identity(ReportSnapshot s) {
  final e = s.employee;
  final statusTone = e.status == 'ACTIVE' ? _toneSuccess : _toneNeutral;
  final schedule = [e.scheduleName, e.scheduleSummary].whereType<String>().join(' · ');
  // (label, value, column span) laid out on a 4-column grid; the schedule gets two columns.
  final items = <(String, String?, int)>[
    ('Employee code', e.code, 1),
    ('Office', e.office, 1),
    ('Department', e.department, 1),
    ('Job title', e.jobTitle, 1),
    (e.lateGraceMinutes == null ? 'Schedule' : 'Schedule · ${e.lateGraceMinutes} min late grace', schedule.isEmpty ? null : schedule, 2),
    ('Supervisor', e.supervisor, 1),
    ('Hire date', fmtDate(e.hireDate), 1),
    ('Years of service', e.serviceLabel, 1),
    ('Email', e.email, 1),
    ('Phone', e.phone, 1),
    ('Timezone', e.officeTimezone, 1),
  ];
  final gridRows = <List<(String, String?, int)>>[];
  var used = 4;
  for (final item in items) {
    if (used + item.$3 > 4) {
      gridRows.add([]);
      used = 0;
    }
    gridRows.last.add(item);
    used += item.$3;
  }
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Row(
        children: [
          pw.Container(
            width: 40,
            height: 40,
            alignment: pw.Alignment.center,
            decoration: pw.BoxDecoration(color: _tonePrimary.bg, shape: pw.BoxShape.circle),
            child: pw.Text(e.initials, style: _st(11, bold: true, color: _primary)),
          ),
          pw.SizedBox(width: 10),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(e.fullName, style: _st(16, bold: true), maxLines: 1),
                pw.SizedBox(height: 2),
                pw.Text(
                  [e.jobTitle, e.department, e.office].whereType<String>().join(' · '),
                  style: _st(8.2, color: _muted),
                  maxLines: 1,
                ),
              ],
            ),
          ),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
            decoration: pw.BoxDecoration(color: statusTone.bg, borderRadius: pw.BorderRadius.circular(7)),
            child: pw.Text(e.status, style: _st(6.6, bold: true, color: statusTone.fg)),
          ),
        ],
      ),
      pw.SizedBox(height: 8),
      for (final row in gridRows)
        pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 5),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              for (final (label, value, span) in row)
                pw.Expanded(
                  flex: span,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(label.toUpperCase(), style: _st(5.8, bold: true, color: _subtle, spacing: 0.4)),
                      pw.SizedBox(height: 1.5),
                      pw.Text((value == null || value.trim().isEmpty) ? '—' : value, style: _st(8), maxLines: 1),
                    ],
                  ),
                ),
            ],
          ),
        ),
    ],
  );
}

const _side = pw.BorderSide(color: _border, width: 0.7);

/// Box title strip. Boxes are built from segments so long tables can span pages.
pw.Widget _boxHeader(String title, {String? subtitle, PdfColor accent = _primary}) => pw.Container(
      padding: const pw.EdgeInsets.fromLTRB(7, 5, 8, 5),
      decoration: const pw.BoxDecoration(
        color: _fill,
        border: pw.Border(top: _side, left: _side, right: _side, bottom: _side),
      ),
      child: pw.Row(
        children: [
          pw.Container(width: 2.5, height: 9, color: accent),
          pw.SizedBox(width: 5),
          pw.Expanded(child: pw.Text(title.toUpperCase(), style: _st(8, bold: true, spacing: 0.6))),
          if (subtitle != null) pw.Text(subtitle, style: _st(6.8, color: _muted)),
        ],
      ),
    );

pw.Widget _boxBody(pw.Widget child, {bool last = false}) => pw.Container(
      width: double.infinity,
      padding: pw.EdgeInsets.fromLTRB(8, 6, 8, last ? 8 : 2),
      decoration: pw.BoxDecoration(
        border: pw.Border(left: _side, right: _side, bottom: last ? _side : pw.BorderSide.none),
      ),
      child: child,
    );

pw.Widget _boxEnd() => _boxBody(pw.SizedBox(height: 0), last: true);

class _Stat {
  const _Stat(this.label, this.value, {this.sub, this.tone = _toneDefault});
  final String label;
  final String value;
  final String? sub;
  final _Tone tone;
}

pw.Widget _statGrid(List<_Stat> items, int cols) {
  final rows = <pw.Widget>[];
  for (var i = 0; i < items.length; i += cols) {
    final slice = items.sublist(i, (i + cols).clamp(0, items.length));
    rows.add(
      pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 5),
        child: pw.Row(
          children: [
            for (var c = 0; c < cols; c++) ...[
              if (c > 0) pw.SizedBox(width: 5),
              pw.Expanded(
                child: c < slice.length
                    ? pw.Container(
                        height: 37,
                        padding: const pw.EdgeInsets.fromLTRB(5, 4, 4, 2),
                        decoration: pw.BoxDecoration(color: slice[c].tone.bg, borderRadius: pw.BorderRadius.circular(3.4)),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(slice[c].label.toUpperCase(), style: _st(5.6, bold: true, color: _muted, spacing: 0.3), maxLines: 1),
                            pw.SizedBox(height: 2),
                            pw.Text(slice[c].value, style: _st(10.5, bold: true, color: slice[c].tone.fg), maxLines: 1),
                            if (slice[c].sub != null) pw.Text(slice[c].sub!, style: _st(5.8, color: _muted), maxLines: 1),
                          ],
                        ),
                      )
                    : pw.SizedBox(),
              ),
            ],
          ],
        ),
      ),
    );
  }
  return pw.Column(children: rows);
}

pw.Widget _subheading(String text, {String? right}) => pw.Padding(
      padding: const pw.EdgeInsets.only(top: 3, bottom: 3),
      child: pw.Row(
        children: [
          pw.Expanded(child: pw.Text(text, style: _st(7.2, bold: true, color: _body))),
          if (right != null) pw.Text(right, style: _st(6.5, color: _muted)),
        ],
      ),
    );

pw.Widget _mutedLine(String text) => pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Text(text, style: _st(7, color: _subtle)),
    );

class _Col {
  const _Col(this.header, this.flex, {this.align = pw.TextAlign.left, this.fixed});
  final String header;
  final double flex;
  final double? fixed;
  final pw.TextAlign align;
}

/// Dense table. `boxed` adds the box side borders so it continues a box across pages.
pw.Widget _table(
  List<_Col> cols,
  List<List<String>> rows, {
  double fontSize = 7,
  bool boxed = true,
  _Tone? Function(int row, int col)? pill,
  PdfColor? Function(int row)? rowColor,
  PdfColor? Function(int row, int col)? cellColor,
  List<String>? footer,
  int maxLines = 3,
}) {
  pw.Widget cell(String text, _Col c, {bool header = false, bool bold = false, PdfColor? color, _Tone? tone}) {
    if (tone != null && text.isNotEmpty) {
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 3, vertical: 1.6),
        child: pw.Row(children: [
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 3, vertical: 0.6),
            decoration: pw.BoxDecoration(color: tone.bg, borderRadius: pw.BorderRadius.circular(2.4)),
            child: pw.Text(text, style: _st(fontSize - 0.6, bold: true, color: tone.fg), maxLines: 1),
          ),
        ]),
      );
    }
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 3.5, vertical: 2.2),
      child: pw.Text(
        header ? text.toUpperCase() : text,
        textAlign: c.align,
        maxLines: header ? 1 : maxLines,
        style: header ? _st(fontSize - 0.8, bold: true, color: _muted, spacing: 0.3) : _st(fontSize, bold: bold, color: color ?? _text),
      ),
    );
  }

  final widths = <int, pw.TableColumnWidth>{
    for (var i = 0; i < cols.length; i++)
      i: cols[i].fixed != null ? pw.FixedColumnWidth(cols[i].fixed!) : pw.FlexColumnWidth(cols[i].flex),
  };

  return pw.Table(
    columnWidths: widths,
    border: pw.TableBorder(
      left: boxed ? _side : pw.BorderSide.none,
      right: boxed ? _side : pw.BorderSide.none,
      horizontalInside: const pw.BorderSide(color: _hairline, width: 0.5),
    ),
    children: [
      pw.TableRow(
        repeat: true,
        decoration: const pw.BoxDecoration(color: _hairline),
        children: [for (final c in cols) cell(c.header, c, header: true)],
      ),
      for (var r = 0; r < rows.length; r++)
        pw.TableRow(
          decoration: r.isOdd ? const pw.BoxDecoration(color: _fill) : null,
          verticalAlignment: pw.TableCellVerticalAlignment.middle,
          children: [
            for (var c = 0; c < cols.length; c++)
              cell(rows[r][c], cols[c], color: cellColor?.call(r, c) ?? rowColor?.call(r), tone: pill?.call(r, c)),
          ],
        ),
      if (footer != null)
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: _fill),
          children: [for (var c = 0; c < cols.length; c++) cell(footer[c], cols[c], bold: true)],
        ),
    ],
  );
}

// ---------- sections ----------

List<pw.Widget> _attendanceBox(ReportSnapshot s) {
  final a = s.attendance;
  return [
    _boxHeader('Attendance', subtitle: '${fmtDate(s.from)} – ${fmtDate(s.to)}'),
    _boxBody(_statGrid([
      _Stat('Working days', '${a.workingDays}'),
      _Stat('Present', '${a.presentDays}', tone: _toneSuccess),
      _Stat('Absent', '${a.absentDays}', tone: a.absentDays > 0 ? _toneDanger : _toneDefault),
      _Stat('Late', '${a.lateDays} d', sub: fmtMinutes(a.lateMinutes), tone: a.lateDays > 0 ? _toneWarning : _toneDefault),
      _Stat('Attendance', a.attendanceRate == null ? '—' : '${_fmtPercent(a.attendanceRate!)}%',
          sub: 'by absent & late', tone: _tonePrimary),
      _Stat('Leave days', fmtDays(a.leaveDays),
          sub: a.leaveHalfDays > 0 ? '${a.leaveFullDays} full · ${a.leaveHalfDays} half' : null),
      _Stat('Holidays', '${a.holidayDays}'),
      _Stat('Early check-in', a.earlyCheckinMinutes == null ? '—' : fmtMinutes(a.earlyCheckinMinutes!),
          sub: 'before scheduled start', tone: (a.earlyCheckinMinutes ?? 0) > 0 ? _tonePrimary : _toneDefault),
      _Stat('Early checkout', fmtMinutes(a.earlyCheckoutMinutes), sub: 'before scheduled end'),
      _Stat('No checkout', '${a.missingCheckoutDays}', tone: a.missingCheckoutDays > 0 ? _toneWarning : _toneDefault),
      _Stat('Corrections', '${a.corrections.length}'),
    ], 6)),
    _boxBody(_subheading('Approved leave', right: a.approvedLeaves.isEmpty ? null : '${a.approvedLeaves.length} request(s)')),
    if (a.approvedLeaves.isEmpty)
      _boxBody(_mutedLine('No approved leave in this period.'))
    else
      _table(
        const [_Col('Type', 1.3), _Col('Dates', 1.9), _Col('Days', 0.6, align: pw.TextAlign.right), _Col('In period', 0.8, align: pw.TextAlign.right), _Col('Reason', 3.4)],
        [
          for (final l in a.approvedLeaves)
            [
              l.type,
              l.from == l.to ? fmtDate(l.from) : '${_fmtShort(l.from)} – ${fmtDate(l.to)}',
              fmtDays(l.days),
              fmtDays(l.daysInRange),
              [l.reason, if (l.decisionReason != null) 'Admin: ${l.decisionReason}'].join(' — '),
            ],
        ],
      ),
    _boxBody(_subheading('Attendance corrections', right: a.corrections.isEmpty ? null : '${a.corrections.length} item(s)')),
    if (a.corrections.isEmpty)
      _boxBody(_mutedLine('No corrections in this period.'))
    else
      _table(
        const [_Col('Date', 1.1), _Col('Kind', 1.1), _Col('Status', 1), _Col('Reason', 3), _Col('Admin note', 2)],
        [
          for (final c in a.corrections)
            [
              fmtDate(c.date),
              c.kind == 'ADMIN_EDIT' ? 'Admin edit' : 'Request',
              c.status.isEmpty ? '' : c.status[0] + c.status.substring(1).toLowerCase(),
              c.reason.isEmpty ? '—' : c.reason,
              c.adminNote ?? '',
            ],
        ],
        pill: (r, c) {
          if (c != 2) return null;
          final st = a.corrections[r].status;
          return st == 'APPROVED' || st == 'APPLIED' ? _toneSuccess : st == 'REJECTED' ? _toneDanger : _toneWarning;
        },
      ),
    _boxEnd(),
  ];
}

List<pw.Widget> _leaveBox(ReportSnapshot s) {
  final lv = s.leave;
  final b = lv.annual;
  final year = s.to.length >= 4 ? s.to.substring(0, 4) : '';
  return [
    _boxHeader('Leave', subtitle: b == null ? null : 'Annual leave balance as of ${fmtDate(s.generatedAt)}'),
    if (b != null)
      _boxBody(_statGrid([
        _Stat('Service', s.employee.serviceLabel, sub: '${b.completedYears} full year(s)'),
        _Stat('Year grant', fmtDays(b.currentYearGrant)),
        _Stat('Carried in', fmtDays(b.carriedIn)),
        _Stat('Used', fmtDays(b.used)),
        _Stat('Pending', fmtDays(b.pending), tone: b.pending > 0 ? _toneWarning : _toneDefault),
        _Stat('Net available', fmtDays(b.available), tone: _toneSuccess),
      ], 6))
    else
      _boxBody(_mutedLine('Annual leave balance is not available.')),
    _boxBody(_subheading('Leave taken by type',
        right: 'Requests in period: ${lv.approved} approved · ${lv.pending} pending · ${lv.rejected} rejected')),
    if (lv.byType.isEmpty)
      _boxBody(_mutedLine('No approved leave in $year.'))
    else
      _table(
        [
          const _Col('Leave type', 3),
          const _Col('Taken in period', 1.4, align: pw.TextAlign.right),
          _Col('Taken in $year', 1.4, align: pw.TextAlign.right),
          const _Col('Balance tracked', 1.4, align: pw.TextAlign.center),
        ],
        [
          for (final t in lv.byType) [t.type, fmtDays(t.takenInRange), fmtDays(t.takenThisYear), t.tracksBalance ? 'Yes' : 'No'],
        ],
      ),
    _boxEnd(),
  ];
}

List<pw.Widget> _remarksBox(ReportSnapshot s) => [
      _boxHeader('Admin remarks', subtitle: s.createdByName),
      _boxBody(pw.Text(s.remarks ?? '', style: _st(7.8)), last: true),
    ];

pw.Widget _sectionHeading(String title, [List<(String, _Tone)> legend = const []]) => pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        children: [
          pw.Expanded(child: pw.Text(title, style: _st(8, bold: true, spacing: 0.6))),
          for (final (label, tone) in legend) ...[
            pw.Container(width: 4.5, height: 4.5, decoration: pw.BoxDecoration(color: tone.fg, shape: pw.BoxShape.circle)),
            pw.SizedBox(width: 2.5),
            pw.Text(label, style: _st(6.3, color: _muted)),
            pw.SizedBox(width: 7),
          ],
        ],
      ),
    );

/// Label shown in the description cell on days without a check-in.
(String, _Tone)? _absenceLabel(WorksheetRow r) {
  if (r.checkIn != null) return null;
  if (r.state == 'ABSENT') return ('Absent', _toneDanger);
  if (r.state == 'LEAVE') {
    final half = r.leaveSession != null ? r.leaveSession != 'FULL' : (r.leaveFraction != null && r.leaveFraction! < 1);
    final part = half ? ' (half day)' : '';
    return ('${r.leaveType ?? 'Approved'} leave$part', _tonePrimary);
  }
  if (r.state == 'HOLIDAY') return ('Holiday', _toneNeutral);
  return null;
}

/// Worksheet text; v1 snapshots had no description, so they fall back to the day note.
String? _descriptionOf(ReportSnapshot s, WorksheetRow r) => s.version >= 2 ? r.description : (r.description ?? r.note);

/// Date · Day · In · Out · Description. Weekends / off days without a check-in are left out.
List<pw.Widget> _worksheet(ReportSnapshot s) {
  final rows = s.worksheet.where((r) => !(r.state == 'OFF' && r.checkIn == null)).toList();
  return [
    _sectionHeading('DAILY WORKSHEET', const [('Absent', _toneDanger), ('Leave', _tonePrimary), ('Holiday', _toneNeutral)]),
    if (rows.isEmpty)
      _mutedLine('No working days in this period.')
    else
      _table(
        const [
          _Col('Date', 0, fixed: 50),
          _Col('Day', 0, fixed: 28),
          _Col('In', 0, fixed: 34),
          _Col('Out', 0, fixed: 34),
          _Col('Description', 1),
        ],
        [
          for (final r in rows)
            [
              _fmtShort(r.date),
              r.weekday,
              r.checkIn ?? '',
              r.checkOut ?? (r.checkIn != null ? '—' : ''),
              _absenceLabel(r)?.$1 ?? _descriptionOf(s, r) ?? 'No worksheet submitted',
            ],
        ],
        fontSize: 7,
        boxed: false,
        maxLines: 6,
        pill: (i, c) => c == 4 ? _absenceLabel(rows[i])?.$2 : null,
        cellColor: (i, c) => c == 4 && _absenceLabel(rows[i]) == null && _descriptionOf(s, rows[i]) == null ? _subtle : null,
      ),
  ];
}

/// Late arrivals, absences and missing checkouts listed day by day, at the end of the report.
List<pw.Widget> _attendanceDetails(ReportSnapshot s) {
  String sched(WorksheetRow r) => r.scheduledIn != null && r.scheduledOut != null ? '${r.scheduledIn}–${r.scheduledOut}' : '—';
  final late = s.worksheet.where((r) => r.lateMinutes > 0).toList();
  final absent = s.worksheet.where((r) => r.state == 'ABSENT').toList();
  final noCheckout = s.worksheet.where((r) => r.state == 'MISSING_CHECKOUT' || r.state == 'OPEN').toList();
  return [
    _sectionHeading('ATTENDANCE DETAILS'),
    _subheading('Late arrivals',
        right: late.isEmpty ? null : '${late.length} day(s) · ${fmtMinutes(s.attendance.lateMinutes)} total'),
    if (late.isEmpty)
      _mutedLine('None in this period.')
    else
      _table(
        const [
          _Col('Date', 0, fixed: 62),
          _Col('Day', 0, fixed: 28),
          _Col('Scheduled', 0, fixed: 62),
          _Col('Check-in', 0, fixed: 45),
          _Col('Late', 0, fixed: 40, align: pw.TextAlign.right),
          _Col('Reason', 1),
        ],
        [
          for (final r in late)
            [fmtDate(r.date), r.weekday, sched(r), r.checkIn ?? '—', fmtMinutes(r.lateMinutes), r.lateReason ?? r.note ?? '—'],
        ],
        boxed: false,
        cellColor: (i, c) => c == 4 ? _toneWarning.fg : null,
      ),
    _subheading('Absences', right: absent.isEmpty ? null : '${absent.length} day(s)'),
    if (absent.isEmpty)
      _mutedLine('None in this period.')
    else
      _table(
        const [_Col('Date', 0, fixed: 62), _Col('Day', 0, fixed: 28), _Col('Scheduled', 0, fixed: 62), _Col('Note', 1)],
        [
          for (final r in absent) [fmtDate(r.date), r.weekday, sched(r), 'Not checked in, no approved leave'],
        ],
        boxed: false,
        cellColor: (i, c) => c == 3 ? _toneDanger.fg : null,
      ),
    _subheading('No checkout', right: noCheckout.isEmpty ? null : '${noCheckout.length} day(s)'),
    if (noCheckout.isEmpty)
      _mutedLine('None in this period.')
    else
      _table(
        const [_Col('Date', 0, fixed: 62), _Col('Day', 0, fixed: 28), _Col('Check-in', 0, fixed: 45), _Col('Note', 1)],
        [
          for (final r in noCheckout)
            [fmtDate(r.date), r.weekday, r.checkIn ?? '—', r.state == 'OPEN' ? 'Still checked in' : 'Checkout not recorded'],
        ],
        boxed: false,
      ),
  ];
}

pw.Widget _signatures(ReportSnapshot s) {
  pw.Widget sig(String role, String name) => pw.Expanded(
        child: pw.Container(
          padding: const pw.EdgeInsets.only(top: 4),
          decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: _subtle, width: 0.7))),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(role.toUpperCase(), style: _st(6.8, bold: true, color: _muted, spacing: 0.4)),
                    pw.SizedBox(height: 3),
                    pw.Text(name, style: _st(8)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
  return pw.Padding(
    padding: const pw.EdgeInsets.only(top: 28),
    child: pw.Row(children: [
      sig('Prepared by', reportPreparer),
      pw.SizedBox(width: 28),
      sig('Employee acknowledgement', '${s.employee.firstName} ${s.employee.lastName}'),
    ]),
  );
}

pw.Widget _footer(pw.Context ctx, EmployeeReportDetail d) {
  final s = d.snapshot;
  return pw.Container(
    margin: const pw.EdgeInsets.only(top: 8),
    padding: const pw.EdgeInsets.only(top: 4),
    decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: _border, width: 0.6))),
    child: pw.Row(
      children: [
        pw.Expanded(
          child: pw.Text(
            '${s.organizationName} · ${d.summary.number} · ${s.employee.firstName} ${s.employee.lastName} · Confidential',
            style: _st(6.3, color: _muted),
            maxLines: 1,
          ),
        ),
        pw.Text('Page ${ctx.pageNumber} of ${ctx.pagesCount}', style: _st(6.3, color: _muted)),
      ],
    ),
  );
}
