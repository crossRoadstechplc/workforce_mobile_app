import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme_extension.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/responsive_content.dart';
import '../application/weekly_task_controller.dart';
import '../data/weekly_task_models.dart';
import 'meeting_review.dart';
import 'week_sheet.dart';
import 'task_labels.dart';
import 'week_picker_sheet.dart';

/// Direct supervisor: one direct report's week (read-only) and the weekly meeting review.
class TeamMemberWeekPage extends ConsumerStatefulWidget {
  const TeamMemberWeekPage({super.key, required this.employeeId, this.initialWeek});
  final String employeeId;
  final DateTime? initialWeek;

  @override
  ConsumerState<TeamMemberWeekPage> createState() => _TeamMemberWeekPageState();
}

class _TeamMemberWeekPageState extends ConsumerState<TeamMemberWeekPage> {
  late DateTime weekStart = TaskDates.weekStart(widget.initialWeek ?? DateTime.now());
  bool saving = false;

  (String, DateTime) get _key => (widget.employeeId, weekStart);

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickWeek() async {
    final picked = await showWeekPickerSheet(context, selected: weekStart);
    if (picked != null) setState(() => weekStart = picked);
  }

  Future<void> _review(WeeklyTaskWeek week) async {
    final result = await showMeetingReviewSheet(
      context,
      employeeName: week.employeeName ?? '',
      weekStart: weekStart,
      review: week.review,
    );
    if (result == null || !mounted) return;
    final l10n = context.l10n;
    final repo = ref.read(weeklyTaskRepositoryProvider);
    setState(() => saving = true);
    try {
      switch (result) {
        case ReviewSave(:final status, :final generalNote, :final privateNote):
          await repo.saveReview(
            widget.employeeId,
            weekStart: weekStart,
            status: status,
            generalNote: generalNote,
            privateNote: privateNote,
          );
          _snack(l10n.tasksReviewSaved);
        case ReviewClear():
          await repo.clearReview(widget.employeeId, weekStart);
          _snack(l10n.tasksReviewCleared);
      }
      ref.invalidate(teamMemberWeekProvider(_key));
      ref.invalidate(teamWeekProvider(weekStart));
    } catch (e) {
      _snack(e.toString());
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(teamMemberWeekProvider(_key));
    final l10n = context.l10n;
    final colors = context.appColors;
    final week = TaskDates.isoWeek(weekStart);

    return Scaffold(
      body: ResponsiveContent(
        maxWidth: 900,
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(teamMemberWeekProvider(_key).future),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              Text(
                async.value?.employeeName ?? '',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: _pickWeek,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.tasksWeekNumber(week.number),
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              Text(weekDates(weekStart), style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                            ],
                          ),
                        ),
                        Icon(Icons.arrow_drop_down_rounded, color: colors.textSecondary),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ...async.when(
                skipLoadingOnRefresh: true,
                loading: () => [
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
                error: (e, _) => [
                  AppErrorView(message: e.toString(), onRetry: () => ref.invalidate(teamMemberWeekProvider(_key))),
                ],
                data: (data) {
                  final tasks = nestWeeklyTasks(data.items);
                  final s = data.summary;
                  return [
                    MeetingReviewCard(review: data.review, onEdit: saving ? null : () => _review(data)),
                    if (saving) const LinearProgressIndicator(minHeight: 2),
                    const SizedBox(height: 12),
                    if (s.total > 0)
                      Padding(
                        padding: const EdgeInsets.only(left: 4, bottom: 8),
                        child: Text(
                          [
                            '${s.total} ${l10n.tasksSummaryTasks.toLowerCase()}',
                            '${s.count(WeeklyTaskStatus.done)} ${l10n.tasksStatusDone.toLowerCase()}',
                            if (s.subtasksTotal > 0)
                              '${l10n.tasksSubtasks}: ${l10n.tasksSubtasksDone(s.subtasksDone, s.subtasksTotal)}',
                            '${s.completionRate}%',
                          ].join(' · '),
                          style: TextStyle(color: colors.textSecondary, fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                      ),
                    if (tasks.isEmpty)
                      AppCard(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: Center(
                            child: Text(l10n.tasksTeamSheetEmpty, style: TextStyle(color: colors.textSecondary)),
                          ),
                        ),
                      )
                    else
                      WeekSheet.readOnly(tasks: tasks),
                  ];
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
