import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workforce_employee_app/core/theme/app_theme.dart';
import 'package:workforce_employee_app/features/weekly_tasks/data/weekly_task_models.dart';
import 'package:workforce_employee_app/features/weekly_tasks/presentation/task_composer.dart';
import 'package:workforce_employee_app/l10n/app_localizations.dart';

void main() {
  final week = DateTime(2026, 12, 14);

  Future<List<List<WeeklyTaskDraft>>> pumpComposer(WidgetTester tester) async {
    final saved = <List<WeeklyTaskDraft>>[];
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
          body: TaskComposer(
            weekStart: week,
            onSave: (drafts) async {
              saved.add(drafts);
              return true;
            },
          ),
        ),
      ),
    );
    return saved;
  }

  Future<void> typeLine(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField).last, text);
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
  }

  testWidgets('Enter adds lines, Tab nests a sub-task, Shift+Tab goes back to a task', (tester) async {
    final saved = await pumpComposer(tester);
    await tester.tap(find.byType(TextField));
    await tester.pump();

    await typeLine(tester, 'Website redesign');
    // Tab on the new line: it becomes a sub-task of "Website redesign".
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await typeLine(tester, 'Wireframes');
    // New lines keep the level of the line above: this one is a sub-task too.
    await typeLine(tester, 'Copy review');

    // Shift+Tab on the next line: a new top-level task.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    await tester.enterText(find.byType(TextField).last, 'Payroll report');
    await tester.pump();

    expect(find.text('Save 2 tasks'), findsOneWidget);
    await tester.tap(find.text('Save 2 tasks'));
    await tester.pumpAndSettle();

    expect(saved, hasLength(1));
    final drafts = saved.single;
    expect(drafts.map((d) => d.title), ['Website redesign', 'Payroll report']);
    expect(drafts.first.subtasks.map((s) => s.title), ['Wireframes', 'Copy review']);
    expect(drafts.last.subtasks, isEmpty);
    expect(drafts.every((d) => d.weekStart == week), isTrue);

    // Cleared back to one empty line.
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('Enter on an empty sub-task line moves it back to a task; first line cannot indent', (tester) async {
    final saved = await pumpComposer(tester);
    await tester.tap(find.byType(TextField));
    await tester.pump();

    // Tab on the very first line does nothing: there is no task above it.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await typeLine(tester, 'Budget');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await typeLine(tester, 'Collect invoices');
    // Empty sub-task + Enter -> back to a task line (like ending a Word sub-list).
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    await tester.enterText(find.byType(TextField).last, 'Hiring');
    await tester.pump();

    // Ctrl+Enter saves.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();

    final drafts = saved.single;
    expect(drafts.map((d) => d.title), ['Budget', 'Hiring']);
    expect(drafts.first.subtasks.map((s) => s.title), ['Collect invoices']);
  });

  testWidgets('phone flow: buttons build task → sub-task → sub-sub-task without Tab', (tester) async {
    final saved = await pumpComposer(tester);
    await tester.tap(find.byType(TextField));
    await tester.pump();

    Future<void> press(String label) async {
      await tester.tap(find.widgetWithText(OutlinedButton, label));
      await tester.pump();
    }

    Future<void> type(String text) async {
      await tester.enterText(find.byType(TextField).last, text);
      await tester.pump();
    }

    await type('Website');
    await press('New line');
    await press('Sub-task');
    await type('Design');
    await press('New line');
    await press('Sub-task');
    await type('Wireframes');
    await press('New line'); // stays at the third level
    await type('Colors');
    await press('New line');
    await press('Back');
    await type('Launch');
    await press('New line');
    await press('Back');
    await type('Payroll');

    // The third level is the deepest: Sub-task is disabled on a sub-sub-task line.
    await tester.tap(find.byType(TextField).at(2));
    await tester.pumpAndSettle();
    expect(tester.widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Sub-task')).onPressed, isNull);

    await tester.tap(find.text('Save 2 tasks'));
    await tester.pumpAndSettle();

    final drafts = saved.single;
    expect(drafts.map((d) => d.title), ['Website', 'Payroll']);
    final website = drafts.first.toJson();
    expect(website['subtasks'], [
      {
        'title': 'Design',
        'status': 'PLANNED',
        'subtasks': [
          {'title': 'Wireframes', 'status': 'PLANNED'},
          {'title': 'Colors', 'status': 'PLANNED'},
        ],
      },
      {'title': 'Launch', 'status': 'PLANNED'},
    ]);
  });

  testWidgets('Remove deletes the current line', (tester) async {
    final saved = await pumpComposer(tester);
    await tester.tap(find.byType(TextField));
    await tester.pump();
    await tester.enterText(find.byType(TextField).last, 'Keep');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    await tester.enterText(find.byType(TextField).last, 'Drop');
    await tester.pump();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Remove'));
    await tester.pump();
    expect(find.byType(TextField), findsOneWidget);

    await tester.tap(find.text('Save 1 task'));
    await tester.pumpAndSettle();
    expect(saved.single.map((d) => d.title), ['Keep']);
  });
}
