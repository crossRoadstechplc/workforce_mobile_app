import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/widgets/app_error_view.dart';
import '../application/report_controller.dart';
import '../data/report_models.dart';
import '../pdf/employee_report_pdf.dart';

/// Renders the report PDF on device with print and download/share actions.
class ReportDetailPage extends ConsumerStatefulWidget {
  const ReportDetailPage({super.key, required this.id});
  final String id;

  @override
  ConsumerState<ReportDetailPage> createState() => _ReportDetailPageState();
}

class _ReportDetailPageState extends ConsumerState<ReportDetailPage> {
  Future<Uint8List>? _pdf;
  String? _builtFor;

  Future<Uint8List> _bytesFor(EmployeeReportDetail detail) {
    if (_builtFor != detail.summary.id || _pdf == null) {
      _builtFor = detail.summary.id;
      _pdf = buildEmployeeReportPdf(detail);
    }
    return _pdf!;
  }

  Future<void> _print(EmployeeReportDetail detail) async {
    final bytes = await _bytesFor(detail);
    await Printing.layoutPdf(name: employeeReportFilename(detail), onLayout: (_) async => bytes);
  }

  Future<void> _share(EmployeeReportDetail detail) async {
    final bytes = await _bytesFor(detail);
    await Printing.sharePdf(bytes: bytes, filename: employeeReportFilename(detail));
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${context.l10n.reportPdfFailed} $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(reportDetailProvider(widget.id));
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        leading: context.canPop()
            ? IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back_rounded))
            : null,
        title: Text(async.value?.summary.number ?? l10n.navReports),
        actions: [
          if (async.value != null) ...[
            IconButton(
              tooltip: l10n.reportPrint,
              icon: const Icon(Icons.print_outlined),
              onPressed: () => _run(() => _print(async.value!)),
            ),
            IconButton(
              tooltip: l10n.reportDownload,
              icon: const Icon(Icons.download_outlined),
              onPressed: () => _run(() => _share(async.value!)),
            ),
          ],
        ],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => AppErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(reportDetailProvider(widget.id)),
        ),
        data: (detail) => Column(
          children: [
            Expanded(
              child: PdfPreview(
                build: (PdfPageFormat _) => _bytesFor(detail),
                pdfFileName: employeeReportFilename(detail),
                useActions: false,
                canChangeOrientation: false,
                canChangePageFormat: false,
                canDebug: false,
                maxPageWidth: 820,
                loadingWidget: const Center(child: CircularProgressIndicator()),
                onError: (context, error) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text('${l10n.reportPdfFailed} $error', textAlign: TextAlign.center),
                  ),
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _run(() => _print(detail)),
                        icon: const Icon(Icons.print_outlined),
                        label: Text(l10n.reportPrint),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _run(() => _share(detail)),
                        icon: const Icon(Icons.download_outlined),
                        label: Text(l10n.reportDownload),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
