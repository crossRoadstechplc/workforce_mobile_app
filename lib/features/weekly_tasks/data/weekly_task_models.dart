enum WeeklyTaskStatus {
  planned('PLANNED'),
  inProgress('IN_PROGRESS'),
  done('DONE'),
  blocked('BLOCKED');

  const WeeklyTaskStatus(this.api);
  final String api;

  static WeeklyTaskStatus parse(Object? value) =>
      WeeklyTaskStatus.values.firstWhere((s) => s.api == value, orElse: () => WeeklyTaskStatus.planned);

  bool get isOpen => this != WeeklyTaskStatus.done;
}

enum WeeklyTaskPriority {
  low('LOW'),
  medium('MEDIUM'),
  high('HIGH');

  const WeeklyTaskPriority(this.api);
  final String api;

  static WeeklyTaskPriority parse(Object? value) =>
      WeeklyTaskPriority.values.firstWhere((s) => s.api == value, orElse: () => WeeklyTaskPriority.medium);
}

enum WeeklyTaskLogAction {
  created('CREATED'),
  updated('UPDATED'),
  deleted('DELETED'),
  restored('RESTORED');

  const WeeklyTaskLogAction(this.api);
  final String api;

  static WeeklyTaskLogAction parse(Object? value) =>
      WeeklyTaskLogAction.values.firstWhere((s) => s.api == value, orElse: () => WeeklyTaskLogAction.updated);
}

/// Weekly meeting outcome recorded by the direct supervisor or an admin.
enum WeeklyMeetingStatus {
  done('DONE'),
  partial('PARTIAL'),
  notDone('NOT_DONE');

  const WeeklyMeetingStatus(this.api);
  final String api;

  static WeeklyMeetingStatus? tryParse(Object? value) {
    for (final s in WeeklyMeetingStatus.values) {
      if (s.api == value) return s;
    }
    return null;
  }
}

/// Meeting review of one employee's week. [privateNote] is only sent to reviewers.
class WeeklyTaskReview {
  const WeeklyTaskReview({
    required this.weekStart,
    required this.status,
    required this.reviewedBy,
    required this.updatedAt,
    this.generalNote,
    this.privateNote,
  });

  final DateTime weekStart;
  final WeeklyMeetingStatus status;
  final String? generalNote;
  final String? privateNote;
  final String reviewedBy;
  final DateTime updatedAt;

  static WeeklyTaskReview? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final j = raw.cast<String, dynamic>();
    final status = WeeklyMeetingStatus.tryParse(j['status']);
    if (status == null) return null;
    String? text(Object? v) => (v == null || v.toString().trim().isEmpty) ? null : v.toString();
    return WeeklyTaskReview(
      weekStart: TaskDates.parse(j['weekStart'] as String),
      status: status,
      generalNote: text(j['generalNote']),
      privateNote: text(j['privateNote']),
      reviewedBy: ((j['reviewedBy'] as Map?)?['name'])?.toString() ?? '',
      updatedAt: DateTime.parse(j['updatedAt'] as String).toLocal(),
    );
  }
}

/// One ISO week: number, week-year and its Monday.
class IsoWeek {
  const IsoWeek({required this.number, required this.year, required this.start});
  final int number;
  final int year;
  final DateTime start;

  DateTime get end => TaskDates.addDays(start, 6);
}

/// Calendar helpers. Weeks run Monday–Sunday and are numbered the ISO-8601 way (same as the backend).
class TaskDates {
  TaskDates._();

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static String key(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static DateTime parse(String key) {
    final p = key.split('-').map(int.parse).toList();
    return DateTime(p[0], p[1], p[2]);
  }

  static DateTime weekStart(DateTime d) => DateTime(d.year, d.month, d.day - (d.weekday - DateTime.monday));

  static DateTime addDays(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);

  /// ISO week of [d]: the week belongs to the year of its Thursday.
  static IsoWeek isoWeek(DateTime d) {
    final thursday = DateTime.utc(d.year, d.month, d.day + (DateTime.thursday - d.weekday));
    final jan1 = DateTime.utc(thursday.year, 1, 1);
    final number = thursday.difference(jan1).inDays ~/ 7 + 1;
    return IsoWeek(number: number, year: thursday.year, start: weekStart(d));
  }

  /// All weeks (52 or 53) of an ISO week-year.
  static List<IsoWeek> weeksOfYear(int isoYear) {
    final first = weekStart(DateTime(isoYear, 1, 4));
    final count = isoWeek(DateTime(isoYear, 12, 28)).number;
    return [for (var i = 0; i < count; i++) IsoWeek(number: i + 1, year: isoYear, start: addDays(first, 7 * i))];
  }
}

double? _toDouble(Object? v) => v == null ? null : (v is num ? v.toDouble() : double.tryParse(v.toString()));

class WeeklyTask {
  const WeeklyTask({
    required this.id,
    required this.weekStart,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.isLateEntry,
    required this.createdAt,
    required this.updatedAt,
    this.parentId,
    this.category,
    this.assignees,
    this.plannedHours,
    this.actualHours,
    this.remarks,
    this.sortOrder = 0,
    this.deletedAt,
    this.subtasks = const [],
  });

  final String id;
  final String? parentId;
  final DateTime weekStart;
  final String title;
  final String description;
  final String? category;
  final String? assignees;
  final WeeklyTaskStatus status;
  final WeeklyTaskPriority priority;
  final double? plannedHours;
  final double? actualHours;
  final String? remarks;
  final int sortOrder;
  final bool isLateEntry;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  /// Direct sub-tasks, each with its own (filled by [nestWeeklyTasks]; at most three levels in all).
  final List<WeeklyTask> subtasks;

  bool get isDeleted => deletedAt != null;
  bool get isSubtask => parentId != null;

  /// Every live item below this one, at any level (for "3/5 done" counts).
  List<WeeklyTask> get liveSubtasks => [
    for (final s in subtasks)
      if (!s.isDeleted) ...[s, ...s.liveSubtasks],
  ];
  int get subtasksDone => liveSubtasks.where((s) => s.status == WeeklyTaskStatus.done).length;

  /// Still open itself, or something below it is.
  bool get hasOpenWork => status.isOpen || liveSubtasks.any((s) => s.status.isOpen);

  factory WeeklyTask.fromJson(Map<String, dynamic> j) => WeeklyTask(
    id: j['id'] as String,
    parentId: j['parentId'] as String?,
    weekStart: TaskDates.parse(j['weekStart'] as String),
    title: j['title']?.toString() ?? '',
    description: j['description']?.toString() ?? '',
    category: j['category']?.toString(),
    assignees: j['assignees']?.toString(),
    status: WeeklyTaskStatus.parse(j['status']),
    priority: WeeklyTaskPriority.parse(j['priority']),
    plannedHours: _toDouble(j['plannedHours']),
    actualHours: _toDouble(j['actualHours']),
    remarks: j['remarks']?.toString(),
    sortOrder: (j['sortOrder'] as num?)?.toInt() ?? 0,
    isLateEntry: j['isLateEntry'] == true,
    createdAt: DateTime.parse(j['createdAt'] as String).toLocal(),
    updatedAt: DateTime.parse(j['updatedAt'] as String).toLocal(),
    deletedAt: j['deletedAt'] == null ? null : DateTime.parse(j['deletedAt'] as String).toLocal(),
  );

  WeeklyTask copyWith({WeeklyTaskStatus? status, List<WeeklyTask>? subtasks}) => WeeklyTask(
    id: id,
    parentId: parentId,
    weekStart: weekStart,
    title: title,
    description: description,
    category: category,
    assignees: assignees,
    status: status ?? this.status,
    priority: priority,
    plannedHours: plannedHours,
    actualHours: actualHours,
    remarks: remarks,
    sortOrder: sortOrder,
    isLateEntry: isLateEntry,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: deletedAt,
    subtasks: subtasks ?? this.subtasks,
  );

  /// Draft for copying this task (with its live sub-tasks, all levels) into another week.
  /// [resetSubtasks] starts every sub-task as planned; [openOnly] leaves out finished ones.
  WeeklyTaskDraft toDraft({
    required DateTime week,
    WeeklyTaskStatus? status,
    bool resetSubtasks = false,
    bool openOnly = false,
  }) => WeeklyTaskDraft(
    weekStart: week,
    title: title,
    description: description,
    category: category,
    assignees: assignees,
    status: status ?? this.status,
    priority: priority,
    plannedHours: plannedHours,
    remarks: remarks,
    subtasks: _subDrafts(subtasks, resetSubtasks, openOnly),
  );

  static List<SubtaskDraft> _subDrafts(List<WeeklyTask> items, bool reset, bool openOnly) => [
    for (final s in items)
      if (!s.isDeleted && (!openOnly || s.hasOpenWork))
        SubtaskDraft(s.title, reset ? WeeklyTaskStatus.planned : s.status, _subDrafts(s.subtasks, reset, openOnly)),
  ];
}

/// Top-level tasks with their sub-tasks (and theirs) attached, in server order.
List<WeeklyTask> nestWeeklyTasks(List<WeeklyTask> flat) {
  final children = <String, List<WeeklyTask>>{};
  for (final t in flat.where((t) => t.isSubtask)) {
    children.putIfAbsent(t.parentId!, () => []).add(t);
  }
  WeeklyTask build(WeeklyTask t) =>
      t.copyWith(subtasks: [for (final c in children[t.id] ?? const <WeeklyTask>[]) build(c)]);
  return [for (final t in flat.where((t) => !t.isSubtask)) build(t)];
}

/// Deepest level of a checklist: 0 task, 1 sub-task, 2 sub-sub-task.
const maxTaskLevel = 2;

/// A task's status given its live sub-tasks, so the two never disagree (same rule as the server):
/// all sub-tasks done → done; a done task with open sub-tasks reopens; a planned task whose
/// sub-tasks have started → in progress. Blocked / in progress are kept otherwise.
WeeklyTaskStatus rollUpStatus(WeeklyTaskStatus current, List<WeeklyTaskStatus> children) {
  if (children.isEmpty) return current;
  if (children.every((s) => s == WeeklyTaskStatus.done)) return WeeklyTaskStatus.done;
  final started = children.any((s) => s == WeeklyTaskStatus.done || s == WeeklyTaskStatus.inProgress);
  if (current == WeeklyTaskStatus.done) return started ? WeeklyTaskStatus.inProgress : WeeklyTaskStatus.planned;
  if (current == WeeklyTaskStatus.planned && started) return WeeklyTaskStatus.inProgress;
  return current;
}

/// The sheet after setting [id] to [status], as the server will store it: the change carries down
/// (done → all its items done; un-done while all were done → they reopen) and rolls up to the tasks above.
List<WeeklyTask> applyStatusChange(List<WeeklyTask> tasks, String id, WeeklyTaskStatus status) {
  WeeklyTask setAll(WeeklyTask t, WeeklyTaskStatus s) => t.isDeleted
      ? t
      : t.copyWith(status: s, subtasks: [for (final c in t.subtasks) setAll(c, s)]);

  WeeklyTask visit(WeeklyTask t) {
    if (t.id == id) {
      final live = t.subtasks.where((c) => !c.isDeleted);
      var subtasks = t.subtasks;
      if (status == WeeklyTaskStatus.done) {
        subtasks = [for (final c in t.subtasks) setAll(c, WeeklyTaskStatus.done)];
      } else if (t.status == WeeklyTaskStatus.done &&
          live.isNotEmpty &&
          live.every((c) => c.status == WeeklyTaskStatus.done)) {
        subtasks = [for (final c in t.subtasks) setAll(c, WeeklyTaskStatus.planned)];
      }
      return t.copyWith(status: status, subtasks: subtasks);
    }
    if (t.subtasks.isEmpty) return t;
    final subtasks = [for (final c in t.subtasks) visit(c)];
    // Untouched branches come back as the same objects.
    var changed = false;
    for (var i = 0; i < subtasks.length; i++) {
      if (!identical(subtasks[i], t.subtasks[i])) changed = true;
    }
    if (!changed) return t;
    final rolled = rollUpStatus(t.status, [for (final c in subtasks) if (!c.isDeleted) c.status]);
    return t.copyWith(status: rolled, subtasks: subtasks);
  }

  return [for (final t in tasks) visit(t)];
}

class SubtaskDraft {
  const SubtaskDraft(this.title, [this.status = WeeklyTaskStatus.planned, this.subtasks = const []]);
  final String title;
  final WeeklyTaskStatus status;

  /// Its own sub-tasks (third level).
  final List<SubtaskDraft> subtasks;

  Map<String, dynamic> toJson() {
    final subs = subtasks.where((s) => s.title.trim().isNotEmpty).toList();
    return {
      'title': title.trim(),
      'status': status.api,
      if (subs.isNotEmpty) 'subtasks': [for (final s in subs) s.toJson()],
    };
  }
}

/// What the form sends. Used for create and (as a full field set) for edit.
class WeeklyTaskDraft {
  const WeeklyTaskDraft({
    required this.weekStart,
    required this.title,
    this.parentId,
    this.description = '',
    this.category,
    this.assignees,
    this.status = WeeklyTaskStatus.planned,
    this.priority = WeeklyTaskPriority.medium,
    this.plannedHours,
    this.actualHours,
    this.remarks,
    this.subtasks = const [],
  });

  final DateTime weekStart;
  final String? parentId;
  final String title;
  final String description;
  final String? category;
  final String? assignees;
  final WeeklyTaskStatus status;
  final WeeklyTaskPriority priority;
  final double? plannedHours;
  final double? actualHours;
  final String? remarks;
  final List<SubtaskDraft> subtasks;

  static String? _clean(String? v) => (v?.trim().isEmpty ?? true) ? null : v!.trim();

  /// Body for POST (create). Sub-tasks are only sent with a new top-level task.
  Map<String, dynamic> toJson() => {
    'weekStart': TaskDates.key(weekStart),
    if (parentId != null) 'parentId': parentId,
    'title': title.trim(),
    'description': description.trim(),
    'category': _clean(category),
    'assignees': _clean(assignees),
    'status': status.api,
    'priority': priority.api,
    'plannedHours': plannedHours,
    'actualHours': actualHours,
    'remarks': _clean(remarks),
    if (parentId == null && subtasks.isNotEmpty)
      'subtasks': [for (final s in subtasks.where((s) => s.title.trim().isNotEmpty)) s.toJson()],
  };

  /// Body for PATCH (edit): same fields, without parent / sub-tasks.
  Map<String, dynamic> toPatchJson() => toJson()
    ..remove('parentId')
    ..remove('subtasks');
}

class WeeklyTaskSummary {
  const WeeklyTaskSummary({
    this.total = 0,
    this.byStatus = const {},
    this.subtasksTotal = 0,
    this.subtasksDone = 0,
    this.plannedHours = 0,
    this.actualHours = 0,
    this.lateEntries = 0,
    this.completionRate = 0,
  });

  final int total;
  final Map<WeeklyTaskStatus, int> byStatus;
  final int subtasksTotal;
  final int subtasksDone;
  final double plannedHours;
  final double actualHours;
  final int lateEntries;
  final int completionRate;

  int count(WeeklyTaskStatus s) => byStatus[s] ?? 0;

  factory WeeklyTaskSummary.fromJson(Map<String, dynamic>? j) {
    if (j == null) return const WeeklyTaskSummary();
    final raw = (j['byStatus'] as Map?) ?? const {};
    final subs = (j['subtasks'] as Map?) ?? const {};
    return WeeklyTaskSummary(
      total: (j['total'] as num?)?.toInt() ?? 0,
      byStatus: {for (final s in WeeklyTaskStatus.values) s: (raw[s.api] as num?)?.toInt() ?? 0},
      subtasksTotal: (subs['total'] as num?)?.toInt() ?? 0,
      subtasksDone: (subs['done'] as num?)?.toInt() ?? 0,
      plannedHours: _toDouble(j['plannedHours']) ?? 0,
      actualHours: _toDouble(j['actualHours']) ?? 0,
      lateEntries: (j['lateEntries'] as num?)?.toInt() ?? 0,
      completionRate: (j['completionRate'] as num?)?.toInt() ?? 0,
    );
  }
}

class WeeklyTaskWeek {
  const WeeklyTaskWeek({
    required this.items,
    required this.summary,
    this.officeName,
    this.review,
    this.isSupervisor = false,
    this.supervisorName,
    this.employeeName,
  });
  final List<WeeklyTask> items;
  final WeeklyTaskSummary summary;
  final String? officeName;

  /// Meeting review of this week, if one was recorded.
  final WeeklyTaskReview? review;

  /// The signed-in employee has direct reports (shows "My team").
  final bool isSupervisor;
  final String? supervisorName;
  final String? employeeName;

  factory WeeklyTaskWeek.fromJson(Map<String, dynamic> data) {
    final employee = (data['employee'] as Map?)?.cast<String, dynamic>();
    return WeeklyTaskWeek(
      items: (data['items'] as List? ?? const [])
          .map((e) => WeeklyTask.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
      summary: WeeklyTaskSummary.fromJson((data['summary'] as Map?)?.cast<String, dynamic>()),
      officeName: (employee?['office'] as Map?)?['name']?.toString(),
      employeeName: employee?['fullName']?.toString(),
      review: WeeklyTaskReview.fromJson(data['review']),
      isSupervisor: data['isSupervisor'] == true,
      supervisorName: (data['supervisor'] as Map?)?['fullName']?.toString(),
    );
  }
}

/// A direct report's row in the supervisor's "My team" list.
class TeamMemberWeek {
  const TeamMemberWeek({
    required this.employeeId,
    required this.fullName,
    required this.summary,
    this.jobTitle,
    this.review,
  });

  final String employeeId;
  final String fullName;
  final String? jobTitle;
  final WeeklyTaskSummary summary;
  final WeeklyTaskReview? review;

  factory TeamMemberWeek.fromJson(Map<String, dynamic> j) {
    final e = (j['employee'] as Map).cast<String, dynamic>();
    return TeamMemberWeek(
      employeeId: e['id'] as String,
      fullName: e['fullName']?.toString() ?? '',
      jobTitle: e['jobTitle']?.toString(),
      summary: WeeklyTaskSummary.fromJson((j['stats'] as Map?)?.cast<String, dynamic>()),
      review: WeeklyTaskReview.fromJson(j['review']),
    );
  }
}

class WeeklyTaskSuggestions {
  const WeeklyTaskSuggestions({this.categories = const [], this.assignees = const []});
  final List<String> categories;
  final List<String> assignees;
}

class WeeklyTaskFieldChange {
  const WeeklyTaskFieldChange(this.field, this.from, this.to);
  final String field;
  final Object? from;
  final Object? to;
}

class WeeklyTaskLogEntry {
  const WeeklyTaskLogEntry({
    required this.id,
    required this.action,
    required this.taskTitle,
    required this.createdAt,
    this.isSubtask = false,
    this.parentTitle,
    this.changes = const [],
  });

  final String id;
  final WeeklyTaskLogAction action;
  final String taskTitle;
  final bool isSubtask;
  final String? parentTitle;
  final DateTime createdAt;
  final List<WeeklyTaskFieldChange> changes;

  factory WeeklyTaskLogEntry.fromJson(Map<String, dynamic> j) {
    final raw = (j['changes'] as Map?)?.cast<String, dynamic>() ?? const {};
    return WeeklyTaskLogEntry(
      id: j['id'] as String,
      action: WeeklyTaskLogAction.parse(j['action']),
      taskTitle: j['taskTitle']?.toString() ?? '',
      isSubtask: j['isSubtask'] == true,
      parentTitle: j['parentTitle']?.toString(),
      createdAt: DateTime.parse(j['createdAt'] as String).toLocal(),
      changes: raw.entries
          .map((e) => WeeklyTaskFieldChange(e.key, (e.value as Map?)?['from'], (e.value as Map?)?['to']))
          .toList(),
    );
  }
}
