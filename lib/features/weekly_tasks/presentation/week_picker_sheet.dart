import 'package:flutter/material.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme_extension.dart';
import '../data/weekly_task_models.dart';
import 'task_labels.dart';

/// Bottom sheet listing the numbered weeks of a year ("Week 51 · Dec 14 – 20, 2026").
/// Returns the chosen week's Monday.
Future<DateTime?> showWeekPickerSheet(BuildContext context, {required DateTime selected}) {
  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scroll) => _WeekPicker(selected: TaskDates.weekStart(selected), scroll: scroll),
    ),
  );
}

class _WeekPicker extends StatefulWidget {
  const _WeekPicker({required this.selected, required this.scroll});
  final DateTime selected;
  final ScrollController scroll;

  @override
  State<_WeekPicker> createState() => _WeekPickerState();
}

class _WeekPickerState extends State<_WeekPicker> {
  static const _rowHeight = 52.0;
  late int year = TaskDates.isoWeek(widget.selected).year;
  final thisWeek = TaskDates.weekStart(DateTime.now());

  @override
  void initState() {
    super.initState();
    // Scroll so the selected week is near the top.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final index = TaskDates.isoWeek(widget.selected).number - 1;
      if (widget.scroll.hasClients) {
        widget.scroll.jumpTo((index - 2).clamp(0, 60) * _rowHeight);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final weeks = TaskDates.weeksOfYear(year);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.tasksPickWeek,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(onPressed: () => setState(() => year--), icon: const Icon(Icons.chevron_left_rounded)),
              Text('$year', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              IconButton(onPressed: () => setState(() => year++), icon: const Icon(Icons.chevron_right_rounded)),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            controller: widget.scroll,
            itemExtent: _rowHeight,
            itemCount: weeks.length,
            itemBuilder: (context, i) {
              final w = weeks[i];
              final isSelected = w.start == widget.selected;
              final isThisWeek = w.start == thisWeek;
              return ListTile(
                selected: isSelected,
                selectedTileColor: colors.primary.withValues(alpha: 0.08),
                leading: SizedBox(
                  width: 40,
                  child: Text(
                    '${w.number}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: isSelected ? colors.primary : colors.textSecondary,
                    ),
                  ),
                ),
                title: Text(weekDates(w.start)),
                trailing: isThisWeek
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: colors.successBg, borderRadius: BorderRadius.circular(999)),
                        child: Text(
                          l10n.tasksThisWeek,
                          style: TextStyle(color: colors.success, fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      )
                    : null,
                onTap: () => Navigator.pop(context, w.start),
              );
            },
          ),
        ),
      ],
    );
  }
}
