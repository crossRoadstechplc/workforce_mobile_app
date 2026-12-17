import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/location/location_service.dart';
import '../../../core/theme/app_theme_extension.dart';
import '../../../core/theme/app_typography.dart';
import '../../../l10n/app_localizations.dart';
import '../data/attendance_models.dart';
import 'progress_ring.dart';

class TimeClockStatusCard extends StatelessWidget {
  const TimeClockStatusCard({
    super.key,
    required this.office,
    required this.timesheet,
    required this.elapsed,
    required this.now,
    required this.zoneStatus,
    required this.distanceMeters,
    this.locationAccess = LocationAccess.granted,
    this.locating = false,
    this.skipLocation = false,
    this.unreadNotifications = 0,
    this.onOpenNotifications,
    this.onLocationBannerTap,
    this.recommendedWorkMinutes = 0,
  });

  final OfficeContext office;
  final Timesheet? timesheet;
  final Duration elapsed;
  final DateTime now;
  final LocationZoneStatus zoneStatus;
  final double? distanceMeters;
  final LocationAccess locationAccess;
  final bool locating;
  final bool skipLocation;
  final int unreadNotifications;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onLocationBannerTap;
  final int recommendedWorkMinutes;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final open = timesheet?.isOpen == true;
    final completed = timesheet != null && !timesheet!.isOpen;
    final canReenter = timesheet?.canReCheckIn == true;
    final carriedOver = open && timesheet!.isCarriedOverOpenShift;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final shiftDone = completed && !canReenter;
    final scheduledStart = timesheet?.scheduledCheckIn;
    final scheduledEnd = timesheet?.scheduledCheckOut;
    final scheduledMinutes = scheduledStart != null && scheduledEnd != null
        ? scheduledEnd.difference(scheduledStart).inMinutes
        : recommendedWorkMinutes;
    final dayMinutes = scheduledMinutes > 0 ? scheduledMinutes : 8 * 60;
    final arcProgress = shiftDone ? 1.0 : (open ? elapsed.inMinutes / dayMinutes : 0.0);
    final timeFormat = DateFormat('h:mm a', locale.toString());

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: isDark ? 0.95 : 0.98),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.border.withValues(alpha: 0.9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _headline(
                      l10n,
                      open: open,
                      completed: completed,
                      canReenter: canReenter,
                      carriedOver: carriedOver,
                    ),
                    style: AppType.display(context, size: 17, color: colors.textPrimary),
                  ),
                ),
                if (onOpenNotifications != null)
                  _NotificationIconButton(
                    unread: unreadNotifications,
                    onPressed: onOpenNotifications!,
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Center(
              child: ProgressRing(
                progress: arcProgress,
                started: open || shiftDone,
                color: open && carriedOver ? colors.warning : colors.primary,
                trackColor: colors.border,
                semanticLabel: _headline(
                  l10n,
                  open: open,
                  completed: completed,
                  canReenter: canReenter,
                  carriedOver: carriedOver,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        open ? _formatElapsed(elapsed) : timeFormat.format(now),
                        style: AppType.mono(size: 34, color: colors.textPrimary),
                      ),
                    ),
                    if (scheduledStart != null && scheduledEnd != null) ...[
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${timeFormat.format(scheduledStart)} – ${timeFormat.format(scheduledEnd)}',
                          style: AppType.mono(size: 11.5, color: colors.textSecondary),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: _StatusLine(
                open: open,
                completed: completed,
                canReenter: canReenter,
                carriedOver: carriedOver,
                timesheet: timesheet,
              ),
            ),
            if (timesheet != null || recommendedWorkMinutes > 0) ...[
              const SizedBox(height: 8),
              _WorkedSummary(
                timesheet: timesheet,
                open: open,
                elapsed: elapsed,
                l10n: l10n,
                recommendedWorkMinutes: recommendedWorkMinutes,
              ),
            ],
            if (carriedOver) ...[
              const SizedBox(height: 8),
              Text(
                l10n.openShiftFrom(_formatShiftDate(timesheet!.workDate ?? timesheet!.actualCheckIn, locale)),
                style: TextStyle(fontSize: 12, color: colors.warning, fontWeight: FontWeight.w500, height: 1.35),
              ),
            ],
            const SizedBox(height: 14),
            _LocationBanner(
              officeName: office.name ?? '',
              zoneStatus: zoneStatus,
              locationAccess: locationAccess,
              locating: locating,
              distanceMeters: distanceMeters,
              skipLocation: skipLocation,
              detail: _locationDetail(l10n, locale, open: open, completed: completed, carriedOver: carriedOver),
              onTap: onLocationBannerTap,
            ),
          ],
        ),
      ),
    );
  }

  String _headline(
    AppLocalizations l10n, {
    required bool open,
    required bool completed,
    required bool canReenter,
    required bool carriedOver,
  }) {
    if (carriedOver) return l10n.openShiftPending;
    if (open) return l10n.readyToCheckOut;
    if (canReenter) return l10n.readyToCheckInAgain;
    if (completed) return l10n.shiftComplete;
    return l10n.readyToCheckIn;
  }

  String? _locationDetail(
    AppLocalizations l10n,
    Locale locale, {
    required bool open,
    required bool completed,
    required bool carriedOver,
  }) {
    if (open && timesheet != null) {
      return carriedOver
          ? l10n.checkedInOnAt(
              _formatShiftDate(timesheet!.actualCheckIn, locale),
              DateFormat('h:mm a', locale.toString()).format(timesheet!.actualCheckIn),
            )
          : l10n.checkedInAt(DateFormat('h:mm a', locale.toString()).format(timesheet!.actualCheckIn));
    }
    if (completed && timesheet?.actualCheckOut != null) {
      final checkOutAt = timesheet!.checkOutSource == 'SYSTEM' && timesheet!.scheduledCheckOut != null
          ? timesheet!.scheduledCheckOut!
          : timesheet!.actualCheckOut!;
      return l10n.timeRange(
        DateFormat('h:mm a', locale.toString()).format(timesheet!.actualCheckIn),
        DateFormat('h:mm a', locale.toString()).format(checkOutAt),
      );
    }
    return null;
  }

  String _formatShiftDate(DateTime value, Locale locale) => DateFormat('EEE, MMM d', locale.toString()).format(value);

  String _formatElapsed(Duration value) {
    final hours = value.inHours;
    final minutes = value.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }
}

class _LocationBanner extends StatelessWidget {
  const _LocationBanner({
    required this.officeName,
    required this.zoneStatus,
    required this.locationAccess,
    required this.locating,
    required this.distanceMeters,
    this.detail,
    this.skipLocation = false,
    this.onTap,
  });

  final String officeName;
  final LocationZoneStatus zoneStatus;
  final LocationAccess locationAccess;
  final bool locating;
  final double? distanceMeters;
  final String? detail;
  final bool skipLocation;
  final VoidCallback? onTap;

  String? _permissionHint(AppLocalizations l10n) {
    if (skipLocation) return null;
    return switch (locationAccess) {
      LocationAccess.permissionRequired => kIsWeb
          ? '${l10n.locationPermissionHint}\n${l10n.locationPermissionWebHint}'
          : l10n.locationPermissionHint,
      LocationAccess.permissionDeniedForever =>
        kIsWeb ? l10n.locationPermissionWebHint : l10n.locationPermissionBlockedHint,
      LocationAccess.servicesDisabled => l10n.locationServicesOffHint,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = context.l10n;
    final permissionHint = _permissionHint(l10n);
    final needsPermission = permissionHint != null;

    final (Color tone, Color bg, IconData icon, String label) = skipLocation
        ? (colors.success, colors.successBg, Icons.desktop_windows_rounded, l10n.companyPcLocation)
        : needsPermission
            ? (
                colors.primary,
                colors.primary.withValues(alpha: 0.12),
                Icons.location_searching_rounded,
                l10n.locationTapToAllow,
              )
            : switch (zoneStatus) {
                LocationZoneStatus.inside => (
                    colors.success,
                    colors.successBg,
                    Icons.verified_rounded,
                    l10n.authorizedLocation,
                  ),
                LocationZoneStatus.outside => (
                    colors.warning,
                    colors.warningBg,
                    Icons.location_off_rounded,
                    l10n.outsideAuthorized,
                  ),
                LocationZoneStatus.unknown => (
                    colors.textSecondary,
                    colors.muted,
                    locating ? Icons.my_location_rounded : Icons.location_disabled_rounded,
                    locating ? l10n.locatingLocation : l10n.locationUnavailable,
                  ),
              };

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: needsPermission ? Border.all(color: tone.withValues(alpha: 0.35)) : null,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: tone),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: tone)),
                    const SizedBox(height: 2),
                    Text(
                      officeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: colors.textPrimary),
                    ),
                    if (permissionHint != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          permissionHint,
                          style: TextStyle(fontSize: 12, color: colors.textSecondary, height: 1.35),
                        ),
                      )
                    else if (!skipLocation && zoneStatus == LocationZoneStatus.outside && distanceMeters != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(l10n.metersAway(distanceMeters!.round()), style: TextStyle(fontSize: 12, color: tone)),
                      )
                    else if (skipLocation)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          detail ?? l10n.locationNotRequired,
                          style: TextStyle(fontSize: 12, color: colors.textSecondary),
                        ),
                      )
                    else if (detail != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(detail!, style: TextStyle(fontSize: 12, color: colors.textSecondary)),
                      )
                    else if (!skipLocation &&
                        zoneStatus == LocationZoneStatus.unknown &&
                        !locating &&
                        onTap != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          l10n.locationTapToAllow,
                          style: TextStyle(fontSize: 12, color: colors.textSecondary, height: 1.35),
                        ),
                      ),
                  ],
                ),
              ),
              if (onTap != null) Icon(Icons.chevron_right_rounded, size: 20, color: tone),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorkedSummary extends StatelessWidget {
  const _WorkedSummary({
    required this.timesheet,
    required this.open,
    required this.elapsed,
    required this.l10n,
    required this.recommendedWorkMinutes,
  });
  final Timesheet? timesheet;
  final bool open;
  final Duration elapsed;
  final AppLocalizations l10n;
  final int recommendedWorkMinutes;

  int get _scheduledMinutes {
    final start = timesheet?.scheduledCheckIn;
    final end = timesheet?.scheduledCheckOut;
    if (start != null && end != null) {
      return end.difference(start).inMinutes.clamp(0, 24 * 60);
    }
    return recommendedWorkMinutes;
  }

  String _fmtMinutes(int minutes) {
    final total = minutes.abs();
    if (total <= 0) return '0m';
    final days = total ~/ 1440;
    final hours = (total % 1440) ~/ 60;
    final m = total % 60;
    final parts = <String>[];
    if (days > 0) parts.add('${days}d');
    if (hours > 0) parts.add('${hours}h');
    if (m > 0 || parts.isEmpty) parts.add('${m}m');
    return parts.join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final worked = timesheet == null ? 0 : (open ? elapsed.inMinutes : timesheet!.workedMinutes);
    final scheduled = _scheduledMinutes;
    if (scheduled <= 0 && worked <= 0) return const SizedBox.shrink();

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 6,
      children: [
        if (timesheet != null) _Chip(label: l10n.timeClockWorked(_fmtMinutes(worked)), colors: colors),
        if (scheduled > 0) _Chip(label: l10n.timeClockScheduled(_fmtMinutes(scheduled)), colors: colors),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.colors});
  final String label;
  final AppColorsExtension colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colors.muted,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: colors.textSecondary)),
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({
    required this.open,
    required this.completed,
    required this.canReenter,
    required this.carriedOver,
    required this.timesheet,
  });

  final bool open;
  final bool completed;
  final bool canReenter;
  final bool carriedOver;
  final Timesheet? timesheet;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = context.l10n;
    final (Color dot, String label) = switch ((open, completed, canReenter, carriedOver, timesheet?.lateMinutes ?? 0)) {
      (true, _, _, true, _) => (colors.warning, l10n.openShiftPending),
      (true, _, _, _, int l) when l > 0 => (colors.warning, l10n.checkedInLate),
      (true, _, _, _, _) => (colors.success, l10n.checkedIn),
      (_, _, true, _, _) => (colors.warning, l10n.checkedOutCanReturn),
      (_, true, _, _, _) => (colors.success, l10n.attendanceCompleted),
      _ => (colors.textSecondary, l10n.notCheckedIn),
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: dot)),
      ],
    );
  }
}

class _NotificationIconButton extends StatelessWidget {
  const _NotificationIconButton({required this.unread, required this.onPressed});
  final int unread;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return IconButton(
      tooltip: context.l10n.notificationsTooltip,
      onPressed: onPressed,
      visualDensity: VisualDensity.compact,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(Icons.notifications_outlined, size: 22, color: colors.textSecondary),
          if (unread > 0)
            Positioned(
              right: -1,
              top: -1,
              child: Container(
                padding: unread > 9 ? const EdgeInsets.symmetric(horizontal: 4, vertical: 1) : EdgeInsets.zero,
                constraints: BoxConstraints(minWidth: unread > 9 ? 16 : 8, minHeight: unread > 9 ? 16 : 8),
                decoration: BoxDecoration(
                  color: colors.error,
                  shape: unread > 9 ? BoxShape.rectangle : BoxShape.circle,
                  borderRadius: unread > 9 ? BorderRadius.circular(8) : null,
                  border: Border.all(color: colors.surface, width: 1.5),
                ),
                child: unread > 9
                    ? Text('$unread', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700))
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}
