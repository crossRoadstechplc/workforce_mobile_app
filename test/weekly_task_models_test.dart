import 'package:flutter_test/flutter_test.dart';
import 'package:workforce_employee_app/features/weekly_tasks/data/weekly_task_models.dart';

Map<String, dynamic> _task(String id, {String? parentId, String status = 'PLANNED', String? deletedAt}) => {
      'id': id,
      'parentId': parentId,
      'weekStart': '2026-12-14',
      'title': 'Task $id',
      'description': '',
      'category': 'Ankuaru',
      'assignees': 'Samuel, Fikadu',
      'status': status,
      'priority': 'HIGH',
      'plannedHours': 2,
      'actualHours': '1.5',
      'remarks': null,
      'sortOrder': 0,
      'isLateEntry': true,
      'createdAt': '2026-12-14T08:00:00.000Z',
      'updatedAt': '2026-12-14T09:00:00.000Z',
      'deletedAt': deletedAt,
    };

void main() {
  group('TaskDates', () {
    test('weeks start on Monday', () {
      expect(TaskDates.weekStart(DateTime(2026, 12, 11)), DateTime(2026, 12, 7)); // Friday
      expect(TaskDates.weekStart(DateTime(2026, 12, 7)), DateTime(2026, 12, 7)); // Monday
      expect(TaskDates.weekStart(DateTime(2026, 12, 13)), DateTime(2026, 12, 7)); // Sunday
      expect(TaskDates.weekStart(DateTime(2027, 1, 1)), DateTime(2026, 12, 28)); // across years
    });

    test('round-trips date keys', () {
      expect(TaskDates.key(DateTime(2026, 3, 5)), '2026-03-05');
      expect(TaskDates.parse('2026-03-05'), DateTime(2026, 3, 5));
    });

    test('numbers ISO weeks', () {
      final w51 = TaskDates.isoWeek(DateTime(2026, 12, 14));
      expect(w51.number, 51);
      expect(w51.year, 2026);
      expect(w51.start, DateTime(2026, 12, 14));
      expect(TaskDates.isoWeek(DateTime(2026, 12, 28)).number, 53);
      // Jan 1 2027 (Friday) still belongs to 2026's week 53.
      final jan1 = TaskDates.isoWeek(DateTime(2027, 1, 1));
      expect((jan1.number, jan1.year), (53, 2026));
      expect(TaskDates.isoWeek(DateTime(2026, 1, 1)).number, 1);
    });

    test('lists every week of an ISO year', () {
      final weeks = TaskDates.weeksOfYear(2026);
      expect(weeks.length, 53);
      expect(weeks.first.start, DateTime(2025, 12, 29));
      expect(weeks.last.start, DateTime(2026, 12, 28));
      expect(TaskDates.weeksOfYear(2027).length, 52);
    });
  });

  group('WeeklyTask', () {
    test('parses API payloads', () {
      final t = WeeklyTask.fromJson(_task('t1', status: 'IN_PROGRESS'));
      expect(t.weekStart, DateTime(2026, 12, 14));
      expect(t.status, WeeklyTaskStatus.inProgress);
      expect(t.priority, WeeklyTaskPriority.high);
      expect(t.assignees, 'Samuel, Fikadu');
      expect(t.plannedHours, 2);
      expect(t.actualHours, 1.5);
      expect(t.isLateEntry, isTrue);
      expect(t.isDeleted, isFalse);
      expect(t.isSubtask, isFalse);
    });

    test('nests sub-tasks under their parent', () {
      final nested = nestWeeklyTasks([
        WeeklyTask.fromJson(_task('p1')),
        WeeklyTask.fromJson(_task('s1', parentId: 'p1', status: 'DONE')),
        WeeklyTask.fromJson(_task('s2', parentId: 'p1')),
        WeeklyTask.fromJson(_task('s3', parentId: 'p1', status: 'DONE', deletedAt: '2026-12-15T08:00:00.000Z')),
        WeeklyTask.fromJson(_task('p2')),
      ]);
      expect(nested.map((t) => t.id), ['p1', 'p2']);
      expect(nested.first.subtasks.length, 3);
      expect(nested.first.liveSubtasks.length, 2);
      expect(nested.first.subtasksDone, 1);
      expect(nested.last.subtasks, isEmpty);
    });

    test('nests three levels and counts every level', () {
      final t = nestWeeklyTasks([
        WeeklyTask.fromJson(_task('p1')),
        WeeklyTask.fromJson(_task('s1', parentId: 'p1', status: 'DONE')),
        WeeklyTask.fromJson(_task('ss1', parentId: 's1')),
        WeeklyTask.fromJson(_task('ss2', parentId: 's1', status: 'DONE')),
      ]).single;
      expect(t.subtasks.single.subtasks.map((s) => s.id), ['ss1', 'ss2']);
      expect(t.liveSubtasks.length, 3);
      expect(t.subtasksDone, 2);
      expect(t.hasOpenWork, isTrue);

      // Carry-over keeps only open work, but a done sub-task stays when something under it is open.
      final open = t.toDraft(week: DateTime(2026, 12, 21), openOnly: true).toJson();
      expect(open['subtasks'], [
        {
          'title': 'Task s1',
          'status': 'DONE',
          'subtasks': [
            {'title': 'Task ss1', 'status': 'PLANNED'},
          ],
        },
      ]);
    });

    test('copies to another week as a draft with sub-tasks, without actual hours', () {
      final parent = nestWeeklyTasks([
        WeeklyTask.fromJson(_task('p1', status: 'IN_PROGRESS')),
        WeeklyTask.fromJson(_task('s1', parentId: 'p1')),
      ]).single;
      final body = parent.toDraft(week: DateTime(2026, 12, 21), status: WeeklyTaskStatus.planned).toJson();
      expect(body['weekStart'], '2026-12-21');
      expect(body['status'], 'PLANNED');
      expect(body['actualHours'], isNull);
      expect(body['assignees'], 'Samuel, Fikadu');
      expect(body['subtasks'], [
        {'title': 'Task s1', 'status': 'PLANNED'},
      ]);
    });
  });

  group('WeeklyTaskDraft', () {
    test('sends blank optional text as null and skips empty sub-tasks', () {
      final body = WeeklyTaskDraft(
        weekStart: DateTime(2026, 12, 14),
        title: '  Fix  ',
        category: ' ',
        remarks: '',
        subtasks: const [SubtaskDraft(' API '), SubtaskDraft('  ')],
      ).toJson();
      expect(body['title'], 'Fix');
      expect(body['category'], isNull);
      expect(body['remarks'], isNull);
      expect(body['subtasks'], [
        {'title': 'API', 'status': 'PLANNED'},
      ]);
    });

    test('sub-task drafts carry the parent and no nested list', () {
      final body = WeeklyTaskDraft(weekStart: DateTime(2026, 12, 14), parentId: 'p1', title: 'Step').toJson();
      expect(body['parentId'], 'p1');
      expect(body.containsKey('subtasks'), isFalse);
    });

    test('patch body omits parent and sub-tasks', () {
      final body = WeeklyTaskDraft(
        weekStart: DateTime(2026, 12, 14),
        parentId: 'p1',
        title: 'x',
        subtasks: const [SubtaskDraft('a')],
      ).toPatchJson();
      expect(body.containsKey('parentId'), isFalse);
      expect(body.containsKey('subtasks'), isFalse);
      expect(body['weekStart'], '2026-12-14');
    });
  });

  test('summary parses status and sub-task counts', () {
    final s = WeeklyTaskSummary.fromJson({
      'total': 3,
      'byStatus': {'PLANNED': 1, 'IN_PROGRESS': 0, 'DONE': 2, 'BLOCKED': 0},
      'subtasks': {'total': 8, 'done': 5},
      'plannedHours': 5,
      'actualHours': 4.5,
      'lateEntries': 1,
      'completionRate': 67,
    });
    expect(s.count(WeeklyTaskStatus.done), 2);
    expect(s.subtasksTotal, 8);
    expect(s.subtasksDone, 5);
    expect(s.actualHours, 4.5);
    expect(s.completionRate, 67);
  });

  group('Meeting review', () {
    final review = {
      'weekStart': '2026-09-28',
      'status': 'PARTIAL',
      'generalNote': 'Good progress on Ankuaru',
      'privateNote': ' ',
      'reviewedBy': {'id': 'u1', 'name': 'Samuel Mulu'},
      'createdAt': '2026-10-02T08:00:00.000Z',
      'updatedAt': '2026-10-02T09:00:00.000Z',
    };

    test('parses status and notes; blank notes become null', () {
      final r = WeeklyTaskReview.fromJson(review)!;
      expect(r.status, WeeklyMeetingStatus.partial);
      expect(r.weekStart, DateTime(2026, 9, 28));
      expect(r.generalNote, 'Good progress on Ankuaru');
      expect(r.privateNote, isNull);
      expect(r.reviewedBy, 'Samuel Mulu');
      expect(WeeklyTaskReview.fromJson(null), isNull);
      expect(WeeklyTaskReview.fromJson({...review, 'status': 'MAYBE'}), isNull);
    });

    test('week payload carries review and supervisor flags', () {
      final w = WeeklyTaskWeek.fromJson({
        'items': [_task('p1')],
        'summary': {'total': 1},
        'employee': {'fullName': 'Dawit T', 'office': {'name': 'HQ'}},
        'review': review,
        'isSupervisor': true,
        'supervisor': {'fullName': 'Samuel Mulu'},
      });
      expect(w.items.single.id, 'p1');
      expect(w.officeName, 'HQ');
      expect(w.employeeName, 'Dawit T');
      expect(w.review?.status, WeeklyMeetingStatus.partial);
      expect(w.isSupervisor, isTrue);
      expect(w.supervisorName, 'Samuel Mulu');
    });

    test('team rows parse stats and an unreviewed week', () {
      final m = TeamMemberWeek.fromJson({
        'employee': {'id': 'e1', 'fullName': 'Fikadu A', 'jobTitle': 'Developer'},
        'stats': {
          'total': 3,
          'byStatus': {'DONE': 2},
          'subtasks': {'total': 4, 'done': 1},
        },
        'review': null,
      });
      expect(m.employeeId, 'e1');
      expect(m.summary.count(WeeklyTaskStatus.done), 2);
      expect(m.summary.subtasksTotal, 4);
      expect(m.review, isNull);
    });
  });

  group('status roll-up (same rule as the server)', () {
    WeeklyTask t(String id, {String? parent, String status = 'PLANNED'}) => WeeklyTask.fromJson({
      'id': id,
      'parentId': parent,
      'weekStart': '2026-12-14',
      'title': id,
      'description': '',
      'status': status,
      'isLateEntry': false,
      'createdAt': '2026-12-14T08:00:00.000Z',
      'updatedAt': '2026-12-14T08:00:00.000Z',
    });
    final sheet = nestWeeklyTasks([
      t('p'),
      t('a', parent: 'p'),
      t('b', parent: 'p', status: 'DONE'),
      t('a1', parent: 'a'),
    ]);
    WeeklyTask at(List<WeeklyTask> ts, String id) {
      Iterable<WeeklyTask> all(Iterable<WeeklyTask> xs) => xs.expand((x) => [x, ...all(x.subtasks)]);
      return all(ts).firstWhere((x) => x.id == id);
    }

    test('finishing the last open item finishes every task above it', () {
      final next = applyStatusChange(sheet, 'a1', WeeklyTaskStatus.done);
      expect(at(next, 'a').status, WeeklyTaskStatus.done);
      expect(at(next, 'p').status, WeeklyTaskStatus.done);
    });

    test('a task cannot stay done with open items under it', () {
      final done = applyStatusChange(sheet, 'p', WeeklyTaskStatus.done);
      // Ticking the task ticks everything under it.
      expect(['a', 'b', 'a1'].map((id) => at(done, id).status), everyElement(WeeklyTaskStatus.done));
      // Unticking one item reopens the tasks above it.
      final reopened = applyStatusChange(done, 'a1', WeeklyTaskStatus.planned);
      expect(at(reopened, 'a').status, WeeklyTaskStatus.planned);
      expect(at(reopened, 'p').status, WeeklyTaskStatus.inProgress);
      // Unticking a finished task reopens its items.
      final unticked = applyStatusChange(done, 'p', WeeklyTaskStatus.planned);
      expect(['a', 'b', 'a1'].map((id) => at(unticked, id).status), everyElement(WeeklyTaskStatus.planned));
    });

    test('rollUpStatus', () {
      expect(rollUpStatus(WeeklyTaskStatus.planned, [WeeklyTaskStatus.done, WeeklyTaskStatus.planned]), WeeklyTaskStatus.inProgress);
      expect(rollUpStatus(WeeklyTaskStatus.blocked, [WeeklyTaskStatus.planned]), WeeklyTaskStatus.blocked);
      expect(rollUpStatus(WeeklyTaskStatus.done, []), WeeklyTaskStatus.done);
    });
  });
}
