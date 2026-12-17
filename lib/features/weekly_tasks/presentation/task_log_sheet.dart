import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme_extension.dart';
import '../../../core/widgets/app_error_view.dart';
import '../data/weekly_task_models.dart';
import 'task_labels.dart';

/// Bottom sheet with the employee's own change log for the selected week.
Future<void> showTaskLogSheet(
  BuildContext context, {
  required String periodLabel,
  required Future<List<WeeklyTaskLogEntry>> Function() load,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scroll) => _TaskLogBody(periodLabel: periodLabel, load: load, scroll: scroll),
    ),
  );
}

class _TaskLogBody extends StatefulWidget {
  const _TaskLogBody({required this.periodLabel, required this.load, required this.scroll});
  final String periodLabel;
  final Future<List<WeeklyTaskLogEntry>> Function() load;
  final ScrollController scroll;

  @override
  State<_TaskLogBody> createState() => _TaskLogBodyState();
}

class _TaskLogBodyState extends State<_TaskLogBody> {
  late Future<List<WeeklyTaskLogEntry>> future = widget.load();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.tasksActivityLog,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                '${widget.periodLabel} · ${l10n.tasksLogSubtitle}',
                style: TextStyle(color: colors.textSecondary, fontSize: 13),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: FutureBuilder<List<WeeklyTaskLogEntry>>(
            future: future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return AppErrorView(
                  message: snap.error.toString(),
                  onRetry: () => setState(() => future = widget.load()),
                );
              }
              final items = snap.data ?? const [];
              if (items.isEmpty) {
                return Center(
                  child: Text(l10n.tasksLogEmpty, style: TextStyle(color: colors.textSecondary)),
                );
              }
              return ListView.builder(
                controller: widget.scroll,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                itemCount: items.length,
                itemBuilder: (context, i) => _LogTile(entry: items[i], last: i == items.length - 1),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _LogTile extends StatelessWidget {
  const _LogTile({required this.entry, required this.last});
  final WeeklyTaskLogEntry entry;
  final bool last;

  Color _actionColor(BuildContext context) {
    final c = context.appColors;
    return switch (entry.action) {
      WeeklyTaskLogAction.created => c.success,
      WeeklyTaskLogAction.updated => c.primary,
      WeeklyTaskLogAction.deleted => c.error,
      WeeklyTaskLogAction.restored => c.warning,
    };
  }

  String _value(BuildContext context, String field, Object? v) {
    if (v == null || (v is String && v.isEmpty)) return '—';
    switch (field) {
      case 'status':
        return statusLabel(context, WeeklyTaskStatus.parse(v));
      case 'priority':
        return priorityLabel(context, WeeklyTaskPriority.parse(v));
      case 'weekStart':
        return weekTitle(context, TaskDates.parse(v.toString()));
      case 'plannedHours':
      case 'actualHours':
        return '$v h';
    }
    final s = v.toString();
    return s.length > 60 ? '${s.substring(0, 60)}…' : s;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final color = _actionColor(context);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 20,
            child: Column(
              children: [
                const SizedBox(height: 4),
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                if (!last) Expanded(child: Container(width: 1.5, color: colors.border)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        logActionLabel(context, entry.action),
                        style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                      Text(entry.taskTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      DateFormat.yMMMd().add_jm().format(entry.createdAt),
                      if (entry.isSubtask && (entry.parentTitle ?? '').isNotEmpty)
                        context.l10n.tasksLogSubtaskOf(entry.parentTitle!),
                    ].join(' · '),
                    style: TextStyle(color: colors.textSecondary, fontSize: 12),
                  ),
                  if (entry.changes.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: colors.muted, borderRadius: BorderRadius.circular(10)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final c in entry.changes)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Text.rich(
                                TextSpan(
                                  style: const TextStyle(fontSize: 12),
                                  children: [
                                    TextSpan(
                                      text: '${fieldLabel(context, c.field)}: ',
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                    TextSpan(
                                      text: _value(context, c.field, c.from),
                                      style: TextStyle(
                                        color: colors.textSecondary,
                                        decoration: TextDecoration.lineThrough,
                                      ),
                                    ),
                                    const TextSpan(text: '  →  '),
                                    TextSpan(
                                      text: _value(context, c.field, c.to),
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
