import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme_extension.dart';
import '../../app_update/application/app_update_controller.dart';

/// Optional-update notice for phones. On wide screens the same notice sits in
/// the sidebar footer; phones have no sidebar, so it shows above the page.
class AppUpdateCard extends ConsumerWidget {
  const AppUpdateCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final update = ref.watch(appUpdateControllerProvider);
    if (!update.showSidebarBanner) return const SizedBox.shrink();
    final l10n = context.l10n;
    final colors = context.appColors;
    final remote = update.remote?.androidVersion;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.primary.withValues(alpha: 0.30)),
      ),
      child: Row(
        children: [
          Icon(Icons.system_update_alt_rounded, size: 20, color: colors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.updateAvailableTitle,
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: colors.textPrimary),
                ),
                Text(
                  remote != null
                      ? '${l10n.updateAvailableBody}  ${AppConfig.appVersion} → $remote'
                      : l10n.updateAvailableBody,
                  style: TextStyle(fontSize: 12, height: 1.3, color: colors.textSecondary),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () async {
              final opened = await ref.read(appUpdateControllerProvider.notifier).openRelease();
              if (!opened && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.updateOpenFailed)),
                );
              }
            },
            child: Text(l10n.updateNow),
          ),
          IconButton(
            tooltip: l10n.updateLater,
            visualDensity: VisualDensity.compact,
            onPressed: () => ref.read(appUpdateControllerProvider.notifier).dismissOptional(),
            icon: Icon(Icons.close_rounded, size: 18, color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}
