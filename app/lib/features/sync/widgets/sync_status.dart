import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers.dart';
import '../sync_controller.dart';

String syncStatusLabel(BuildContext context, SyncUiState sync) {
  final l10n = context.l10n;
  return switch (sync.status) {
    SyncStatus.syncing => l10n.syncSyncing,
    SyncStatus.synced => l10n.syncSynced,
    SyncStatus.pending => l10n.syncPending(sync.pendingCount),
    SyncStatus.offline => l10n.syncOffline,
    SyncStatus.authRequired => l10n.syncAuthRequired,
    SyncStatus.error => l10n.syncError,
    SyncStatus.restricted => l10n.syncRestricted,
    SyncStatus.idle => l10n.syncSynced,
  };
}

IconData _syncIcon(SyncStatus status) {
  return switch (status) {
    SyncStatus.syncing => Icons.sync,
    SyncStatus.synced => Icons.cloud_done_outlined,
    SyncStatus.pending => Icons.cloud_upload_outlined,
    SyncStatus.offline => Icons.cloud_off_outlined,
    SyncStatus.authRequired => Icons.lock_outline,
    SyncStatus.error => Icons.sync_problem,
    SyncStatus.restricted => Icons.visibility_outlined,
    SyncStatus.idle => Icons.cloud_outlined,
  };
}

/// Compact home banner. Hidden while idle/synced and nothing is waiting.
class SyncStatusBanner extends ConsumerWidget {
  const SyncStatusBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sync = ref.watch(syncControllerProvider);
    if (sync.status == SyncStatus.idle ||
        (sync.status == SyncStatus.synced && sync.pendingCount == 0)) {
      return const SizedBox.shrink();
    }

    final scheme = Theme.of(context).colorScheme;
    final isProblem =
        sync.status == SyncStatus.error ||
        sync.status == SyncStatus.offline ||
        sync.status == SyncStatus.restricted;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isProblem
            ? scheme.errorContainer
            : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          if (sync.isSyncing)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Icon(
              _syncIcon(sync.status),
              size: 20,
              color: isProblem ? scheme.onErrorContainer : scheme.outline,
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              syncStatusLabel(context, sync),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isProblem ? scheme.onErrorContainer : null,
              ),
            ),
          ),
          if (sync.status == SyncStatus.error)
            IconButton(
              tooltip: context.l10n.syncNow,
              onPressed: sync.isSyncing
                  ? null
                  : () => ref.read(syncControllerProvider.notifier).syncNow(),
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),
    );
  }
}

class SyncSettingsTile extends ConsumerWidget {
  const SyncSettingsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sync = ref.watch(syncControllerProvider);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final lastSynced = sync.lastSyncedAt == null
        ? l10n.syncNever
        : l10n.syncLastAt(formatSyncTimestamp(sync.lastSyncedAt!, locale: locale));

    return ListTile(
      leading: sync.isSyncing
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(_syncIcon(sync.status)),
      title: Text(syncStatusLabel(context, sync)),
      subtitle: Text(
        sync.pendingCount > 0 && sync.status != SyncStatus.pending
            ? '$lastSynced · ${l10n.syncPending(sync.pendingCount)}'
            : lastSynced,
      ),
      trailing: FilledButton.tonal(
        onPressed: sync.isSyncing
            ? null
            : () => ref.read(syncControllerProvider.notifier).syncNow(),
        child: Text(l10n.syncNow),
      ),
    );
  }
}
