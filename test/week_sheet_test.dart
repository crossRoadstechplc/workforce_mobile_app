import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workforce_employee_app/core/theme/app_theme.dart';
import 'package:workforce_employee_app/features/weekly_tasks/data/weekly_task_models.dart';
import 'package:workforce_employee_app/features/weekly_tasks/presentation/task_composer.dart';
import 'package:workforce_employee_app/features/weekly_tasks/presentation/week_sheet.dart';
import 'package:workforce_employee_app/l10n/app_localizations.dart';

Map<String, dynamic> _task(String id, {String? parentId, String status = 'PLANNED'}) => {
  'id': id,
  'parentId': parentId,
  'weekStart': '2026-12-14',
  'title': 'Task $id',
  'description': '',
  'status': status,
  'isLateEntry': false,
  'createdAt': '2026-12-14T08:00:00.000Z',
  'updatedAt': '2026-12-14T09:00:00.000Z',
};

void main() {
  final tasks = nestWeeklyTasks([
    WeeklyTask.fromJson(_task('p1')),
    WeeklyTask.fromJson(_task('s1', parentId: 'p1')),
    WeeklyTask.fromJson(_task('ss1', parentId: 's1', status: 'DONE')),
    WeeklyTask.fromJson(_task('p2')),
  ]);

  late List<(String, String)> renames;
  late List<(String, String)> added;
  late List<String> toggled;
  late List<String> deleted;
  late List<String> copied;
  late List<List<WeeklyTaskDraft>> composed;

  Future<void> pumpSheet(WidgetTester tester, {bool readOnly = false}) async {
    renames = [];
    added = [];
    toggled = [];
    deleted = [];
    copied = [];
    composed = [];
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        theme: AppTheme.light(const Locale('en')),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: readOnly
                ? WeekSheet.readOnly(tasks: tasks)
                : WeekSheet(
                    tasks: tasks,
                    onRename: (t, title) async {
                      renames.add((t.id, title));
                      return true;
                    },
                    onToggle: (t) => toggled.add(t.id),
                    onStatus: (_, _) {},
                    onAddChild: (parent, title) async => added.add((parent.id, title)),
                    onDelete: (t) => deleted.add(t.id),
                    onCopyNextWeek: (t) => copied.add(t.id),
                    footer: TaskComposer(
                      weekStart: DateTime(2026, 12, 14),
                      onSave: (drafts) async {
                        composed.add(drafts);
                        return true;
                      },
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  /// Opens every folded line, top level first.
  Future<void> expandAll(WidgetTester tester) async {
    while (find.byTooltip('Show sub-tasks').evaluate().isNotEmpty) {
      await tester.tap(find.byTooltip('Show sub-tasks').first);
      await tester.pumpAndSettle();
    }
  }

  testWidgets('sub-tasks start hidden; the fold button shows and hides each level', (tester) async {
    await pumpSheet(tester);
    expect(find.text('Task p1'), findsOneWidget);
    expect(find.text('Task s1'), findsNothing);
    // p1 counts both levels below it; s1 has one done item under it.
    expect(find.text('1/2'), findsOneWidget);

    await tester.tap(find.byTooltip('Show sub-tasks'));
    await tester.pumpAndSettle();
    expect(find.text('Task s1'), findsOneWidget);
    expect(find.text('Task ss1'), findsNothing);
    expect(find.text('1/1'), findsOneWidget);

    await tester.tap(find.byTooltip('Show sub-tasks'));
    await tester.pumpAndSettle();
    expect(find.text('Task ss1'), findsOneWidget);

    await tester.tap(find.byTooltip('Hide sub-tasks').first);
    await tester.pumpAndSettle();
    expect(find.text('Task s1'), findsNothing);
    expect(find.text('Task ss1'), findsNothing);
  });

  testWidgets('the whole week is one card: every level is a line, with no menus', (tester) async {
    await pumpSheet(tester);
    await expandAll(tester);
    expect(find.byType(Card), findsOneWidget);
    for (final id in ['p1', 's1', 'ss1', 'p2']) {
      expect(find.text('Task $id'), findsOneWidget);
    }
    expect(find.byType(PopupMenuButton<String>), findsNothing);
    // Progress over every line; the add-a-task line sits in the same card.
    expect(find.text('1/4 done'), findsOneWidget);
    expect(find.text('Add a task…'), findsOneWidget);
  });

  testWidgets('tap a line to edit it in place; Enter saves only the title', (tester) async {
    await pumpSheet(tester);
    await expandAll(tester);
    await tester.tap(find.text('Task s1'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);

    await tester.enterText(find.byType(TextField).first, 'Wireframes');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(renames, [('s1', 'Wireframes')]);
  });

  testWidgets('Esc cancels the edit', (tester) async {
    await pumpSheet(tester);
    await tester.tap(find.text('Task p1'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Changed');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(renames, isEmpty);
    expect(find.text('Task p1'), findsOneWidget);
  });

  testWidgets('editing a line shows its actions: sub-task, copy, delete', (tester) async {
    await pumpSheet(tester);
    await expandAll(tester);

    // Task line: copy to next week and delete.
    await tester.tap(find.text('Task p1'));
    await tester.pumpAndSettle();
    expect(find.text('Copy to next week'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(deleted, ['p1']);

    // Sub-task line: add a sub-sub-task under it, typed straight into the sheet.
    await tester.tap(find.text('Task s1'));
    await tester.pumpAndSettle();
    expect(find.text('Copy to next week'), findsNothing);
    await tester.tap(find.widgetWithText(TaskToolButton, 'Sub-task'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Colors');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    expect(added, [('s1', 'Colors')]);

    // Sub-sub-task line: deepest level, so no "Sub-task" action.
    await tester.tap(find.text('Task ss1'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TaskToolButton, 'Sub-task'), findsNothing);
  });

  testWidgets('tapping a check marks the line done', (tester) async {
    await pumpSheet(tester);
    await expandAll(tester);
    await tester.tap(find.byIcon(Icons.check_box_outline_blank_rounded).first);
    await tester.pump();
    expect(toggled, ['s1']);
  });

  testWidgets('new task with sub-tasks is typed at the bottom of the same card', (tester) async {
    await pumpSheet(tester);
    final field = find.byType(TextField).last;
    await tester.tap(field);
    await tester.pumpAndSettle();
    await tester.enterText(field, 'Payroll');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TaskToolButton, 'Sub-task'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Collect timesheets');
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Save 1 task'));
    await tester.pumpAndSettle();

    expect(composed.single.single.toJson()['title'], 'Payroll');
    expect((composed.single.single.toJson()['subtasks'] as List).single['title'], 'Collect timesheets');
  });

  testWidgets('read-only sheet (supervisor view) cannot be edited', (tester) async {
    await pumpSheet(tester, readOnly: true);
    await tester.tap(find.text('Task p1'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Add a task…'), findsNothing);
  });
}
