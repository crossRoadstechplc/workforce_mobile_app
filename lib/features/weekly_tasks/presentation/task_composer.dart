import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme_extension.dart';
import '../data/weekly_task_models.dart';

/// Word-style checklist for adding tasks, written straight onto the page (no dialog).
/// Three levels: task → sub-task → sub-sub-task.
///
/// Keyboard:
/// * **Enter**: next line at the same level (on an empty indented line it steps back one level)
/// * **Tab** / **Shift+Tab**: one level in / out
/// * **Backspace** on an empty line: step out, then remove the line
/// * **↑ / ↓**: move between lines, **Ctrl/⌘+Enter**: save, **Esc**: leave the list
///
/// Phones have no Tab key, so the same actions are buttons under the list:
/// Back (out), Sub-task (in), New line and Remove, each acting on the line being typed.
class TaskComposer extends StatefulWidget {
  const TaskComposer({super.key, required this.weekStart, required this.onSave});

  final DateTime weekStart;

  /// Returns true when the tasks were created; the list is cleared then.
  final Future<bool> Function(List<WeeklyTaskDraft> drafts) onSave;

  @override
  State<TaskComposer> createState() => TaskComposerState();
}

class _Line {
  _Line(this.level, this.focus, [String text = '']) : controller = TextEditingController(text: text);

  /// 0 = task, 1 = sub-task, 2 = sub-sub-task.
  int level;
  final TextEditingController controller;
  final FocusNode focus;

  String get title => controller.text.trim();

  void dispose() {
    controller.dispose();
    focus.dispose();
  }
}

/// Builder node while turning lines into drafts.
class _Node {
  _Node(this.title);
  final String title;
  final List<_Node> children = [];

  SubtaskDraft toSubtask() => SubtaskDraft(title, WeeklyTaskStatus.planned, [for (final c in children) c.toSubtask()]);
}

class TaskComposerState extends State<TaskComposer> with AutomaticKeepAliveClientMixin {
  final List<_Line> _lines = [];

  /// Typed lines survive the composer scrolling out of the page's list.
  @override
  bool get wantKeepAlive => true;

  /// Line the buttons act on (the last one that had focus).
  int _active = 0;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _lines.add(_newLine(0));
  }

  @override
  void dispose() {
    for (final l in _lines) {
      l.dispose();
    }
    super.dispose();
  }

  _Line _newLine(int level, [String text = '']) {
    late final _Line line;
    final focus = FocusNode(onKeyEvent: (_, e) => _onKey(line, e));
    line = _Line(level, focus, text);
    focus.addListener(() {
      if (!mounted) return;
      setState(() {
        if (focus.hasFocus) _active = _lines.indexOf(line);
      });
    });
    return line;
  }

  bool get _hasFocus => _lines.any((l) => l.focus.hasFocus);
  bool get _hasText => _lines.any((l) => l.title.isNotEmpty);
  int get _activeIndex => _active.clamp(0, _lines.length - 1);

  /// Focus a line with the cursor at the end, once it is on screen.
  void _focus(int index) {
    if (index < 0 || index >= _lines.length) return;
    final line = _lines[index];
    // The buttons act on this line right away, even before the focus change lands.
    _active = index;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      line.focus.requestFocus();
      line.controller.selection = TextSelection.collapsed(offset: line.controller.text.length);
    });
  }

  /// Puts the cursor on the last line (the page's "Add task" button).
  void start() => _focus(_lines.length - 1);

  // ---------------------------------------------------------------------------
  // Editing
  // ---------------------------------------------------------------------------

  /// A line can be at most one level deeper than the line above it (the first line is a task).
  void _normalize() {
    for (var k = 0; k < _lines.length; k++) {
      final max = k == 0 ? 0 : math.min(_lines[k - 1].level + 1, maxTaskLevel);
      if (_lines[k].level > max) _lines[k].level = max;
    }
  }

  bool _canIndent(int i) =>
      i > 0 && i < _lines.length && _lines[i].level < math.min(_lines[i - 1].level + 1, maxTaskLevel);

  bool _canOutdent(int i) => i >= 0 && i < _lines.length && _lines[i].level > 0;

  void _indent(int i) {
    if (!_canIndent(i)) return;
    setState(() => _lines[i].level += 1);
  }

  void _outdent(int i) {
    if (!_canOutdent(i)) return;
    setState(() {
      _lines[i].level -= 1;
      _normalize();
    });
  }

  void _enter(_Line line) {
    final i = _lines.indexOf(line);
    if (i < 0) return;
    if (line.title.isEmpty) {
      // Like a Word list: Enter on an empty indented line steps back a level.
      _outdent(i);
      _focus(i);
      return;
    }
    setState(() => _lines.insert(i + 1, _newLine(line.level)));
    _focus(i + 1);
  }

  void _remove(int i) {
    if (i < 0 || i >= _lines.length) return;
    if (_lines.length == 1) {
      _lines.first.controller.clear();
      setState(() {});
      _focus(0);
      return;
    }
    final removed = _lines.removeAt(i);
    setState(_normalize);
    _focus(i == 0 ? 0 : i - 1);
    // The field still uses its controller / focus node during this frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
  }

  KeyEventResult _onKey(_Line line, KeyEvent e) {
    if (e is KeyUpEvent || _busy) return KeyEventResult.ignored;
    final key = e.logicalKey;
    final kb = HardwareKeyboard.instance;
    final i = _lines.indexOf(line);

    if (key == LogicalKeyboardKey.tab) {
      kb.isShiftPressed ? _outdent(i) : _indent(i);
      return KeyEventResult.handled;
    }
    if ((key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.numpadEnter) &&
        (kb.isControlPressed || kb.isMetaPressed)) {
      _save();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.backspace && line.controller.text.isEmpty) {
      if (line.level > 0) {
        _outdent(i);
      } else {
        _remove(i);
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp && i > 0) {
      _focus(i - 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown && i < _lines.length - 1) {
      _focus(i + 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape) {
      line.focus.unfocus();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  // ---------------------------------------------------------------------------
  // Save
  // ---------------------------------------------------------------------------

  /// Lines as task trees. Blank lines are skipped; an indented line with no line above it
  /// at the level before (that one was left blank) moves up until it has a parent.
  List<WeeklyTaskDraft> _toDrafts() {
    final roots = <_Node>[];
    final lastAt = List<_Node?>.filled(maxTaskLevel + 1, null);
    for (final l in _lines) {
      var level = l.level;
      if (l.title.isEmpty) {
        // A blank line closes everything at its level and below.
        for (var k = level; k <= maxTaskLevel; k++) {
          lastAt[k] = null;
        }
        continue;
      }
      while (level > 0 && lastAt[level - 1] == null) {
        level--;
      }
      final node = _Node(l.title);
      if (level == 0) {
        roots.add(node);
      } else {
        lastAt[level - 1]!.children.add(node);
      }
      lastAt[level] = node;
      for (var k = level + 1; k <= maxTaskLevel; k++) {
        lastAt[k] = null;
      }
    }
    return [
      for (final r in roots)
        WeeklyTaskDraft(
          weekStart: widget.weekStart,
          title: r.title,
          subtasks: [for (final c in r.children) c.toSubtask()],
        ),
    ];
  }

  void _clear() {
    final old = List.of(_lines);
    setState(() {
      _lines
        ..clear()
        ..add(_newLine(0));
      _active = 0;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final l in old) {
        l.dispose();
      }
    });
  }

  Future<void> _save() async {
    final drafts = _toDrafts();
    if (drafts.isEmpty || _busy) return;
    setState(() => _busy = true);
    try {
      final ok = await widget.onSave(drafts);
      if (ok && mounted) _clear();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  String _hint(BuildContext context, int i) {
    final l10n = context.l10n;
    if (_lines[i].level > 0) return l10n.tasksComposerSubtaskHint;
    return i == 0 ? l10n.tasksComposerHint : l10n.tasksComposerNextHint;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colors = context.appColors;
    final active = _hasFocus || _hasText;

    // Sits at the bottom of the week sheet card, lined up with its lines.
    // Taps on the buttons below must not take focus away from the line being typed.
    return TextFieldTapRegion(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < _lines.length; i++)
              _LineField(
                key: ObjectKey(_lines[i]),
                line: _lines[i],
                hint: _hint(context, i),
                enabled: !_busy,
                onSubmitted: () => _enter(_lines[i]),
                onChanged: () => setState(() {}),
              ),
            if (active) ...[
              const SizedBox(height: 6),
              Divider(height: 1, color: colors.border),
              const SizedBox(height: 8),
              _footer(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _footer(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final i = _activeIndex;
    final count = _toDrafts().length;

    void act(void Function(int) fn) {
      fn(i);
      _focus(_activeIndex);
    }

    final tools = Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        TaskToolButton(
          icon: Icons.format_indent_decrease_rounded,
          label: l10n.tasksComposerOutdent,
          onPressed: _busy || !_canOutdent(i) ? null : () => act(_outdent),
        ),
        TaskToolButton(
          icon: Icons.format_indent_increase_rounded,
          label: l10n.tasksComposerIndent,
          onPressed: _busy || !_canIndent(i) ? null : () => act(_indent),
        ),
        TaskToolButton(
          icon: Icons.keyboard_return_rounded,
          label: l10n.tasksComposerNewLine,
          onPressed: _busy ? null : () => _enter(_lines[i]),
        ),
        TaskToolButton(
          icon: Icons.backspace_outlined,
          label: l10n.tasksComposerRemoveLine,
          onPressed: _busy ? null : () => _remove(i),
        ),
      ],
    );

    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_hasText) TextButton(onPressed: _busy ? null : _clear, child: Text(l10n.cancel)),
        const SizedBox(width: 4),
        FilledButton(
          onPressed: count == 0 || _busy ? null : _save,
          child: _busy
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(count == 0 ? l10n.save : l10n.tasksComposerSave(count)),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= 640;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (wide)
              Row(
                children: [
                  Expanded(child: tools),
                  actions,
                ],
              )
            else ...[
              tools,
              const SizedBox(height: 8),
              Align(alignment: Alignment.centerRight, child: actions),
            ],
            // Keyboard shortcuts only matter with a keyboard: shown on wide screens.
            if (wide)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(l10n.tasksComposerKeys, style: TextStyle(color: colors.textSecondary, fontSize: 12)),
              ),
          ],
        );
      },
    );
  }
}

/// A clear, thumb-sized action (phones have no Tab key); also used under a line being edited.
class TaskToolButton extends StatelessWidget {
  const TaskToolButton({super.key, required this.icon, required this.label, required this.onPressed, this.color});
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onPressed,
    icon: Icon(icon, size: 18),
    label: Text(label),
    style: OutlinedButton.styleFrom(
      foregroundColor: color,
      minimumSize: const Size(0, 40),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    ),
  );
}

/// One checklist line: an empty check (circle for a task, square for a sub-task, as in the sheet)
/// and a borderless text field, indented one step per level.
class _LineField extends StatelessWidget {
  const _LineField({
    super.key,
    required this.line,
    required this.hint,
    required this.enabled,
    required this.onSubmitted,
    required this.onChanged,
  });

  final _Line line;
  final String hint;
  final bool enabled;
  final VoidCallback onSubmitted;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final level = line.level;
    return AnimatedPadding(
      duration: const Duration(milliseconds: 120),
      padding: EdgeInsets.only(left: 28.0 * level),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Icon(
                level == 0 ? Icons.radio_button_unchecked_rounded : Icons.check_box_outline_blank_rounded,
                size: level == 0 ? 20 : (level == 1 ? 18 : 16),
                color: colors.textSecondary.withValues(alpha: 0.7),
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: line.controller,
              focusNode: line.focus,
              enabled: enabled,
              textCapitalization: TextCapitalization.sentences,
              // "Next" keeps the phone keyboard open; Enter adds the next line instead of moving focus.
              textInputAction: TextInputAction.next,
              onEditingComplete: () {},
              onSubmitted: (_) => onSubmitted(),
              onChanged: (_) => onChanged(),
              inputFormatters: [LengthLimitingTextInputFormatter(200)],
              style: TextStyle(
                fontSize: level == 0 ? 15 : 14,
                fontWeight: level == 0 ? FontWeight.w600 : FontWeight.w400,
              ),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                filled: false,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                hintText: hint,
                hintStyle: TextStyle(color: colors.textSecondary, fontWeight: FontWeight.w400),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
