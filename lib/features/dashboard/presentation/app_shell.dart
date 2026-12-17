import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme_extension.dart';
import '../../auth/application/session_controller.dart';
import '../../auth/data/auth_models.dart';
import '../../auth/presentation/context_picker.dart';
import '../../chat/application/chat_controller.dart';
import '../../company_assets/application/company_asset_controller.dart';
import '../../evaluation/application/evaluation_controller.dart';
import '../../leave/application/leave_controller.dart';
import '../../notifications/application/notification_controller.dart';
import '../../reports/application/report_controller.dart';
import '../application/shell_refresh.dart';
import 'app_drawer.dart';
import 'app_update_card.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  bool _refreshing = false;

  Future<void> _refreshCurrentTab() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    try {
      final path = GoRouterState.of(context).uri.path;
      await refreshForRoute(ref, path);
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  String _titleFor(String location, BuildContext context) {
    final l10n = context.l10n;
    if (location.startsWith('/history')) return l10n.navHistory;
    if (location.startsWith('/leave')) return l10n.navLeave;
    if (location.startsWith('/assets')) return l10n.navCompanyAssets;
    if (location.startsWith('/meetings')) return l10n.navMeetings;
    if (location.startsWith('/tasks')) return l10n.navTaskOperations;
    if (location.startsWith('/chat')) return l10n.navChat;
    if (location.startsWith('/evaluations')) return l10n.navPerformance;
    if (location.startsWith('/reports')) return l10n.navReports;
    if (location.startsWith('/profile')) return l10n.navProfile;
    if (location.startsWith('/settings')) return l10n.navSettings;
    if (location.startsWith('/notifications')) return l10n.navNotifications;
    return l10n.navTimeClock;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final l10n = context.l10n;
    final colors = context.appColors;
    final session = ref.watch(sessionControllerProvider);
    final user = session.user;
    final unread = ref.watch(notificationControllerProvider).value?.unreadCount ?? 0;
    final wide = MediaQuery.sizeOf(context).width >= 840;
    final onNotifications = location.startsWith('/notifications');
    final canPopDetail = GoRouter.of(context).canPop();
    final switchableContexts = session.availableContexts;
    final activeKey = user?.activeContext?.key;
    String? firstEmployeeContext;
    for (final item in switchableContexts) {
      if (item.type.isEmployee) {
        firstEmployeeContext = item.key;
        break;
      }
    }

    final appBar = AppBar(
      automaticallyImplyLeading: false,
      leading: canPopDetail
          ? IconButton(
              tooltip: l10n.back,
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back_rounded),
            )
          : null,
      title: Row(
        children: [
          if (switchableContexts.length > 1) ...[
            ContextSwitcher(
              contexts: switchableContexts,
              activeContextKey: activeKey,
              switching: session.contextSwitching,
              onSwitch: (key) async {
                try {
                  await ref.read(sessionControllerProvider.notifier).switchContext(key);
                } catch (error) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
                }
              },
            ),
            const SizedBox(width: 8),
          ],
          Expanded(child: Text(_titleFor(location, context), overflow: TextOverflow.ellipsis)),
        ],
      ),
      actions: [
        if (onNotifications)
          TextButton(
            onPressed: unread == 0
                ? null
                : () => ref.read(notificationControllerProvider.notifier).markAllRead(),
            child: Text(l10n.readAll),
          ),
        IconButton(
          tooltip: l10n.refresh,
          onPressed: _refreshing ? null : _refreshCurrentTab,
          icon: _refreshing
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: colors.textSecondary),
                )
              : Icon(Icons.refresh_rounded, color: colors.textSecondary),
        ),
        if (!onNotifications)
          IconButton(
            tooltip: l10n.notificationsTooltip,
            onPressed: () => context.go('/notifications'),
            icon: Badge(
              isLabelVisible: unread > 0,
              label: Text(unread > 99 ? '99+' : '$unread'),
              child: Icon(Icons.notifications_outlined, color: colors.textSecondary),
            ),
          ),
        const SizedBox(width: 4),
      ],
    );

    final shellBody = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (user != null && !user.isEmployeeContext && firstEmployeeContext != null)
          NonEmployeeContextBanner(
            user: user,
            onSwitchToEmployee: () async {
              final employeeKey = firstEmployeeContext;
              if (employeeKey == null) return;
              try {
                await ref.read(sessionControllerProvider.notifier).switchContext(employeeKey);
              } catch (error) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
              }
            },
          ),
        if (!wide) ...[
          const AppUpdateCard(),
          _SectionStrip(location: location),
        ],
        Expanded(child: widget.child),
      ],
    );

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            const AppSidebar(permanent: true),
            VerticalDivider(width: 1, thickness: 1, color: colors.border),
            Expanded(
              child: Scaffold(
                appBar: appBar,
                body: shellBody,
              ),
            ),
          ],
        ),
      );
    }

    // Phones: the five main areas sit in a bottom tab bar, and the screens that
    // used to be side-menu items are a section strip inside their tab.
    return Scaffold(
      appBar: appBar,
      body: shellBody,
      bottomNavigationBar: _BottomTabs(location: location),
    );
  }
}

class _TabSpec {
  const _TabSpec({
    required this.path,
    required this.matches,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.badge = 0,
  });
  final String path;
  final List<String> matches;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final int badge;
}

class _BottomTabs extends ConsumerWidget {
  const _BottomTabs({required this.location});
  final String location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final notifications = ref.watch(notificationControllerProvider).value?.unreadCount ?? 0;
    final chats = ref.watch(chatListControllerProvider).value?.unreadTotal ?? 0;
    final reports = ref.watch(reportListControllerProvider).value?.unviewedCount ?? 0;
    final leaveState = ref.watch(leaveControllerProvider).value;
    final leave = (leaveState?.summary.pendingRequests ?? 0) +
        (leaveState?.corrections.where((c) => c.status == 'PENDING').length ?? 0);
    final assets = ref.watch(companyAssetControllerProvider).value?.pendingCount ?? 0;
    final reviews =
        ref.watch(evaluationListControllerProvider).value?.where((e) => e.needsSelfScore).length ?? 0;

    final tabs = <_TabSpec>[
      _TabSpec(
        path: '/home',
        matches: const ['/home'],
        icon: Icons.wb_twilight_outlined,
        selectedIcon: Icons.wb_twilight_rounded,
        label: l10n.tabToday,
      ),
      _TabSpec(
        path: '/history',
        matches: const ['/history', '/tasks', '/meetings'],
        icon: Icons.bar_chart_rounded,
        selectedIcon: Icons.bar_chart_rounded,
        label: l10n.tabWeek,
      ),
      _TabSpec(
        path: '/leave',
        matches: const ['/leave'],
        icon: Icons.event_available_outlined,
        selectedIcon: Icons.event_available_rounded,
        label: l10n.tabTimeOff,
        badge: leave,
      ),
      _TabSpec(
        path: '/chat',
        matches: const ['/chat', '/notifications', '/reports'],
        icon: Icons.forum_outlined,
        selectedIcon: Icons.forum_rounded,
        label: l10n.tabInbox,
        badge: chats + notifications + reports,
      ),
      _TabSpec(
        path: '/profile',
        matches: const ['/profile', '/settings', '/assets', '/evaluations'],
        icon: Icons.person_outline_rounded,
        selectedIcon: Icons.person_rounded,
        label: l10n.tabMe,
        badge: assets + reviews,
      ),
    ];

    var selected = tabs.indexWhere((t) => t.matches.any(location.startsWith));
    if (selected < 0) selected = 0;

    Widget icon(IconData data, int badge) => Badge(
          isLabelVisible: badge > 0,
          label: Text(badge > 99 ? '99+' : '$badge'),
          child: Icon(data),
        );

    return DecoratedBox(
      decoration: BoxDecoration(border: Border(top: BorderSide(color: colors.border))),
      child: NavigationBar(
        selectedIndex: selected,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (index) {
          final target = tabs[index].path;
          if (location != target) context.go(target);
        },
        destinations: [
          for (final tab in tabs)
            NavigationDestination(
              icon: icon(tab.icon, tab.badge),
              selectedIcon: icon(tab.selectedIcon, tab.badge),
              label: tab.label,
              tooltip: tab.label,
            ),
        ],
      ),
    );
  }
}

class _Section {
  const _Section(this.path, this.label, this.icon, {this.badge = 0, this.exact = false});
  final String path;
  final String label;
  final IconData icon;
  final int badge;
  final bool exact;

  bool matches(String location) =>
      exact ? (location == path || location.startsWith('$path/')) : location.startsWith(path);
}

/// The screens grouped under one bottom tab (Week, Inbox, Me), shown as a
/// row of pills under the app bar. These were the side-menu items.
class _SectionStrip extends ConsumerWidget {
  const _SectionStrip({required this.location});
  final String location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final notifications = ref.watch(notificationControllerProvider).value?.unreadCount ?? 0;
    final chats = ref.watch(chatListControllerProvider).value?.unreadTotal ?? 0;
    final reports = ref.watch(reportListControllerProvider).value?.unviewedCount ?? 0;
    final assets = ref.watch(companyAssetControllerProvider).value?.pendingCount ?? 0;
    final reviews =
        ref.watch(evaluationListControllerProvider).value?.where((e) => e.needsSelfScore).length ?? 0;

    final groups = <List<_Section>>[
      [
        _Section('/history', l10n.navHistory, Icons.history_rounded),
        _Section('/tasks', l10n.navTaskOperations, Icons.task_alt_rounded),
        _Section('/meetings', l10n.navMeetings, Icons.groups_outlined),
      ],
      [
        _Section('/chat', l10n.navChat, Icons.forum_outlined, badge: chats, exact: true),
        _Section('/notifications', l10n.navNotifications, Icons.notifications_outlined, badge: notifications),
        _Section('/reports', l10n.navReports, Icons.description_outlined, badge: reports),
      ],
      [
        _Section('/profile', l10n.navProfile, Icons.person_outline_rounded),
        _Section('/assets', l10n.navCompanyAssets, Icons.inventory_2_outlined, badge: assets),
        _Section('/evaluations', l10n.navPerformance, Icons.insights_outlined, badge: reviews),
        _Section('/settings', l10n.navSettings, Icons.settings_outlined),
      ],
    ];
    final group = groups.where((g) => g.any((s) => s.matches(location))).firstOrNull;
    if (group == null) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.border)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        child: Row(
          children: [
            for (final section in group)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _KeepInView(
                  // Remounts when this pill becomes the selected one.
                  key: ValueKey('${section.path}-${section.matches(location)}'),
                  active: section.matches(location),
                  child: _SectionPill(
                    section: section,
                    selected: section.matches(location),
                    onTap: () {
                      if (location != section.path) context.go(section.path);
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionPill extends StatelessWidget {
  const _SectionPill({required this.section, required this.selected, required this.onTap});
  final _Section section;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final onPrimary = ThemeData.estimateBrightnessForColor(colors.primary) == Brightness.dark
        ? Colors.white
        : const Color(0xFF0F172A);
    final fg = selected ? onPrimary : colors.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.primary : colors.muted,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(section.icon, size: 17, color: fg),
                const SizedBox(width: 6),
                Text(
                  section.label,
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: fg),
                ),
                if (section.badge > 0) ...[
                  const SizedBox(width: 6),
                  Badge(label: Text(section.badge > 99 ? '99+' : '${section.badge}')),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Scrolls the strip so the selected pill is fully visible.
class _KeepInView extends StatefulWidget {
  const _KeepInView({super.key, required this.active, required this.child});
  final bool active;
  final Widget child;

  @override
  State<_KeepInView> createState() => _KeepInViewState();
}

class _KeepInViewState extends State<_KeepInView> {
  @override
  void initState() {
    super.initState();
    if (widget.active) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Scrollable.ensureVisible(
          context,
          alignment: 0.5,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
