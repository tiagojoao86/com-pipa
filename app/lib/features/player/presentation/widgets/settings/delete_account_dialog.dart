import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../auth/providers/auth_providers.dart';

/// Exclusão da conta em duas etapas: a primeira explica o que acontece; a
/// segunda repete, avisa em vermelho e pede a senha. Devolve true se a conta
/// foi excluída.
Future<bool> showDeleteAccountDialog(BuildContext context) async {
  final deleted = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const _DeleteAccountDialog(),
  );
  return deleted == true;
}

class _DeleteAccountDialog extends ConsumerStatefulWidget {
  const _DeleteAccountDialog();

  @override
  ConsumerState<_DeleteAccountDialog> createState() =>
      _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends ConsumerState<_DeleteAccountDialog> {
  final _password = TextEditingController();
  bool _confirmed = false; // passou da primeira etapa
  bool _busy = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    if (_password.text.isEmpty) {
      setState(() => _error = 'Digite a sua senha.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authStateProvider.notifier).deleteAccount(_password.text);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = AuthNotifier.friendlyError(e);
      });
    }
  }

  static const _message =
      'Apaga a sua conta no app e no portal, as suas pranchas (também para '
      'quem as recebeu compartilhadas) e as fotos que você enviou. As '
      'pranchas também saem deste tablet, que volta a ser usado sem conta.';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Excluir conta?'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(_message),
              const SizedBox(height: 12),
              // Quem só queria sair pode confundir as duas opções
              const Text(
                'Se você está tentando apenas sair da sua conta neste '
                'aparelho, use a opção "Sair da conta" nas configurações do '
                'usuário.',
                style: TextStyle(fontStyle: FontStyle.italic),
              ),
              if (_confirmed) ...[
                const SizedBox(height: 16),
                const Text(
                  'Você tem certeza que deseja apagar todos os dados do '
                  'aparelho e do portal web? Essa ação não pode ser desfeita!',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _password,
                  obscureText: _obscure,
                  enabled: !_busy,
                  autofocus: true,
                  autofillHints: const [AutofillHints.password],
                  onSubmitted: (_) => _delete(),
                  decoration: InputDecoration(
                    labelText: 'Senha',
                    errorText: _error,
                    errorMaxLines: 3,
                    suffixIcon: IconButton(
                      tooltip: _obscure
                          ? 'Mostrar a senha'
                          : 'Esconder a senha',
                      icon: Icon(
                        _obscure ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        if (!_confirmed)
          FilledButton(
            onPressed: () => setState(() => _confirmed = true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Continuar'),
          )
        else
          FilledButton(
            onPressed: _busy ? null : _delete,
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Excluir minha conta'),
          ),
      ],
    );
  }
}
