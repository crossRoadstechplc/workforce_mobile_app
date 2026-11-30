import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/responsive_content.dart';
import '../../../core/widgets/status_chip.dart';
import '../application/company_asset_controller.dart';
import '../data/company_asset_models.dart';

class CompanyAssetsPage extends ConsumerWidget {
  const CompanyAssetsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(companyAssetControllerProvider);
    final am = Localizations.localeOf(context).languageCode == 'am';
    final copy = _Copy(am);

    return Scaffold(
      body: ResponsiveContent(
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => AppErrorView(
            message: error.toString(),
            onRetry: () => ref.read(companyAssetControllerProvider.notifier).refresh(),
          ),
          data: (state) {
            final waiting = state.items.where((item) => item.isPending).toList();
            final held = state.items.where((item) => item.isHeld).toList();
            final history = state.items.where((item) => !item.isPending && !item.isHeld).toList();
            return RefreshIndicator(
              onRefresh: () => ref.read(companyAssetControllerProvider.notifier).refresh(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  Text(copy.intro, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 16),
                  if (state.items.isEmpty)
                    AppCard(
                      child: Text(copy.empty, style: Theme.of(context).textTheme.bodyMedium),
                    ),
                  if (waiting.isNotEmpty) ...[
                    _SectionTitle(copy.waiting),
                    ...waiting.map((item) => _AssetCard(item: item, copy: copy, actionable: true)),
                  ],
                  if (held.isNotEmpty) ...[
                    _SectionTitle(copy.held),
                    ...held.map((item) => _AssetCard(item: item, copy: copy)),
                  ],
                  if (history.isNotEmpty) ...[
                    _SectionTitle(copy.history),
                    ...history.map((item) => _AssetCard(item: item, copy: copy)),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 8),
      child: Text(label, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
    );
  }
}

class _AssetCard extends ConsumerWidget {
  const _AssetCard({required this.item, required this.copy, this.actionable = false});

  final CompanyAsset item;
  final _Copy copy;
  final bool actionable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final am = copy.amharic;
    final date = item.createdAt == null ? null : DateFormat.yMMMd().format(item.createdAt!.toLocal());
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: Icon(_iconFor(item.type), size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(
                        '${assetTypeLabel(item.type, amharic: am)} · ${item.identifier}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                StatusChip(label: copy.status(item.status), kind: _kind(item.status)),
              ],
            ),
            if (item.notes != null && item.notes!.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(item.notes!),
            ],
            if (date != null) ...[
              const SizedBox(height: 8),
              Text(copy.assignedOn(date), style: Theme.of(context).textTheme.bodySmall),
            ],
            if (item.responseNote != null && item.responseNote!.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('${copy.yourNote}: ${item.responseNote}'),
            ],
            if (item.returnNote != null && item.returnNote!.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('${copy.returnNote}: ${item.returnNote}'),
            ],
            if (actionable) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _decline(context, ref),
                      child: Text(copy.decline),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _accept(context, ref),
                      child: Text(copy.accept),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _accept(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(copy.confirmTitle),
        content: Text(copy.confirmBody(item.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(copy.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(copy.accept)),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(companyAssetControllerProvider.notifier).accept(item.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(copy.accepted)));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _decline(BuildContext context, WidgetRef ref) async {
    final note = await showDialog<String>(
      context: context,
      builder: (context) => _DeclineDialog(copy: copy, name: item.name),
    );
    if (note == null || !context.mounted) return;
    try {
      await ref.read(companyAssetControllerProvider.notifier).decline(item.id, note);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(copy.declined)));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }
}

class _DeclineDialog extends StatefulWidget {
  const _DeclineDialog({required this.copy, required this.name});

  final _Copy copy;
  final String name;

  @override
  State<_DeclineDialog> createState() => _DeclineDialogState();
}

class _DeclineDialogState extends State<_DeclineDialog> {
  final _note = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.copy.declineTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.copy.declineBody(widget.name)),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: widget.copy.reason,
              errorText: _error,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(widget.copy.cancel)),
        FilledButton(
          onPressed: () {
            final value = _note.text.trim();
            if (value.length < 3) {
              setState(() => _error = widget.copy.reasonTooShort);
              return;
            }
            Navigator.pop(context, value);
          },
          child: Text(widget.copy.decline),
        ),
      ],
    );
  }
}

IconData _iconFor(String type) {
  return switch (type) {
    'LAPTOP' => Icons.laptop_mac_outlined,
    'DESKTOP' => Icons.desktop_windows_outlined,
    'CAR' => Icons.directions_car_outlined,
    _ => Icons.inventory_2_outlined,
  };
}

StatusKind _kind(String status) {
  return switch (status) {
    'ACCEPTED' => StatusKind.success,
    'DECLINED' => StatusKind.error,
    'RETURNED' => StatusKind.neutral,
    _ => StatusKind.warning,
  };
}

class _Copy {
  const _Copy(this.amharic);

  final bool amharic;

  String get intro => amharic
      ? 'ከድርጅቱ የተሰጡዎትን እቃዎች ያረጋግጡ። መቀበል ወይም አለመቀበል እስኪመርጡ ድረስ በመጠባበቅ ላይ ይቆያሉ።'
      : 'Confirm the items your company assigned to you. Each one stays waiting until you accept or decline it.';
  String get empty => amharic ? 'እስካሁን ምንም የድርጅት እቃ አልተመደበልዎትም።' : 'No company items have been assigned to you yet.';
  String get waiting => amharic ? 'ማረጋገጫ የሚጠብቁ' : 'Waiting for you';
  String get held => amharic ? 'በእርስዎ ዘንድ ያሉ' : 'With you';
  String get history => amharic ? 'ታሪክ' : 'History';
  String get accept => amharic ? 'ተቀበል' : 'Accept';
  String get decline => amharic ? 'አትቀበል' : 'Decline';
  String get cancel => amharic ? 'ይቅር' : 'Cancel';
  String get confirmTitle => amharic ? 'ይህን እቃ ተቀበሉ?' : 'Accept this item?';
  String confirmBody(String name) => amharic ? '$name በእርስዎ ዘንድ እንዳለ ያረጋግጣሉ።' : 'Confirm that you have $name.';
  String get declineTitle => amharic ? 'ለምን አልተቀበሉም?' : 'Why are you declining?';
  String declineBody(String name) => amharic ? '$name ላይ አጭር ማብራሪያ ይጻፉ።' : 'Add a short note about $name so your admin can correct it.';
  String get reason => amharic ? 'ማብራሪያ' : 'Note';
  String get reasonTooShort => amharic ? 'ቢያንስ 3 ፊደላት ይጻፉ።' : 'Write at least 3 characters.';
  String get accepted => amharic ? 'ተቀብለዋል።' : 'Accepted.';
  String get declined => amharic ? 'አልተቀበሉም። አስተዳዳሪው ማሳወቂያ ይደርሰዋል።' : 'Declined. Your admin has been notified.';
  String get yourNote => amharic ? 'የእርስዎ ማብራሪያ' : 'Your note';
  String get returnNote => amharic ? 'የመመለሻ ማብራሪያ' : 'Return note';
  String assignedOn(String date) => amharic ? 'የተመደበው $date' : 'Assigned $date';

  String status(String value) {
    return switch (value) {
      'PENDING' => amharic ? 'በመጠባበቅ ላይ' : 'Waiting',
      'ACCEPTED' => amharic ? 'ተቀባይነት አግኝቷል' : 'Accepted',
      'DECLINED' => amharic ? 'ተቀባይነት አላገኘም' : 'Declined',
      'RETURNED' => amharic ? 'ተመልሷል' : 'Returned',
      _ => value,
    };
  }
}
