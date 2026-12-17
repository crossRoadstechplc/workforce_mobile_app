import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme_extension.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/responsive_content.dart';
import '../application/weekly_task_controller.dart';
import '../data/weekly_task_models.dart';
import 'task_labels.dart';
import 'meeting_review.dart';
import 'task_composer.dart';
import 'team_week_view.dart';
import 'week_sheet.dart';
import 'week_picker_sheet.dart';

/// Content width from which the search box sits beside the status chips.
const _wideBreakpoint = 760.0;

/// Weekly task sheet: one numbered ISO week at a time ("Week 51 · Dec 14 – 20, 2026"),
/// written as a single checklist (task → sub-task → sub-sub-task), like the weekly meeting doc.
class WeeklyTasksPage extends ConsumerStatefulWidget {
  const WeeklyTasksPage({super.key});

  @override
  ConsumerState<WeeklyTasksPage> createState() => _WeeklyTasksPageState();
}

class _WeeklyTasksPageState extends ConsumerState<WeeklyTasksPage> {
  WeeklyTaskStatus? statusFilter;
  final search = TextEditingController();
  final _composer = GlobalKey<TaskComposerState>();

  /// Direct supervisors can switch to their team's sheets for the same week.
  bool teamView = false;

  WeeklyTaskController get _ctrl => ref.read(weeklyTaskControllerProvider.notifier);

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  void _snack(String text, {SnackBarAction? action}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), action: action));
  }

  Future<void> _guard(Future<void> Function() fn) async {
    try {
      await fn();
    } catch (e) {
      _snack(e.toString());
    }
  }

  Future<void> _pickWeek(WeeklyTaskState s) async {
    final picked = await showWeekPickerSheet(context, selected: s.weekStart);
    if (picked != null) await _guard(() => _ctrl.goToWeek(picked));
  }

  /// Saves the checklist typed into the composer; true when created (the composer then clears).
  Future<bool> _addAll(List<WeeklyTaskDraft> drafts) async {
    final l10n = context.l10n;
    try {
      await _ctrl.create(drafts);
      _snack(l10n.tasksAdded(drafts.length));
      return true;
    } catch (e) {
      _snack(e.toString());
      return false;
    }
  }

  /// "Add task": scroll to the new-line field at the bottom of the sheet and type.
  Future<void> _startAdding() async {
    final ctx = _composer.currentContext;
    if (ctx != null) {
      await Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 250), alignment: 0.4);
    }
    _composer.currentState?.start();
  }

  /// Line edited in place in the sheet; true when saved.
  Future<bool> _rename(WeeklyTask task, String title) async {
    try {
      await _ctrl.patch(task.id, {'title': title});
      return true;
    } catch (e) {
      _snack(e.toString());
      return false;
    }
  }

  Future<bool> _confirmDelete({required bool subtask}) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(subtask ? l10n.tasksDeleteSubtaskConfirmTitle : l10n.tasksDeleteConfirmTitle),
        content: Text(l10n.tasksDeleteConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: context.appColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _delete(WeeklyTask task) async {
    if (!await _confirmDelete(subtask: task.isSubtask) || !mounted) return;
    final l10n = context.l10n;
    await _guard(() async {
      await _ctrl.delete(task.id);
      _snack(
        l10n.tasksDeleted,
        action: SnackBarAction(label: l10n.tasksUndo, onPressed: () => _guard(() => _ctrl.restore(task.id))),
      );
    });
  }

  Future<void> _copyToNextWeek(WeeklyTask task) async {
    final l10n = context.l10n;
    await _guard(() async {
      await _ctrl.create([
        task.toDraft(week: TaskDates.addDays(task.weekStart, 7), status: WeeklyTaskStatus.planned, resetSubtasks: true),
      ]);
      _snack(l10n.tasksCopiedNextWeek);
    });
  }

  Future<void> _changeStatus(WeeklyTask task, Offset position) async {
    final picked = await showMenu<WeeklyTaskStatus>(
      context: context,
      position: RelativeRect.fromLTRB(position.dx, position.dy, position.dx, position.dy),
      items: [
        for (final s in WeeklyTaskStatus.values)
          PopupMenuItem(
            value: s,
            child: Row(
              children: [
                Icon(statusIcon(s), size: 18, color: statusColor(context, s)),
                const SizedBox(width: 10),
                Text(statusLabel(context, s)),
                if (s == task.status) ...[const Spacer(), const Icon(Icons.check_rounded, size: 18)],
              ],
            ),
          ),
      ],
    );
    if (picked != null) await _guard(() => _ctrl.setStatus(task, picked));
  }

  Future<void> _toggleDone(WeeklyTask task) => _guard(
    () =>
        _ctrl.setStatus(task, task.status == WeeklyTaskStatus.done ? WeeklyTaskStatus.planned : WeeklyTaskStatus.done),
  );

  /// Under a task, or under a sub-task (third level).
  Future<void> _addSubtask(WeeklyTask parent, String title) => _guard(() => _ctrl.addSubtask(parent, title));

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  List<WeeklyTask> _visible(WeeklyTaskState s) {
    final q = search.text.trim().toLowerCase();
    bool has(String? v) => v != null && v.toLowerCase().contains(q);
    return s.tasks.where((t) {
      if (statusFilter != null && t.status != statusFilter) return false;
      if (q.isEmpty) return true;
      return has(t.title) ||
          has(t.description) ||
          has(t.category) ||
          has(t.assignees) ||
          t.liveSubtasks.any((st) => has(st.title));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(weeklyTaskControllerProvider);
    final l10n = context.l10n;
    final s = async.value;
    final showTeam = teamView && (s?.isSupervisor ?? false);

    return Scaffold(
      floatingActionButton: s == null || showTeam
          ? null
          : FloatingActionButton.extended(
              onPressed: _startAdding,
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.tasksAddTask),
            ),
      body: ResponsiveContent(
        maxWidth: 960,
        child: async.when(
          skipLoadingOnRefresh: true,
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => AppErrorView(message: e.toString(), onRetry: () => _ctrl.refresh()),
          data: (s) => LayoutBuilder(
            builder: (context, constraints) => RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(teamWeekProvider);
                await _ctrl.refresh();
              },
              child: _content(s, constraints.maxWidth >= _wideBreakpoint),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(WeeklyTaskState s, bool wide) {
    final l10n = context.l10n;
    final filtering = statusFilter != null || search.text.trim().isNotEmpty;
    final showTeam = teamView && s.isSupervisor;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 104),
      children: [
        if (s.isSupervisor) ...[
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: false,
                label: Text(l10n.tasksMyTasks),
                icon: const Icon(Icons.person_outline_rounded, size: 18),
              ),
              ButtonSegment(
                value: true,
                label: Text(l10n.tasksMyTeam),
                icon: const Icon(Icons.groups_2_outlined, size: 18),
              ),
            ],
            selected: {teamView},
            onSelectionChanged: (v) => setState(() => teamView = v.first),
          ),
          const SizedBox(height: 12),
        ],
        _WeekBar(
          state: s,
          onThisWeek: () => _guard(() => _ctrl.goToWeek(DateTime.now())),
          onPick: () => _pickWeek(s),
        ),
        if (s.loading) const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator(minHeight: 2)),
        const SizedBox(height: 12),
        if (showTeam)
          TeamWeekView(weekStart: s.weekStart)
        else ...[
          // The employee sees the meeting outcome and general note once the week is reviewed.
          if (s.review != null) ...[MeetingReviewCard(review: s.review), const SizedBox(height: 12)],
          _FilterRow(
            summary: s.summary,
            selected: statusFilter,
            onSelected: (v) => setState(() => statusFilter = v),
            search: search,
            onSearch: () => setState(() {}),
            wide: wide,
          ),
          const SizedBox(height: 12),
          WeekSheet(
            tasks: _visible(s),
            emptyText: filtering ? l10n.tasksEmptyBody : null,
            onRename: _rename,
            onToggle: _toggleDone,
            onStatus: _changeStatus,
            onAddChild: _addSubtask,
            onDelete: _delete,
            onCopyNextWeek: _copyToNextWeek,
            footer: TaskComposer(key: _composer, weekStart: s.weekStart, onSave: _addAll),
          ),
        ],
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Week bar + filters
// -----------------------------------------------------------------------------

/// The selected week; tap it to jump to any week.
class _WeekBar extends StatelessWidget {
  const _WeekBar({required this.state, required this.onThisWeek, required this.onPick});

  final WeeklyTaskState state;
  final VoidCallback onThisWeek;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final week = state.week;

    // The whole card is the week picker: full width, the arrow at the far end.
    return AppCard(
      padding: const EdgeInsets.all(4),
      child: Tooltip(
        message: l10n.tasksPickWeek,
        child: InkWell(
          onTap: onPick,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: colors.primary, borderRadius: BorderRadius.circular(8)),
                  child: Text(
                    'W${week.number}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.tasksWeekNumber(week.number),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        weekDates(state.weekStart),
                        style: TextStyle(color: colors.textSecondary, fontSize: 12),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (!state.isCurrentWeek) TextButton(onPressed: onThisWeek, child: Text(l10n.tasksThisWeek)),
                Icon(Icons.arrow_drop_down_rounded, color: colors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.summary,
    required this.selected,
    required this.onSelected,
    required this.search,
    required this.onSearch,
    required this.wide,
  });

  final WeeklyTaskSummary summary;
  final WeeklyTaskStatus? selected;
  final ValueChanged<WeeklyTaskStatus?> onSelected;
  final TextEditingController search;
  final VoidCallback onSearch;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chips = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ChoiceChip(
            label: Text('${l10n.tasksStatusAll} · ${summary.total}'),
            selected: selected == null,
            onSelected: (_) => onSelected(null),
          ),
          for (final s in WeeklyTaskStatus.values) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              avatar: Icon(statusIcon(s), size: 16, color: statusColor(context, s)),
              label: Text('${statusLabel(context, s)} · ${summary.count(s)}'),
              selected: selected == s,
              onSelected: (on) => onSelected(on ? s : null),
            ),
          ],
        ],
      ),
    );
    final field = SizedBox(
      height: 44,
      child: TextField(
        controller: search,
        onChanged: (_) => onSearch(),
        decoration: InputDecoration(
          isDense: true,
          hintText: l10n.tasksSearchHint,
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          suffixIcon: search.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () {
                    search.clear();
                    onSearch();
                  },
                ),
        ),
      ),
    );
    if (wide) {
      return Row(
        children: [
          Expanded(child: chips),
          const SizedBox(width: 12),
          SizedBox(width: 280, child: field),
        ],
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [field, const SizedBox(height: 10), chips]);
  }
}
