import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme_extension.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/responsive_content.dart';
import '../../../core/widgets/status_chip.dart';
import '../application/report_controller.dart';
import '../data/report_models.dart';

class ReportsListPage extends ConsumerWidget {
  const ReportsListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(reportListControllerProvider);
    final l10n = context.l10n;
    final colors = context.appColors;

    return Scaffold(
      body: ResponsiveContent(
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => AppErrorView(
            message: e.toString(),
            onRetry: () => ref.read(reportListControllerProvider.notifier).refresh(),
          ),
          data: (page) => RefreshIndicator(
            onRefresh: () => ref.read(reportListControllerProvider.notifier).refresh(),
            child: page.items.isEmpty
                ? ListView(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(32, 120, 32, 0),
                        child: Column(
                          children: [
                            Icon(Icons.description_outlined, size: 48, color: colors.muted),
                            const SizedBox(height: 12),
                            Text(
                              l10n.reportsEmpty,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: colors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: page.items.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, i) => _ReportCard(item: page.items[i]),
                  ),
          ),
        ),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.item});
  final EmployeeReportSummary item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final locale = Localizations.localeOf(context).toString();
    final day = DateFormat.yMMMd(locale);
    DateTime? parse(String key) => DateTime.tryParse(key);
    final from = parse(item.periodStart);
    final to = parse(item.periodEnd);
    final period = from != null && to != null ? '${day.format(from)} – ${day.format(to)}' : '${item.periodStart} – ${item.periodEnd}';

    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push('/reports/${item.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.picture_as_pdf_outlined, color: colors.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(period, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                        ),
                        if (item.isNew) StatusChip(label: l10n.reportNew, kind: StatusKind.warning),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${item.number} · ${l10n.reportFrom(item.createdByName)}',
                      style: TextStyle(color: colors.textSecondary, fontSize: 13),
                    ),
                    Text(
                      DateFormat.yMMMd(locale).add_jm().format(item.createdAt),
                      style: TextStyle(color: colors.textSecondary, fontSize: 12),
                    ),
                    if (item.remarks != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        item.remarks!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: colors.textPrimary, fontSize: 13),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: colors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
