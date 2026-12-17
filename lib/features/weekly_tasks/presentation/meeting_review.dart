import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme_extension.dart';
import '../data/weekly_task_models.dart';
import 'task_labels.dart';

String meetingLabel(BuildContext context, WeeklyMeetingStatus? s) {
  final l10n = context.l10n;
  return switch (s) {
    WeeklyMeetingStatus.done => l10n.tasksMeetingDone,
    WeeklyMeetingStatus.partial => l10n.tasksMeetingPartial,
    WeeklyMeetingStatus.notDone => l10n.tasksMeetingNotDone,
    null => l10n.tasksMeetingNotReviewed,
  };
}

IconData meetingIcon(WeeklyMeetingStatus? s) => switch (s) {
  WeeklyMeetingStatus.done => Icons.check_circle_rounded,
  WeeklyMeetingStatus.partial => Icons.incomplete_circle_rounded,
  WeeklyMeetingStatus.notDone => Icons.cancel_rounded,
  null => Icons.radio_button_unchecked_rounded,
};

/// Same hues as task status: done green, partial amber, not done red, not reviewed gray.
(Color fg, Color bg) meetingColors(BuildContext context, WeeklyMeetingStatus? s) {
  final c = context.appColors;
  return switch (s) {
    WeeklyMeetingStatus.done => (c.success, c.successBg),
    WeeklyMeetingStatus.partial => (c.warning, c.warningBg),
    WeeklyMeetingStatus.notDone => (c.error, c.errorBg),
    null => (c.textSecondary, c.muted),
  };
}

class MeetingStatusPill extends StatelessWidget {
  const MeetingStatusPill({super.key, required this.status});
  final WeeklyMeetingStatus? status;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = meetingColors(context, status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(meetingIcon(status), size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            meetingLabel(context, status),
            style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

/// Meeting outcome for a week: status, general note, private note (reviewers only), who and when.
class MeetingReviewCard extends StatelessWidget {
  const MeetingReviewCard({super.key, required this.review, this.onEdit});
  final WeeklyTaskReview? review;

  /// Set for reviewers (direct supervisor); the employee only reads.
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final r = review;
    final (fg, _) = meetingColors(context, r?.status);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: r == null ? colors.border : fg.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.groups_2_outlined, size: 18, color: colors.textSecondary),
              const SizedBox(width: 6),
              Text(l10n.tasksMeeting, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(width: 8),
              MeetingStatusPill(status: r?.status),
              const Spacer(),
              if (onEdit != null)
                TextButton.icon(
                  onPressed: onEdit,
                  icon: Icon(r == null ? Icons.rate_review_outlined : Icons.edit_outlined, size: 18),
                  label: Text(r == null ? l10n.tasksReviewWeek : l10n.tasksEditReview),
                ),
            ],
          ),
          if (r != null) ...[
            if (r.generalNote != null)
              _NoteLine(icon: Icons.notes_rounded, iconColor: colors.textSecondary, text: r.generalNote!),
            if (r.privateNote != null)
              _NoteLine(icon: Icons.lock_outline_rounded, iconColor: colors.warning, text: r.privateNote!),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '${l10n.tasksReviewedBy(r.reviewedBy)} · ${DateFormat.yMMMd().add_jm().format(r.updatedAt)}',
                style: TextStyle(color: colors.textSecondary, fontSize: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NoteLine extends StatelessWidget {
  const _NoteLine({required this.icon, required this.iconColor, required this.text});
  final IconData icon;
  final Color iconColor;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6, right: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 16, color: iconColor),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
      ],
    ),
  );
}

/// What the review sheet returns: save with values, or clear the review.
sealed class ReviewSheetResult {}

class ReviewSave extends ReviewSheetResult {
  ReviewSave(this.status, this.generalNote, this.privateNote);
  final WeeklyMeetingStatus status;
  final String generalNote;
  final String privateNote;
}

class ReviewClear extends ReviewSheetResult {}

Future<ReviewSheetResult?> showMeetingReviewSheet(
  BuildContext context, {
  required String employeeName,
  required DateTime weekStart,
  WeeklyTaskReview? review,
}) {
  return showModalBottomSheet<ReviewSheetResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (_) => _ReviewSheet(employeeName: employeeName, weekStart: weekStart, review: review),
  );
}

class _ReviewSheet extends StatefulWidget {
  const _ReviewSheet({required this.employeeName, required this.weekStart, this.review});
  final String employeeName;
  final DateTime weekStart;
  final WeeklyTaskReview? review;

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  late WeeklyMeetingStatus? status = widget.review?.status;
  late final general = TextEditingController(text: widget.review?.generalNote ?? '');
  late final private = TextEditingController(text: widget.review?.privateNote ?? '');
  bool submitted = false;

  @override
  void dispose() {
    general.dispose();
    private.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.appColors;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.tasksMeetingReview, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(
              '${widget.employeeName} · ${weekTitle(context, widget.weekStart)}',
              style: TextStyle(color: colors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 16),
            Text(l10n.tasksMeetingOutcome, style: theme.textTheme.labelLarge),
            const SizedBox(height: 6),
            SegmentedButton<WeeklyMeetingStatus>(
              showSelectedIcon: false,
              emptySelectionAllowed: true,
              segments: [
                for (final s in WeeklyMeetingStatus.values)
                  ButtonSegment(value: s, label: Text(meetingLabel(context, s)), icon: Icon(meetingIcon(s), size: 16)),
              ],
              selected: {?status},
              onSelectionChanged: (v) => setState(() => status = v.isEmpty ? status : v.first),
            ),
            if (submitted && status == null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(l10n.tasksReviewPickOutcome, style: TextStyle(color: colors.error, fontSize: 12)),
              ),
            const SizedBox(height: 16),
            TextField(
              controller: general,
              minLines: 2,
              maxLines: 6,
              maxLength: 4000,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.tasksGeneralNote,
                helperText: l10n.tasksGeneralNoteHint,
                alignLabelWithHint: true,
                counterText: '',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: private,
              minLines: 2,
              maxLines: 6,
              maxLength: 4000,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.tasksPrivateNote,
                helperText: l10n.tasksPrivateNoteHint,
                prefixIcon: Icon(Icons.lock_outline_rounded, size: 20, color: colors.warning),
                alignLabelWithHint: true,
                counterText: '',
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                if (widget.review != null)
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: colors.error),
                    onPressed: () => Navigator.pop(context, ReviewClear()),
                    child: Text(l10n.tasksClearReview),
                  ),
                const Spacer(),
                OutlinedButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: () {
                    setState(() => submitted = true);
                    if (status == null) return;
                    Navigator.pop(context, ReviewSave(status!, general.text, private.text));
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: Text(l10n.save),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
