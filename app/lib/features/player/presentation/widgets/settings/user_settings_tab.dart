import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../auth/providers/auth_providers.dart';
import '../../../../sync/providers/sync_providers.dart';
import '../../../../../core/services/lock_service.dart';
import 'delete_account_dialog.dart';
import 'pin_pad.dart';
import 'settings_drawer.dart' show sectionHeader;

class UserSettingsTab extends ConsumerWidget {
  const UserSettingsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      unauthenticated: () => const Center(child: Text('Não autenticado')),
      guest: () => ListView(
        children: const [
          GuestAccountCard(),
          _LockSection(),
          SizedBox(height: 24),
        ],
      ),
      needsNickname: (_) => const Center(child: Text('Configurando...')),
      authenticated: (email, nickname) => ListView(
        children: [
          _UserCard(email: email, nickname: nickname),
          const _LockSection(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ── Card do usuário ───────────────────────────────────────────────────────────

class _UserCard extends ConsumerWidget {
  final String email;
  final String nickname;

  const _UserCard({required this.email, required this.nickname});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: Text(
              nickname.isNotEmpty ? nickname[0].toUpperCase() : '?',
              style: TextStyle(
                fontSize: 28,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            nickname,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            email,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            icon: const Icon(Icons.logout),
            label: const Text('Sair da conta'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
              minimumSize: const Size(200, 44),
            ),
            onPressed: () async {
              // Tenta enviar o que falta antes de sair
              await ref.read(syncNotifierProvider.notifier).sync();
              if (!context.mounted) return;
              final pending = ref.read(syncNotifierProvider).pending;
              // A aba troca para "sem conta" ao sair: guarda antes
              final navigator = Navigator.of(context);
              final choice = await showDialog<_SignOutChoice>(
                context: context,
                builder: (_) => _SignOutDialog(pending: pending),
              );
              if (choice == null) return;
              await ref
                  .read(authStateProvider.notifier)
                  .signOut(clearDevice: choice == _SignOutChoice.clearDevice);
              navigator.pop();
            },
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () async {
              // A aba troca para "sem conta" ao excluir: guarda antes
              final messenger = ScaffoldMessenger.of(context);
              final navigator = Navigator.of(context);
              if (!await showDeleteAccountDialog(context)) return;
              navigator.pop();
              messenger.showSnackBar(
                const SnackBar(content: Text('Conta excluída.')),
              );
            },
            child: const Text('Excluir conta…'),
          ),
        ],
      ),
    );
  }
}

enum _SignOutChoice { keepDevice, clearDevice }

/// "Sair da conta?", com a opção de tirar as pranchas só deste aparelho (ex.:
/// tablet devolvido ou emprestado). Na conta e no portal nada muda.
class _SignOutDialog extends StatefulWidget {
  final int pending;
  const _SignOutDialog({required this.pending});

  @override
  State<_SignOutDialog> createState() => _SignOutDialogState();
}

class _SignOutDialogState extends State<_SignOutDialog> {
  bool _clear = false;

  @override
  Widget build(BuildContext context) {
    final pending = widget.pending;
    return AlertDialog(
      title: const Text('Sair da conta?'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _clear
                    ? 'As pranchas saem deste tablet, que volta a ser usado '
                          'sem conta.'
                    : 'As pranchas continuam neste tablet, mas deixam de '
                          'sincronizar.',
              ),
              if (pending > 0 && !_clear) ...[
                const SizedBox(height: 12),
                Text(
                  'Há $pending alteração(ões) que ainda não foram enviadas '
                  '(sem conexão). Elas ficam no tablet e, ao entrar de novo, '
                  'você poderá importá-las para a conta como cópia.',
                ),
              ],
              const SizedBox(height: 8),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _clear,
                onChanged: (v) => setState(() => _clear = v ?? false),
                title: const Text('Apagar também as pranchas deste aparelho'),
                subtitle: const Text(
                  'Elas continuam na sua conta e no portal, e voltam quando '
                  'você entrar de novo.',
                ),
              ),
              if (pending > 0 && _clear)
                Text(
                  'Há $pending alteração(ões) que ainda não foram enviadas '
                  '(sem conexão) e serão perdidas.',
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(
            context,
            _clear ? _SignOutChoice.clearDevice : _SignOutChoice.keepDevice,
          ),
          style: TextButton.styleFrom(foregroundColor: Colors.red),
          child: Text(_clear ? 'Sair e apagar' : 'Sair'),
        ),
      ],
    );
  }
}

// ── Sem conta ─────────────────────────────────────────────────────────────────

/// Convite para entrar ou criar conta (modo sem conta).
class GuestAccountCard extends StatelessWidget {
  const GuestAccountCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Icon(Icons.person_outline,
                size: 36, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 16),
          const Text(
            'Usando sem conta',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'As pranchas ficam só neste tablet. Entre ou crie uma conta para '
            'sincronizar com outros aparelhos e o portal, e para compartilhar.',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              FilledButton.icon(
                icon: const Icon(Icons.login),
                label: const Text('Entrar'),
                onPressed: () => context.go('/auth/login'),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.person_add_alt),
                label: const Text('Criar conta'),
                onPressed: () => context.go('/auth/register'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Seção de bloqueio ─────────────────────────────────────────────────────────

class _LockSection extends ConsumerStatefulWidget {
  const _LockSection();

  @override
  ConsumerState<_LockSection> createState() => _LockSectionState();
}

class _LockSectionState extends ConsumerState<_LockSection> {
  bool _biometricsAvailable = false;

  @override
  void initState() {
    super.initState();
    ref.read(biometricServiceProvider).isAvailable().then((v) {
      if (mounted) setState(() => _biometricsAvailable = v);
    });
  }

  @override
  Widget build(BuildContext context) {
    final lock = ref.watch(lockConfigProvider);
    final notifier = ref.read(lockConfigProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionHeader('Bloqueio de configurações'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Text(
            'Protege as configurações com um PIN de 4 dígitos para evitar alterações acidentais.',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ),
        if (!lock.hasPin) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: FilledButton.icon(
              icon: const Icon(Icons.lock_outline),
              label: const Text('Ativar bloqueio com PIN'),
              onPressed: () => _showSetPinDialog(context, notifier),
            ),
          ),
        ] else ...[
          ListTile(
            leading: Icon(Icons.lock, color: Theme.of(context).colorScheme.primary),
            title: const Text('Bloqueio ativo'),
            subtitle: const Text('Configurações protegidas por PIN'),
            dense: true,
          ),
          if (_biometricsAvailable)
            SwitchListTile(
              title: const Text('Usar biometria'),
              subtitle: const Text('Impressão digital ou rosto como alternativa ao PIN'),
              value: lock.biometricsEnabled,
              dense: true,
              onChanged: (v) => notifier.setBiometrics(v),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('Alterar PIN'),
                  onPressed: () => _showChangePinDialog(context, notifier, lock),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  icon: const Icon(Icons.lock_open, size: 18),
                  label: const Text('Remover bloqueio'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                  ),
                  onPressed: () => _confirmRemovePin(context, notifier, lock),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _showSetPinDialog(
      BuildContext context, LockConfigNotifier notifier) async {
    String? firstPin;
    String? errorMsg;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => Dialog(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: PinPad(
              title: firstPin == null ? 'Definir PIN' : 'Confirmar PIN',
              subtitle: firstPin == null
                  ? 'Digite um PIN de 4 dígitos'
                  : 'Digite o PIN novamente para confirmar',
              errorMessage: errorMsg,
              onCompleted: (pin) async {
                if (firstPin == null) {
                  setDialogState(() => firstPin = pin);
                } else if (pin == firstPin) {
                  await notifier.setPin(pin);
                  if (ctx.mounted) Navigator.pop(ctx);
                } else {
                  setDialogState(() {
                    firstPin = null;
                    errorMsg = 'PINs não coincidem. Tente novamente.';
                  });
                }
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showChangePinDialog(BuildContext context,
      LockConfigNotifier notifier, LockConfig lock) async {
    bool confirmed = false;
    String? errorMsg;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => Dialog(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: PinPad(
              title: confirmed ? 'Novo PIN' : 'PIN atual',
              subtitle: confirmed
                  ? 'Digite o novo PIN de 4 dígitos'
                  : 'Confirme o PIN atual para continuar',
              errorMessage: errorMsg,
              onCompleted: (pin) async {
                if (!confirmed) {
                  if (notifier.verifyPin(pin)) {
                    setDialogState(() {
                      confirmed = true;
                      errorMsg = null;
                    });
                  } else {
                    setDialogState(() => errorMsg = 'PIN incorreto.');
                  }
                } else {
                  await notifier.setPin(pin);
                  if (ctx.mounted) Navigator.pop(ctx);
                }
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmRemovePin(BuildContext context,
      LockConfigNotifier notifier, LockConfig lock) async {
    String? errorMsg;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => Dialog(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: PinPad(
              title: 'Remover bloqueio',
              subtitle: 'Digite o PIN atual para confirmar',
              errorMessage: errorMsg,
              onCompleted: (pin) async {
                if (notifier.verifyPin(pin)) {
                  await notifier.clearPin();
                  if (ctx.mounted) Navigator.pop(ctx);
                } else {
                  setDialogState(() => errorMsg = 'PIN incorreto.');
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}
