import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/services/lock_service.dart';
import '../../../../../core/platform.dart';
import 'board_settings_tab.dart';
import 'page_settings_tab.dart';
import 'pin_pad.dart';
import 'sync_settings_tab.dart';
import 'tts_settings_tab.dart';
import 'user_settings_tab.dart';

void showSettingsDrawer(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => const _SettingsDrawer(),
  );
}

class _SettingsDrawer extends ConsumerStatefulWidget {
  const _SettingsDrawer();

  @override
  ConsumerState<_SettingsDrawer> createState() => _SettingsDrawerState();
}

class _SettingsDrawerState extends ConsumerState<_SettingsDrawer> {
  bool _unlocked = false;
  String? _errorMessage;

  static const _handle = Padding(
    padding: EdgeInsets.symmetric(vertical: 10),
    child: Center(
      child: SizedBox(
        width: 40,
        height: 4,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Color(0xFFBDBDBD),
            borderRadius: BorderRadius.all(Radius.circular(2)),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final lock = ref.watch(lockConfigProvider);

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.80,
      child: !lock.hasPin || _unlocked
          ? _buildTabs(context)
          : _buildLockScreen(context, lock),
    );
  }

  Widget _buildLockScreen(BuildContext context, LockConfig lock) {
    return Column(
      children: [
        _handle,
        Expanded(
          child: SingleChildScrollView(
            child: PinPad(
              title: 'Configurações bloqueadas',
              subtitle: 'Digite o PIN para continuar',
              errorMessage: _errorMessage,
              onBiometrics: lock.biometricsEnabled ? _tryBiometrics : null,
              onCompleted: (pin) {
                if (ref.read(lockConfigProvider.notifier).verifyPin(pin)) {
                  setState(() {
                    _unlocked = true;
                    _errorMessage = null;
                  });
                } else {
                  setState(() => _errorMessage = 'PIN incorreto. Tente novamente.');
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _tryBiometrics() async {
    final ok = await ref.read(biometricServiceProvider).authenticate();
    if (ok && mounted) {
      setState(() {
        _unlocked = true;
        _errorMessage = null;
      });
    }
  }

  Widget _buildTabs(BuildContext context) {
    // No portal, conta, PIN e sync ficam com o próprio portal
    final tabs = [
      ('PRANCHA', const BoardSettingsTab()),
      ('PÁGINA', const PageSettingsTab()),
      ('VOZ', const TtsSettingsTab()),
      if (!kInPortal) ...[
        ('SYNC', const SyncSettingsTab()),
        ('USUÁRIO', const UserSettingsTab()),
      ],
    ];
    return DefaultTabController(
      length: tabs.length,
      child: Column(
        children: [
          _handle,
          TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.center,
            tabs: [for (final (label, _) in tabs) Tab(text: label)],
            labelColor: Theme.of(context).colorScheme.primary,
            unselectedLabelColor: Colors.grey.shade600,
            indicatorColor: Theme.of(context).colorScheme.primary,
            dividerColor: Colors.transparent,
          ),
          const Divider(height: 1),
          Expanded(
            child: TabBarView(children: [for (final (_, tab) in tabs) tab]),
          ),
        ],
      ),
    );
  }
}

// ─── Helpers compartilhados entre as abas ───────────────────────────────────

Future<String?> showRenameDialog(
  BuildContext context, {
  required String title,
  required String currentValue,
  String label = 'Nome',
}) async {
  final controller = TextEditingController(text: currentValue);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, controller.text.trim()),
          child: const Text('Salvar'),
        ),
      ],
    ),
  );
}

Future<bool> confirmDelete(
  BuildContext context,
  String message, {
  String title = 'Confirmar exclusão',
  String confirmLabel = 'Excluir',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(foregroundColor: Colors.red),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

// Controle de incremento/decremento para linhas e colunas
class CounterRow extends StatelessWidget {
  final String label;
  final int value;
  final int min;
  final int max;
  final void Function(int) onChanged;

  const CounterRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(label, style: const TextStyle(fontSize: 14)),
        ),
        IconButton(
          icon: const Icon(Icons.remove_circle_outline),
          onPressed: value > min ? () => onChanged(value - 1) : null,
          visualDensity: VisualDensity.compact,
        ),
        SizedBox(
          width: 28,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.add_circle_outline),
          onPressed: value < max ? () => onChanged(value + 1) : null,
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}

Widget sectionHeader(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
          letterSpacing: 1,
        ),
      ),
    );
