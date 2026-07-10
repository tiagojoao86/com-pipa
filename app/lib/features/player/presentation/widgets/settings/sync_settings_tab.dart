import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../features/auth/providers/auth_providers.dart';
import '../../../../../features/sync/domain/entities/sync_status.dart';
import '../../../../../features/sync/providers/sync_providers.dart';
import 'settings_drawer.dart' show sectionHeader;

class SyncSettingsTab extends ConsumerWidget {
  const SyncSettingsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configured = ref.watch(supabaseConfiguredProvider);
    if (!configured) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Sincronização não configurada.\nDefina SUPABASE_URL e SUPABASE_ANON_KEY ao compilar.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final sync = ref.watch(syncNotifierProvider);
    final remoteBoards = ref.watch(remoteBoardsProvider);

    return ListView(
      children: [
        sectionHeader('Status'),
        _StatusCard(sync: sync),
        sectionHeader('Ações'),
        _SyncButton(sync: sync),
        sectionHeader('Pranchas na nuvem'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          child: Text(
            'Pranchas salvas na sua conta. '
            'As que ainda não estão neste dispositivo podem ser baixadas aqui.',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ),
        remoteBoards.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Erro ao buscar pranchas: $e',
              style: TextStyle(color: Colors.red.shade400),
            ),
          ),
          data: (boards) => boards.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Text(
                    'Nenhuma prancha encontrada na nuvem.',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : Column(
                  children: boards
                      .map((b) => _RemoteBoardTile(board: b, isSyncing: sync.isSyncing))
                      .toList(),
                ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

// ── Card de status ────────────────────────────────────────────

class _StatusCard extends StatelessWidget {
  final SyncStatus sync;
  const _StatusCard({required this.sync});

  @override
  Widget build(BuildContext context) {
    final (icon, color, label) = switch (sync.phase) {
      SyncPhase.idle    => (Icons.cloud_outlined, Colors.grey, 'Aguardando'),
      SyncPhase.syncing => (Icons.sync, Colors.blue, 'Sincronizando…'),
      SyncPhase.success => (Icons.cloud_done, Colors.green, 'Sincronizado'),
      SyncPhase.error   => (Icons.cloud_off, Colors.red, 'Erro'),
    };

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            sync.phase == SyncPhase.syncing
                ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2, color: color),
                  )
                : Icon(icon, color: color, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: TextStyle(fontWeight: FontWeight.bold, color: color)),
                  if (sync.lastSyncAt != null)
                    Text(
                      'Última sync: ${_fmt(sync.lastSyncAt!)}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  if (sync.error != null)
                    Text(
                      sync.error!,
                      style: TextStyle(fontSize: 12, color: Colors.red.shade400),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(DateTime dt) {
    final l = dt.toLocal();
    final d  = l.day.toString().padLeft(2, '0');
    final mo = l.month.toString().padLeft(2, '0');
    final yr = l.year.toString().substring(2);
    final h  = l.hour.toString().padLeft(2, '0');
    final mi = l.minute.toString().padLeft(2, '0');
    return '$d/$mo/$yr $h:$mi';
  }
}

// ── Botão de sync manual ──────────────────────────────────────

class _SyncButton extends ConsumerWidget {
  final SyncStatus sync;
  const _SyncButton({required this.sync});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: FilledButton.icon(
        icon: const Icon(Icons.sync),
        label: const Text('Sincronizar agora'),
        onPressed: sync.isSyncing
            ? null
            : () => ref.read(syncNotifierProvider.notifier).sync(),
      ),
    );
  }
}

// ── Item de prancha remota ────────────────────────────────────

class _RemoteBoardTile extends ConsumerWidget {
  final RemoteBoardEntry board;
  final bool isSyncing;
  const _RemoteBoardTile({required this.board, required this.isSyncing});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      leading: Icon(
        board.isLocal ? Icons.dashboard : Icons.cloud_download_outlined,
        color: board.isLocal
            ? Theme.of(context).colorScheme.primary
            : Colors.grey,
      ),
      title: Text(board.title),
      subtitle: Text(
        'Atualizado: ${_fmtDate(board.updatedAt)}',
        style: const TextStyle(fontSize: 12),
      ),
      trailing: board.isLocal
          ? Chip(
              label: const Text('No dispositivo'),
              labelStyle: const TextStyle(fontSize: 11),
              visualDensity: VisualDensity.compact,
              side: BorderSide.none,
              backgroundColor:
                  Theme.of(context).colorScheme.primaryContainer,
            )
          : FilledButton.tonal(
              onPressed: isSyncing
                  ? null
                  : () => ref.read(syncNotifierProvider.notifier).pull(),
              child: const Text('Baixar'),
            ),
    );
  }
}

String _fmtDate(DateTime dt) {
  final l = dt.toLocal();
  final d  = l.day.toString().padLeft(2, '0');
  final mo = l.month.toString().padLeft(2, '0');
  final yr = l.year.toString().substring(2);
  final h  = l.hour.toString().padLeft(2, '0');
  final mi = l.minute.toString().padLeft(2, '0');
  return '$d/$mo/$yr $h:$mi';
}
