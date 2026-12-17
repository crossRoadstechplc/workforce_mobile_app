import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../auth/application/session_controller.dart';
import '../data/weekly_task_models.dart';
import '../data/weekly_task_repository.dart';

final weeklyTaskRepositoryProvider = Provider<WeeklyTaskRepository>(
  (ref) => WeeklyTaskRepository(ref.watch(dioProvider)),
);

class WeeklyTaskState {
  const WeeklyTaskState({
    required this.weekStart,
    this.tasks = const [],
    this.summary = const WeeklyTaskSummary(),
    this.suggestions = const WeeklyTaskSuggestions(),
    this.officeName,
    this.showDeleted = false,
    this.loading = false,
    this.review,
    this.isSupervisor = false,
    this.supervisorName,
  });

  final DateTime weekStart;

  /// Top-level tasks with sub-tasks nested.
  final List<WeeklyTask> tasks;
  final WeeklyTaskSummary summary;
  final WeeklyTaskSuggestions suggestions;
  final String? officeName;
  final bool showDeleted;

  /// True while another week is loading; the previous data stays on screen.
  final bool loading;

  /// Meeting review of the selected week (status + general note), if recorded.
  final WeeklyTaskReview? review;

  /// Has direct reports: the page offers "My team".
  final bool isSupervisor;
  final String? supervisorName;

  IsoWeek get week => TaskDates.isoWeek(weekStart);
  bool get isCurrentWeek => weekStart == TaskDates.weekStart(DateTime.now());

  WeeklyTaskState copyWith({
    DateTime? weekStart,
    List<WeeklyTask>? tasks,
    WeeklyTaskSummary? summary,
    WeeklyTaskSuggestions? suggestions,
    String? officeName,
    bool? showDeleted,
    bool? loading,
  }) => WeeklyTaskState(
    weekStart: weekStart ?? this.weekStart,
    tasks: tasks ?? this.tasks,
    summary: summary ?? this.summary,
    suggestions: suggestions ?? this.suggestions,
    officeName: officeName ?? this.officeName,
    showDeleted: showDeleted ?? this.showDeleted,
    loading: loading ?? false,
    review: review,
    isSupervisor: isSupervisor,
    supervisorName: supervisorName,
  );
}

final weeklyTaskControllerProvider = AsyncNotifierProvider<WeeklyTaskController, WeeklyTaskState>(
  WeeklyTaskController.new,
);

class WeeklyTaskController extends AsyncNotifier<WeeklyTaskState> {
  WeeklyTaskRepository get _repo => ref.read(weeklyTaskRepositoryProvider);

  /// Selected week survives reloads and errors.
  WeeklyTaskState _selection = WeeklyTaskState(weekStart: TaskDates.weekStart(DateTime.now()));

  @override
  Future<WeeklyTaskState> build() async {
    final userId = ref.watch(sessionControllerProvider.select((s) => s.user?.id));
    _selection = WeeklyTaskState(weekStart: TaskDates.weekStart(DateTime.now()));
    if (userId == null) return _selection;
    return _load(_selection, withSuggestions: true);
  }

  Future<WeeklyTaskState> _load(WeeklyTaskState sel, {bool withSuggestions = false}) async {
    final results = await Future.wait([
      _repo.week(sel.weekStart, includeDeleted: sel.showDeleted),
      if (withSuggestions) _repo.suggestions().catchError((_) => const WeeklyTaskSuggestions()),
    ]);
    final week = results[0] as WeeklyTaskWeek;
    return WeeklyTaskState(
      weekStart: sel.weekStart,
      showDeleted: sel.showDeleted,
      tasks: nestWeeklyTasks(week.items),
      summary: week.summary,
      officeName: week.officeName,
      suggestions: withSuggestions ? results[1] as WeeklyTaskSuggestions : sel.suggestions,
      review: week.review,
      isSupervisor: week.isSupervisor,
      supervisorName: week.supervisorName,
    );
  }

  WeeklyTaskState get _current => state.value ?? _selection;

  Future<void> _select(WeeklyTaskState next) async {
    _selection = next;
    final prev = state.value;
    state = AsyncData(
      next.copyWith(tasks: prev?.tasks, summary: prev?.summary, suggestions: prev?.suggestions, loading: true),
    );
    state = await AsyncValue.guard(() => _load(next));
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(() => _load(_current, withSuggestions: true));
    if (state.value != null) _selection = state.value!;
  }

  Future<void> goToWeek(DateTime anyDay) => _select(_current.copyWith(weekStart: TaskDates.weekStart(anyDay)));

  Future<void> shiftWeek(int delta) => goToWeek(TaskDates.addDays(_current.weekStart, 7 * delta));

  Future<void> setShowDeleted(bool value) => _select(_current.copyWith(showDeleted: value));

  // ---- Mutations: call the API, then reload so summary + flags stay server-accurate.

  Future<List<WeeklyTask>> create(List<WeeklyTaskDraft> drafts) async {
    final created = <WeeklyTask>[];
    for (var i = 0; i < drafts.length; i += 60) {
      created.addAll(await _repo.create(drafts.sublist(i, i + 60 > drafts.length ? drafts.length : i + 60)));
    }
    await refresh();
    return created;
  }

  Future<void> addSubtask(WeeklyTask parent, String title) async {
    await _repo.create([WeeklyTaskDraft(weekStart: parent.weekStart, parentId: parent.id, title: title)]);
    await refresh();
  }

  /// Partial update of a task or sub-task (inline edits on the card).
  Future<void> patch(String id, Map<String, dynamic> body) async {
    await _repo.update(id, body);
    await refresh();
  }

  Future<void> setStatus(WeeklyTask task, WeeklyTaskStatus status) async {
    if (task.status == status) return;
    // Optimistic: flip the check right away, with the same carry-down / roll-up the server applies,
    // then reconcile with the server.
    final current = state.value;
    if (current != null) {
      state = AsyncData(current.copyWith(tasks: applyStatusChange(current.tasks, task.id, status)));
    }
    try {
      await _repo.update(task.id, {'status': status.api});
    } finally {
      await refresh();
    }
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    await refresh();
  }

  Future<void> restore(String id) async {
    await _repo.restore(id);
    await refresh();
  }

  Future<List<WeeklyTaskLogEntry>> logs() => _repo.logs(_current.weekStart);

  /// Tasks of the previous week that are still open, or have open sub-tasks at any level.
  Future<List<WeeklyTask>> unfinishedFromPreviousWeek() async {
    final prev = await _repo.week(TaskDates.addDays(_current.weekStart, -7));
    return [
      for (final t in nestWeeklyTasks(prev.items))
        if (!t.isDeleted && t.hasOpenWork) t,
    ];
  }
}

// ---------------------------------------------------------------------------
// Direct supervisor: "My team" (read-only sheets + weekly meeting review)
// ---------------------------------------------------------------------------

final teamWeekProvider = FutureProvider.autoDispose.family<List<TeamMemberWeek>, DateTime>(
  (ref, weekStart) => ref.watch(weeklyTaskRepositoryProvider).team(weekStart),
);

final teamMemberWeekProvider = FutureProvider.autoDispose.family<WeeklyTaskWeek, (String, DateTime)>(
  (ref, arg) => ref.watch(weeklyTaskRepositoryProvider).teamMember(arg.$1, arg.$2),
);
