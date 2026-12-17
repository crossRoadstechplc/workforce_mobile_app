import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme_extension.dart';
import '../data/weekly_task_models.dart';
import 'task_composer.dart';
import 'task_labels.dart';

// -----------------------------------------------------------------------------
// The week as one sheet: every task, sub-task and sub-sub-task is a line in a single
// checklist card, written and edited in place like a document. New lines are typed
// at the bottom of the same card ([footer], the composer).
// -----------------------------------------------------------------------------

class WeekSheet extends StatefulWidget {
  const WeekSheet({
    super.key,
    required this.tasks,
    required this.onRename,
    required this.onToggle,
    required this.onStatus,
    required this.onAddChild,
    required this.onDelete,
    required this.onCopyNextWeek,
    this.footer,
    this.emptyText,
  });

  /// Someone else's week (direct supervisor view): no editing.
  const WeekSheet.readOnly({super.key, required this.tasks, this.emptyText})
    : onRename = null,
      onToggle = null,
      onStatus = null,
      onAddChild = null,
      onDelete = null,
      onCopyNextWeek = null,
      footer = null;

  /// Top-level tasks with their nested sub-tasks.
  final List<WeeklyTask> tasks;

  /// Returns true when saved.
  final Future<bool> Function(WeeklyTask task, String title)? onRename;
  final ValueChanged<WeeklyTask>? onToggle;
  final void Function(WeeklyTask task, Offset position)? onStatus;

  /// Adds a line under [parent] (a task or a sub-task).
  final Future<void> Function(WeeklyTask parent, String title)? onAddChild;
  final ValueChanged<WeeklyTask>? onDelete;
  final ValueChanged<WeeklyTask>? onCopyNextWeek;

  /// Shown at the bottom of the card, e.g. the composer for new lines.
  final Widget? footer;

  /// Shown when there are no lines (e.g. a filter matches nothing).
  final String? emptyText;

  bool get readOnly => onRename == null;

  @override
  State<WeekSheet> createState() => _WeekSheetState();
}

class _WeekSheetState extends State<WeekSheet> {
  /// Line being edited.
  String? editingId;

  /// Line with an open "add a line under it" field.
  String? addingUnder;

  /// Lines whose sub-tasks are shown; everything starts folded.
  final Set<String> _expanded = {};

  static Iterable<WeeklyTask> _live(Iterable<WeeklyTask> tasks) => tasks.where((t) => !t.isDeleted);

  List<Widget> _lines(WeeklyTask t, int level) {
    final canNest = !widget.readOnly && level < maxTaskLevel && widget.onAddChild != null;
    final children = _live(t.subtasks).toList();
    final open = _expanded.contains(t.id) || addingUnder == t.id;
    return [
      _SheetLine(
        key: ValueKey(t.id),
        task: t,
        level: level,
        expanded: open,
        onToggleExpand: children.isEmpty
            ? null
            : () => setState(() => open ? _expanded.remove(t.id) : _expanded.add(t.id)),
        editing: editingId == t.id,
        readOnly: widget.readOnly,
        onStartEdit: () => setState(() {
          editingId = t.id;
          addingUnder = null;
        }),
        onEndEdit: () {
          if (mounted && editingId == t.id) setState(() => editingId = null);
        },
        onRename: (title) async => await widget.onRename?.call(t, title) ?? false,
        onToggle: widget.onToggle == null ? null : () => widget.onToggle!(t),
        onStatus: (pos) => widget.onStatus?.call(t, pos),
        onAddChild: canNest
            ? () => setState(() {
                editingId = null;
                addingUnder = t.id;
                _expanded.add(t.id);
              })
            : null,
        onDelete: () => widget.onDelete?.call(t),
        onCopy: level == 0 && widget.onCopyNextWeek != null ? () => widget.onCopyNextWeek!(t) : null,
      ),
      if (open) for (final c in children) ..._lines(c, level + 1),
      if (canNest && addingUnder == t.id)
        _AddLine(
          key: ValueKey('add-${t.id}'),
          level: level + 1,
          onAdd: (title) => widget.onAddChild!(t, title),
          onClose: () {
            if (mounted && addingUnder == t.id) setState(() => addingUnder = null);
          },
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final tasks = _live(widget.tasks).toList();

    // Progress over every line, all levels.
    var total = 0;
    var done = 0;
    for (final t in tasks) {
      for (final x in [t, ...t.liveSubtasks]) {
        total++;
        if (x.status == WeeklyTaskStatus.done) done++;
      }
    }

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (total > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
              child: Row(
                children: [
                  Text(
                    l10n.tasksSubtasksDone(done, total),
                    style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: done / total,
                        minHeight: 4,
                        backgroundColor: colors.muted,
                        valueColor: AlwaysStoppedAnimation(colors.success),
                      ),
                    ),
                  ),
                ],
              ),
            )
          else if (widget.emptyText != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(widget.emptyText!, style: TextStyle(color: colors.textSecondary)),
            ),
          for (var i = 0; i < tasks.length; i++) ...[
            if (i > 0) Divider(height: 9, thickness: 1, indent: 14, endIndent: 14, color: colors.border),
            ..._lines(tasks[i], 0),
          ],
          if (widget.footer != null) ...[
            if (tasks.isNotEmpty) Divider(height: 13, color: colors.border),
            widget.footer!,
          ] else
            const SizedBox(height: 8),
        ],
      ),
    );
  }
}

/// One checklist line: tap the check to mark it done, tap the text to edit it in place.
/// While editing, a row of buttons under it offers status, sub-task, copy and delete.
class _SheetLine extends StatefulWidget {
  const _SheetLine({
    super.key,
    required this.task,
    required this.level,
    required this.expanded,
    required this.onToggleExpand,
    required this.editing,
    required this.readOnly,
    required this.onStartEdit,
    required this.onEndEdit,
    required this.onRename,
    required this.onToggle,
    required this.onStatus,
    required this.onAddChild,
    required this.onDelete,
    required this.onCopy,
  });

  final WeeklyTask task;

  /// 0 = task, 1 = sub-task, 2 = sub-sub-task.
  final int level;

  /// Its sub-tasks are shown; [onToggleExpand] is null when it has none.
  final bool expanded;
  final VoidCallback? onToggleExpand;
  final bool editing;
  final bool readOnly;
  final VoidCallback onStartEdit;
  final VoidCallback onEndEdit;
  final Future<bool> Function(String title) onRename;
  final VoidCallback? onToggle;
  final ValueChanged<Offset> onStatus;

  /// Null at the deepest level.
  final VoidCallback? onAddChild;
  final VoidCallback onDelete;

  /// Top-level tasks only.
  final VoidCallback? onCopy;

  @override
  State<_SheetLine> createState() => _SheetLineState();
}

class _SheetLineState extends State<_SheetLine> {
  final controller = TextEditingController();
  late final focus = FocusNode(
    onKeyEvent: (_, e) {
      if (e is KeyDownEvent && e.logicalKey == LogicalKeyboardKey.escape) {
        _closed = true;
        widget.onEndEdit();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    },
  );
  bool busy = false;

  /// Set once this edit is finished, so losing focus afterwards doesn't save again.
  bool _closed = false;

  WeeklyTask get task => widget.task;

  @override
  void initState() {
    super.initState();
    focus.addListener(() {
      if (!focus.hasFocus) _save();
    });
    if (widget.editing) _open();
  }

  @override
  void didUpdateWidget(covariant _SheetLine old) {
    super.didUpdateWidget(old);
    if (widget.editing && !old.editing) _open();
    // Another line was opened while this one still had changes: keep them.
    if (old.editing && !widget.editing && !_closed) {
      _closed = true;
      final t = controller.text.trim();
      if (t.isNotEmpty && t != task.title) widget.onRename(t);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    focus.dispose();
    super.dispose();
  }

  void _open() {
    _closed = false;
    controller.text = task.title;
    controller.selection = TextSelection.collapsed(offset: controller.text.length);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.editing) focus.requestFocus();
    });
  }

  /// Saves the title if it changed and closes the editor; false when saving failed.
  Future<bool> _save() async {
    if (!widget.editing || busy || _closed || !mounted) return true;
    final t = controller.text.trim();
    if (t.isEmpty || t == task.title) {
      _closed = true;
      widget.onEndEdit();
      return true;
    }
    setState(() => busy = true);
    final ok = await widget.onRename(t);
    if (!mounted) return ok;
    setState(() => busy = false);
    if (ok) {
      _closed = true;
      widget.onEndEdit();
    } else {
      focus.requestFocus();
    }
    return ok;
  }

  Future<void> _then(VoidCallback action) async {
    if (await _save()) action();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final level = widget.level;
    final done = task.status == WeeklyTaskStatus.done;
    final editing = widget.editing && !widget.readOnly;
    final flagged = task.status == WeeklyTaskStatus.inProgress || task.status == WeeklyTaskStatus.blocked;
    final live = task.liveSubtasks;

    final textStyle = TextStyle(
      fontSize: level == 0 ? 15 : (level == 1 ? 14 : 13.5),
      fontWeight: level == 0 ? FontWeight.w600 : FontWeight.w400,
      height: 1.3,
      color: done && !editing ? colors.textSecondary : null,
      decoration: done && !editing ? TextDecoration.lineThrough : null,
    );

    final check = Semantics(
      checked: done,
      button: widget.onToggle != null,
      child: InkResponse(
        radius: 20,
        onTap: widget.readOnly || busy ? null : widget.onToggle,
        child: SizedBox(
          width: 30,
          height: 40,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Icon(
              done
                  ? (level == 0 ? Icons.check_circle_rounded : Icons.check_box_rounded)
                  : (level == 0 ? Icons.radio_button_unchecked_rounded : Icons.check_box_outline_blank_rounded),
              size: level == 0 ? 20 : (level == 1 ? 18 : 16),
              color: done ? (level == 0 ? colors.success : colors.primary) : colors.textSecondary,
            ),
          ),
        ),
      ),
    );

    final Widget body;
    if (editing) {
      body = TextField(
        controller: controller,
        focusNode: focus,
        enabled: !busy,
        textCapitalization: TextCapitalization.sentences,
        inputFormatters: [LengthLimitingTextInputFormatter(200)],
        style: textStyle,
        decoration: const InputDecoration(
          isDense: true,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 10),
        ),
        onSubmitted: (_) => _save(),
      );
    } else {
      body = InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: widget.readOnly ? null : widget.onStartEdit,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(task.title, style: textStyle),
        ),
      );
    }

    final row = Row(
      children: [
        check,
        Expanded(child: body),
        if (busy)
          const Padding(
            padding: EdgeInsets.all(8),
            child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
          )
        else if (!editing) ...[
          if (flagged)
            Builder(
              builder: (ctx) => IconButton(
                tooltip: statusLabel(context, task.status),
                visualDensity: VisualDensity.compact,
                onPressed: widget.readOnly
                    ? null
                    : () {
                        final box = ctx.findRenderObject() as RenderBox;
                        widget.onStatus(box.localToGlobal(Offset(0, box.size.height)));
                      },
                icon: Icon(statusIcon(task.status), size: 18, color: statusColor(context, task.status)),
              ),
            ),
          if (task.isLateEntry) const Padding(padding: EdgeInsets.only(left: 4), child: LatePill()),
        ],
        if (widget.onToggleExpand != null && live.isNotEmpty)
          _FoldButton(
            done: task.subtasksDone,
            total: live.length,
            expanded: widget.expanded,
            onTap: widget.onToggleExpand!,
          ),
      ],
    );

    final indent = 12.0 + 28 * level;
    if (!editing) {
      return Padding(padding: EdgeInsets.fromLTRB(indent, 0, 12, 0), child: row);
    }

    return TextFieldTapRegion(
      child: Container(
        color: colors.primary.withValues(alpha: 0.05),
        padding: EdgeInsets.fromLTRB(indent, 0, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            row,
            Padding(
              padding: const EdgeInsets.only(left: 30),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  Builder(
                    builder: (ctx) => TaskToolButton(
                      icon: statusIcon(task.status),
                      label: statusLabel(context, task.status),
                      color: statusColor(context, task.status),
                      onPressed: busy
                          ? null
                          : () {
                              final box = ctx.findRenderObject() as RenderBox;
                              final pos = box.localToGlobal(Offset(0, box.size.height));
                              _then(() => widget.onStatus(pos));
                            },
                    ),
                  ),
                  if (widget.onAddChild != null)
                    TaskToolButton(
                      icon: Icons.subdirectory_arrow_right_rounded,
                      label: l10n.tasksComposerIndent,
                      onPressed: busy ? null : () => _then(widget.onAddChild!),
                    ),
                  if (widget.onCopy != null)
                    TaskToolButton(
                      icon: Icons.content_copy_rounded,
                      label: l10n.tasksDuplicateNextWeek,
                      onPressed: busy ? null : () => _then(widget.onCopy!),
                    ),
                  TaskToolButton(
                    icon: Icons.delete_outline_rounded,
                    label: l10n.delete,
                    color: colors.error,
                    onPressed: busy ? null : () => _then(widget.onDelete),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "2/3 ⌄" at the end of a line with sub-tasks: shows or hides them.
class _FoldButton extends StatelessWidget {
  const _FoldButton({required this.done, required this.total, required this.expanded, required this.onTap});
  final int done;
  final int total;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final all = done == total;
    return Tooltip(
      message: expanded ? l10n.tasksHideSubtasks : l10n.tasksShowSubtasks,
      child: Semantics(
        button: true,
        expanded: expanded,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 4, 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$done/$total',
                  style: TextStyle(
                    color: all ? colors.success : colors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                AnimatedRotation(
                  turns: expanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 150),
                  child: Icon(Icons.expand_more_rounded, size: 20, color: colors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A new line typed under an existing one. Enter adds it and keeps the field open for the next;
/// tapping away adds what was typed and closes the field; Esc closes it.
class _AddLine extends StatefulWidget {
  const _AddLine({super.key, required this.level, required this.onAdd, required this.onClose});
  final int level;
  final Future<void> Function(String title) onAdd;
  final VoidCallback onClose;

  @override
  State<_AddLine> createState() => _AddLineState();
}

class _AddLineState extends State<_AddLine> {
  final controller = TextEditingController();
  late final focus = FocusNode(
    onKeyEvent: (_, e) {
      if (e is KeyDownEvent && e.logicalKey == LogicalKeyboardKey.escape) {
        widget.onClose();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    },
  );
  bool busy = false;

  @override
  void initState() {
    super.initState();
    focus.addListener(() async {
      if (focus.hasFocus || busy || !mounted) return;
      if (controller.text.trim().isNotEmpty) await _submit(refocus: false);
      if (mounted) widget.onClose();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) focus.requestFocus();
    });
  }

  @override
  void dispose() {
    controller.dispose();
    focus.dispose();
    super.dispose();
  }

  Future<void> _submit({bool refocus = true}) async {
    final title = controller.text.trim();
    if (title.isEmpty || busy) return;
    setState(() => busy = true);
    try {
      await widget.onAdd(title);
      controller.clear();
    } finally {
      if (mounted) {
        setState(() => busy = false);
        if (refocus) focus.requestFocus();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final level = widget.level;
    return Padding(
      padding: EdgeInsets.fromLTRB(12.0 + 28 * level, 0, 12, 0),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Icon(
                Icons.check_box_outline_blank_rounded,
                size: level == 1 ? 18 : 16,
                color: colors.textSecondary.withValues(alpha: 0.7),
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focus,
              enabled: !busy,
              textCapitalization: TextCapitalization.sentences,
              // "Next" keeps the phone keyboard open for the following line.
              textInputAction: TextInputAction.next,
              onEditingComplete: () {},
              onSubmitted: (_) => _submit(),
              inputFormatters: [LengthLimitingTextInputFormatter(200)],
              style: const TextStyle(fontSize: 14),
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                hintText: l10n.tasksComposerSubtaskHint,
                hintStyle: TextStyle(color: colors.textSecondary),
              ),
            ),
          ),
          if (busy)
            const Padding(
              padding: EdgeInsets.all(8),
              child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
            ),
        ],
      ),
    );
  }
}
