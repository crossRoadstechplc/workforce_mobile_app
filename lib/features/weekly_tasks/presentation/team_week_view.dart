import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme_extension.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_error_view.dart';
import '../application/weekly_task_controller.dart';
import '../data/weekly_task_models.dart';
import 'meeting_review.dart';

/// Direct supervisor: every direct report for the selected week, with task progress and meeting outcome.
/// Tapping a person opens their sheet (read-only) where the meeting review is recorded.
class TeamWeekView extends ConsumerWidget {
  const TeamWeekView({super.key, required this.weekStart});
  final DateTime weekStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final async = ref.watch(teamWeekProvider(weekStart));

    return async.when(
      skipLoadingOnRefresh: true,
      loading: () => const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => AppErrorView(message: e.toString(), onRetry: () => ref.invalidate(teamWeekProvider(weekStart))),
      data: (members) {
        if (members.isEmpty) {
          return AppCard(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(l10n.tasksTeamEmpty, style: TextStyle(color: colors.textSecondary)),
              ),
            ),
          );
        }
        final reviewed = members.where((m) => m.review != null).length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8, left: 4),
              child: Text(
                l10n.tasksTeamReviewed(reviewed, members.length),
                style: TextStyle(color: colors.textSecondary, fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
            for (final m in members)
              _MemberTile(
                member: m,
                onTap: () async {
                  await context.push('/tasks/team/${m.employeeId}?week=${TaskDates.key(weekStart)}');
                  ref.invalidate(teamWeekProvider(weekStart));
                },
              ),
          ],
        );
      },
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({required this.member, required this.onTap});
  final TeamMemberWeek member;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final s = member.summary;
    final initials = member.fullName
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
    final blocked = s.count(WeeklyTaskStatus.blocked);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: colors.border),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: colors.primary.withValues(alpha: 0.12),
                  child: Text(
                    initials,
                    style: TextStyle(color: colors.primary, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.fullName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if ((member.jobTitle ?? '').isNotEmpty)
                        Text(
                          member.jobTitle!,
                          style: TextStyle(color: colors.textSecondary, fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: s.total == 0
                            ? [
                                Text(
                                  l10n.tasksTeamNoTasks,
                                  style: TextStyle(color: colors.warning, fontSize: 12, fontWeight: FontWeight.w600),
                                ),
                              ]
                            : [
                                _Stat(
                                  icon: Icons.assignment_outlined,
                                  text: '${s.total} ${l10n.tasksSummaryTasks.toLowerCase()}',
                                ),
                                _Stat(
                                  icon: Icons.check_circle_outline_rounded,
                                  text: '${s.count(WeeklyTaskStatus.done)} ${l10n.tasksStatusDone.toLowerCase()}',
                                ),
                                if (s.subtasksTotal > 0)
                                  _Stat(
                                    icon: Icons.checklist_rounded,
                                    text: l10n.tasksSubtasksDone(s.subtasksDone, s.subtasksTotal),
                                  ),
                                if (blocked > 0)
                                  _Stat(
                                    icon: Icons.block_rounded,
                                    text: '$blocked ${l10n.tasksStatusBlocked.toLowerCase()}',
                                    color: colors.error,
                                  ),
                              ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                MeetingStatusPill(status: member.review?.status),
                Icon(Icons.chevron_right_rounded, color: colors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.text, this.color});
  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? context.appColors.textSecondary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: c),
        const SizedBox(width: 3),
        Text(text, style: TextStyle(color: c, fontSize: 12)),
      ],
    );
  }
}
