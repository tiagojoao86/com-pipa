import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/platform.dart';
import '../../../../core/services/lock_service.dart';
import '../../providers/player_providers.dart';
import 'settings/pin_pad.dart';
import 'settings/settings_drawer.dart';
import '../../../../core/theme/brand.dart';

class TopBar extends ConsumerStatefulWidget {
  const TopBar({super.key});

  @override
  ConsumerState<TopBar> createState() => _TopBarState();
}

class _TopBarState extends ConsumerState<TopBar> {
  late Timer _timer;
  late DateTime _now;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() => _now = DateTime.now()),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = _now.hour.toString().padLeft(2, '0');
    final m = _now.minute.toString().padLeft(2, '0');
    final d = _now.day.toString().padLeft(2, '0');
    final mo = _now.month.toString().padLeft(2, '0');

    final isEditMode =
        ref.watch(playerNotifierProvider.select((s) => s.isEditMode));
    final canEdit = ref.watch(
        playerNotifierProvider.select((s) => s.board?.canEdit ?? true));
    final notifier = ref.read(playerNotifierProvider.notifier);

    final barColor = isEditMode
        ? VilaAzul.terracotaTexto
        : Theme.of(context).colorScheme.primary;
    const onColor = Colors.white;

    return Container(
      height: 48,
      color: barColor,
      child: Row(
        children: [
          // Espaçador à esquerda para balancear os dois ícones da direita
          const SizedBox(width: 96),

          // Centro: relógio normal ou label de edição
          Expanded(
            child: isEditMode
                ? const Text(
                    'MODO EDIÇÃO',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: onColor,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$h:$m',
                        style: const TextStyle(
                          color: onColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        '$d/$mo/${_now.year}',
                        style: const TextStyle(
                          color: Color(0xC8FFFFFF),
                          fontSize: 11,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
          ),

          // Botão de edição (prancha de leitor: só leitura)
          if (canEdit)
            IconButton(
              icon: Icon(
                isEditMode ? Icons.edit_off : Icons.edit_outlined,
                color: onColor,
              ),
              onPressed: () => _onEditPressed(isEditMode, notifier),
              tooltip: isEditMode ? 'Sair do modo edição' : 'Modo edição',
            )
          else
            IconButton(
              icon: const Icon(Icons.visibility_outlined, color: onColor),
              tooltip: 'Somente leitura',
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Prancha compartilhada com você como leitor: não pode ser editada.',
                  ),
                ),
              ),
            ),

          // Configurações
          IconButton(
            icon: const Icon(Icons.settings, color: onColor),
            onPressed: () => showSettingsDrawer(context),
            tooltip: 'Configurações',
          ),
        ],
      ),
    );
  }

  Future<void> _onEditPressed(bool isEditMode, PlayerNotifier notifier) async {
    // Sair do modo edição nunca pede PIN
    if (isEditMode) {
      notifier.toggleEditMode();
      return;
    }

    // No portal não há PIN: quem entra já é o profissional logado
    final lock = ref.read(lockConfigProvider);
    if (kInPortal || !lock.hasPin) {
      notifier.toggleEditMode();
      return;
    }

    // PIN ativo: pede autenticação antes de entrar no modo edição
    await _showPinDialog(notifier, lock);
  }

  Future<void> _showPinDialog(PlayerNotifier notifier, LockConfig lock) async {
    String? errorMsg;

    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => Dialog(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: PinPad(
              title: 'Modo edição',
              subtitle: 'Digite o PIN para continuar',
              errorMessage: errorMsg,
              onBiometrics: lock.biometricsEnabled ? () async {
                final ok = await ref.read(biometricServiceProvider).authenticate();
                if (ok && ctx.mounted) {
                  Navigator.pop(ctx);
                  notifier.toggleEditMode();
                }
              } : null,
              onCompleted: (pin) {
                if (ref.read(lockConfigProvider.notifier).verifyPin(pin)) {
                  Navigator.pop(ctx);
                  notifier.toggleEditMode();
                } else {
                  setDialogState(() => errorMsg = 'PIN incorreto. Tente novamente.');
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}
