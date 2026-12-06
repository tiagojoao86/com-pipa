import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/network/network_providers.dart';
import '../../../../auth/providers/auth_providers.dart';
import '../../../../auth/providers/auth_state.dart';
import 'user_settings_tab.dart' show GuestAccountCard;
import '../../../providers/player_providers.dart';
import '../../../../../features/sync/domain/entities/sync_status.dart';
import '../../../../../features/sync/providers/sync_providers.dart';
import 'settings_drawer.dart' show sectionHeader;

class SyncSettingsTab extends ConsumerWidget {
  const SyncSettingsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(apiConfiguredProvider)) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Sincronização não configurada.\nDefina PIPA_API_URL ao compilar.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (ref.watch(authStateProvider) is AuthGuest) {
      return ListView(children: const [GuestAccountCard()]);
    }

    final sync = ref.watch(syncNotifierProvider);
    final boards = ref.watch(playerNotifierProvider.select((s) => s.allBoards));

    return ListView(
      children: [
        sectionHeader('Status'),
        _StatusCard(sync: sync),
        sectionHeader('Ações'),
        _SyncButton(sync: sync),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Text(
            'O tablet sincroniza sozinho: ao abrir o app, poucos segundos depois '
            'de cada alteração e a cada minuto. Sem internet, as alterações '
            'ficam guardadas e são enviadas depois.',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ),
        sectionHeader('Pranchas neste tablet'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          child: Text(
            'Todas as pranchas da sua conta e as compartilhadas com você. '
            'Para compartilhar, use o portal PIPA.',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ),
        if (boards.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Text('Nenhuma prancha.', style: TextStyle(color: Colors.grey)),
          )
        else
          ...boards.map((b) => ListTile(
                dense: true,
                leading: Icon(
                  b.isOwner ? Icons.dashboard_outlined : Icons.people_outline,
                  size: 20,
                ),
                title: Text(b.title),
                subtitle: Text(
                  b.isOwner ? 'Sua' : 'Compartilhada com você',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: Chip(
                  label: Text(b.role.label),
                  labelStyle: const TextStyle(fontSize: 11),
                  visualDensity: VisualDensity.compact,
                  side: BorderSide.none,
                  backgroundColor: b.canEdit
                      ? Theme.of(context).colorScheme.primaryContainer
                      : Colors.grey.shade200,
                ),
              )),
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
                  if (sync.pending > 0)
                    Text(
                      sync.pending == 1
                          ? '1 alteração aguardando envio'
                          : '${sync.pending} alterações aguardando envio',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  if (sync.rejected > 0)
                    Text(
                      '${sync.rejected} alteração(ões) recusada(s) pelo servidor '
                      '(sem permissão ou já excluída). A versão do servidor foi mantida.',
                      style: TextStyle(fontSize: 12, color: Colors.orange.shade800),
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
