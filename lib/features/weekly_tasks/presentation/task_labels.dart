import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme_extension.dart';
import '../data/weekly_task_models.dart';

String statusLabel(BuildContext context, WeeklyTaskStatus s) {
  final l10n = context.l10n;
  return switch (s) {
    WeeklyTaskStatus.planned => l10n.tasksStatusPlanned,
    WeeklyTaskStatus.inProgress => l10n.tasksStatusInProgress,
    WeeklyTaskStatus.done => l10n.tasksStatusDone,
    WeeklyTaskStatus.blocked => l10n.tasksStatusBlocked,
  };
}

IconData statusIcon(WeeklyTaskStatus s) => switch (s) {
  WeeklyTaskStatus.planned => Icons.radio_button_unchecked_rounded,
  WeeklyTaskStatus.inProgress => Icons.timelapse_rounded,
  WeeklyTaskStatus.done => Icons.check_circle_rounded,
  WeeklyTaskStatus.blocked => Icons.block_rounded,
};

/// Same hues as the admin portal: planned amber, in progress blue, done green, blocked red.
Color statusColor(BuildContext context, WeeklyTaskStatus s) {
  final c = context.appColors;
  return switch (s) {
    WeeklyTaskStatus.planned => c.warning,
    WeeklyTaskStatus.inProgress => c.primary,
    WeeklyTaskStatus.done => c.success,
    WeeklyTaskStatus.blocked => c.error,
  };
}

Color statusBackground(BuildContext context, WeeklyTaskStatus s) {
  final c = context.appColors;
  return switch (s) {
    WeeklyTaskStatus.planned => c.warningBg,
    WeeklyTaskStatus.inProgress => c.primary.withValues(alpha: 0.12),
    WeeklyTaskStatus.done => c.successBg,
    WeeklyTaskStatus.blocked => c.errorBg,
  };
}

String priorityLabel(BuildContext context, WeeklyTaskPriority p) {
  final l10n = context.l10n;
  return switch (p) {
    WeeklyTaskPriority.low => l10n.tasksPriorityLow,
    WeeklyTaskPriority.medium => l10n.tasksPriorityMedium,
    WeeklyTaskPriority.high => l10n.tasksPriorityHigh,
  };
}

IconData priorityIcon(WeeklyTaskPriority p) => switch (p) {
  WeeklyTaskPriority.low => Icons.arrow_downward_rounded,
  WeeklyTaskPriority.medium => Icons.remove_rounded,
  WeeklyTaskPriority.high => Icons.arrow_upward_rounded,
};

String logActionLabel(BuildContext context, WeeklyTaskLogAction a) {
  final l10n = context.l10n;
  return switch (a) {
    WeeklyTaskLogAction.created => l10n.tasksLogCreated,
    WeeklyTaskLogAction.updated => l10n.tasksLogUpdated,
    WeeklyTaskLogAction.deleted => l10n.tasksLogDeleted,
    WeeklyTaskLogAction.restored => l10n.tasksLogRestored,
  };
}

String fieldLabel(BuildContext context, String field) {
  final l10n = context.l10n;
  return switch (field) {
    'weekStart' => l10n.tasksFieldWeek,
    'title' => l10n.tasksFieldTitle,
    'description' => l10n.tasksFieldDescription,
    'category' => l10n.tasksFieldCategory,
    'assignees' => l10n.tasksFieldAssignees,
    'status' => l10n.tasksFieldStatus,
    'priority' => l10n.tasksFieldPriority,
    'plannedHours' => l10n.tasksFieldPlannedHours,
    'actualHours' => l10n.tasksFieldActualHours,
    'remarks' => l10n.tasksFieldRemarks,
    _ => field,
  };
}

/// "Dec 14 – 20, 2026" / "Nov 30 – Dec 6, 2026"
String weekDates(DateTime start) {
  final end = TaskDates.addDays(start, 6);
  final range = start.month == end.month
      ? '${DateFormat.MMMd().format(start)} – ${DateFormat.d().format(end)}'
      : '${DateFormat.MMMd().format(start)} – ${DateFormat.MMMd().format(end)}';
  return '$range, ${end.year}';
}

/// "Week 51 · Dec 14 – 20, 2026"
String weekTitle(BuildContext context, DateTime start) =>
    '${context.l10n.tasksWeekNumber(TaskDates.isoWeek(start).number)} · ${weekDates(start)}';

String formatHours(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

/// Compact colored status pill. Tappable when [onTap] is given.
class TaskStatusPill extends StatelessWidget {
  const TaskStatusPill({super.key, required this.status, this.onTap});
  final WeeklyTaskStatus status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fg = statusColor(context, status);
    return Material(
      color: statusBackground(context, status),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(statusIcon(status), size: 14, color: fg),
              const SizedBox(width: 4),
              Text(
                statusLabel(context, status),
                style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 12),
              ),
              if (onTap != null) Icon(Icons.arrow_drop_down_rounded, size: 16, color: fg),
            ],
          ),
        ),
      ),
    );
  }
}

class LatePill extends StatelessWidget {
  const LatePill({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Tooltip(
      message: context.l10n.tasksLateHint,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: c.warningBg, borderRadius: BorderRadius.circular(999)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.schedule_rounded, size: 12, color: c.warning),
            const SizedBox(width: 3),
            Text(
              context.l10n.tasksLate,
              style: TextStyle(color: c.warning, fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
