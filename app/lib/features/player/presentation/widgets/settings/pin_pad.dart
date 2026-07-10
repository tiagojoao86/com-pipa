import 'package:flutter/material.dart';

/// Teclado numérico para entrada de PIN de 4 dígitos.
/// [onCompleted] é chamado quando os 4 dígitos são preenchidos.
class PinPad extends StatefulWidget {
  final String title;
  final String? subtitle;
  final void Function(String pin) onCompleted;
  final VoidCallback? onBiometrics;
  final String? errorMessage;

  const PinPad({
    super.key,
    required this.title,
    required this.onCompleted,
    this.subtitle,
    this.onBiometrics,
    this.errorMessage,
  });

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _pin = '';

  void _onDigit(String digit) {
    if (_pin.length >= 4) return;
    final next = _pin + digit;
    setState(() => _pin = next);
    if (next.length == 4) {
      // Aguarda um frame para mostrar o 4º ponto antes de chamar o callback
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onCompleted(next);
        if (mounted) setState(() => _pin = '');
      });
    }
  }

  void _onBackspace() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 24),
        Text(
          widget.title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        if (widget.subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            widget.subtitle!,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: 24),
        // Dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (i) {
            final filled = i < _pin.length;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled
                    ? theme.colorScheme.primary
                    : Colors.grey.shade300,
              ),
            );
          }),
        ),
        if (widget.errorMessage != null) ...[
          const SizedBox(height: 12),
          Text(
            widget.errorMessage!,
            style: TextStyle(color: Colors.red.shade400, fontSize: 13),
          ),
        ],
        const SizedBox(height: 28),
        // Numpad
        SizedBox(
          width: 240,
          child: Column(
            children: [
              _NumRow(digits: const ['1', '2', '3'], onDigit: _onDigit),
              _NumRow(digits: const ['4', '5', '6'], onDigit: _onDigit),
              _NumRow(digits: const ['7', '8', '9'], onDigit: _onDigit),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Biometrics ou espaço vazio
                  SizedBox(
                    width: 64,
                    height: 64,
                    child: widget.onBiometrics != null
                        ? IconButton(
                            icon: const Icon(Icons.fingerprint, size: 32),
                            color: theme.colorScheme.primary,
                            onPressed: widget.onBiometrics,
                            tooltip: 'Usar biometria',
                          )
                        : null,
                  ),
                  _NumKey(digit: '0', onTap: () => _onDigit('0')),
                  SizedBox(
                    width: 64,
                    height: 64,
                    child: IconButton(
                      icon: const Icon(Icons.backspace_outlined, size: 24),
                      onPressed: _onBackspace,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _NumRow extends StatelessWidget {
  final List<String> digits;
  final void Function(String) onDigit;

  const _NumRow({required this.digits, required this.onDigit});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: digits.map((d) => _NumKey(digit: d, onTap: () => onDigit(d))).toList(),
    );
  }
}

class _NumKey extends StatelessWidget {
  final String digit;
  final VoidCallback onTap;

  const _NumKey({required this.digit, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 64,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          shape: const CircleBorder(),
          foregroundColor: Theme.of(context).colorScheme.onSurface,
        ),
        child: Text(
          digit,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
