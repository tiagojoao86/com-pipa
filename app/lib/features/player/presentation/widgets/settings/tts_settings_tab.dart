import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/services/tts_service.dart';
import '../../../../../core/services/tts_settings.dart';
import '../../../providers/player_providers.dart';
import 'settings_drawer.dart' show sectionHeader;

const _kPreviewText = 'Olá! Esta é a minha voz.';

// ── Estrutura de informações de voz ──────────────────────────

typedef _VoiceRaw = ({String name, String locale});

class _VoiceInfo {
  final String name;
  final String locale;
  final String displayName; // ex.: "Fernanda" ou "Voz 3"
  final String? gender;     // "Feminino" | "Masculino" | null
  final bool isLocal;

  const _VoiceInfo({
    required this.name,
    required this.locale,
    required this.displayName,
    required this.gender,
    required this.isLocal,
  });
}

// ── Parser de voz ─────────────────────────────────────────────

_VoiceInfo _parseVoice(_VoiceRaw raw, int index) {
  final n = raw.name;
  final lower = n.toLowerCase();

  // 1. Tenta extrair nome humano de bundles iOS:
  //    "com.apple.ttsbundle.Fernanda-compact" → "Fernanda"
  String? humanName;
  final bundleMatch = RegExp(r'ttsbundle[._-]([A-Za-z]+)').firstMatch(n);
  if (bundleMatch != null) humanName = bundleMatch.group(1);

  // 2. Palavras capitalizadas soltas no nome que pareçam nomes próprios
  if (humanName == null) {
    final cap = RegExp(r'\b([A-Z][a-z]{2,})\b').allMatches(n);
    for (final m in cap) {
      final w = m.group(1)!;
      // Ignora siglas comuns e prefixos de locale
      if (!{'Smt', 'Tts', 'Dfki', 'Svox', 'Ivona'}.contains(w)) {
        humanName = w;
        break;
      }
    }
  }

  // 3. Detecta gênero pelo nome humano (lista PT-BR conhecida)
  const femaleNames = {
    'Fernanda', 'Luciana', 'Ana', 'Maria', 'Julia', 'Juliana',
    'Camila', 'Beatriz', 'Mariana', 'Leticia', 'Isabela',
  };
  const maleNames = {
    'Felipe', 'Ricardo', 'Paulo', 'João', 'Rafael', 'Daniel',
    'Pedro', 'Lucas', 'Bruno', 'Carlos', 'Eduardo',
  };

  String? gender;
  if (humanName != null) {
    if (femaleNames.contains(humanName)) {
      gender = 'Feminino';
    } else if (maleNames.contains(humanName)) {
      gender = 'Masculino';
    }
  }

  // 4. Detecta gênero por padrões no nome técnico
  if (gender == null) {
    if (RegExp(r'smtf\d|[-_]f[-_\d]|female').hasMatch(lower)) {
      gender = 'Feminino';
    } else if (RegExp(r'smtm\d|[-_]m[-_\d]|[^fe]male').hasMatch(lower)) {
      gender = 'Masculino';
    }
  }

  // 5. Local vs. rede
  final isLocal = lower.contains('local') ||
      lower.contains('compact') ||
      lower.contains('enhanced') &&
          !lower.contains('network');

  final displayName = humanName ?? 'Voz ${index + 1}';
  return _VoiceInfo(
    name: n,
    locale: raw.locale,
    displayName: displayName,
    gender: gender,
    isLocal: isLocal,
  );
}

// ── Filtros ───────────────────────────────────────────────────

bool _isPtBr(String locale) {
  final l = locale.toLowerCase().replaceAll('_', '-');
  // Aceita "pt-br", "pt_br", mas NÃO "pt-pt"
  return l.startsWith('pt-br') || l == 'pt';
}

// ── Widget principal ──────────────────────────────────────────

class TtsSettingsTab extends ConsumerStatefulWidget {
  const TtsSettingsTab({super.key});

  @override
  ConsumerState<TtsSettingsTab> createState() => _TtsSettingsTabState();
}

class _TtsSettingsTabState extends ConsumerState<TtsSettingsTab> {
  List<_VoiceInfo> _allVoices = [];
  bool _loadingVoices = true;
  bool _showOnlyPtBr = true;

  @override
  void initState() {
    super.initState();
    _loadVoices();
  }

  Future<void> _loadVoices() async {
    final raw = await ref.read(ttsServiceProvider).getVoices();
    if (!mounted) return;
    // Enumera globalmente para que "Voz N" seja estável
    final parsed = raw
        .asMap()
        .entries
        .map((e) => _parseVoice(e.value, e.key))
        .toList();
    setState(() {
      _allVoices = parsed;
      _loadingVoices = false;
    });
  }

  List<_VoiceInfo> get _visible =>
      _showOnlyPtBr ? _allVoices.where((v) => _isPtBr(v.locale)).toList() : _allVoices;

  Future<void> _preview(TtsService svc, TtsSettings cfg) async {
    await svc.applySettings(cfg);
    await svc.speak(_kPreviewText);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(ttsSettingsProvider);
    final notifier = ref.read(ttsSettingsProvider.notifier);
    final service = ref.read(ttsServiceProvider);
    final theme = Theme.of(context);

    // Voz atualmente selecionada (ou null = padrão do sistema)
    final activeVoice = settings.voiceName == null
        ? null
        : _allVoices.where((v) => v.name == settings.voiceName).firstOrNull;

    return ListView(
      children: [
        // ── Velocidade ──────────────────────────────────────────
        sectionHeader('Velocidade de fala'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const Icon(Icons.slow_motion_video, size: 20, color: Colors.grey),
              Expanded(
                child: Slider(
                  value: settings.speechRate,
                  min: 0.1,
                  max: 1.0,
                  divisions: 9,
                  label: _rateLabel(settings.speechRate),
                  onChanged: (v) => notifier.setSpeechRate(v),
                  onChangeEnd: (_) => _preview(service, ref.read(ttsSettingsProvider)),
                ),
              ),
              const Icon(Icons.fast_forward, size: 20, color: Colors.grey),
            ],
          ),
        ),

        // ── Tom ────────────────────────────────────────────────
        sectionHeader('Tom (pitch)'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const Icon(Icons.arrow_downward, size: 20, color: Colors.grey),
              Expanded(
                child: Slider(
                  value: settings.pitch,
                  min: 0.5,
                  max: 2.0,
                  divisions: 15,
                  label: settings.pitch.toStringAsFixed(1),
                  onChanged: (v) => notifier.setPitch(v),
                  onChangeEnd: (_) => _preview(service, ref.read(ttsSettingsProvider)),
                ),
              ),
              const Icon(Icons.arrow_upward, size: 20, color: Colors.grey),
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: OutlinedButton.icon(
            icon: const Icon(Icons.play_arrow),
            label: const Text('Ouvir preview'),
            onPressed: () => _preview(service, settings),
          ),
        ),

        // ── Voz ────────────────────────────────────────────────
        sectionHeader('Voz'),

        // Card: voz ativa
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Card(
            color: theme.colorScheme.primaryContainer.withValues(alpha:0.4),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(Icons.record_voice_over,
                      color: theme.colorScheme.primary, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Voz ativa',
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          activeVoice == null
                              ? 'Padrão do sistema'
                              : _voiceLabel(activeVoice),
                          style: const TextStyle(fontSize: 14),
                        ),
                        if (activeVoice?.gender != null)
                          Text(
                            activeVoice!.gender!,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.play_circle_outline),
                    tooltip: 'Ouvir preview',
                    onPressed: () => _preview(service, settings),
                  ),
                ],
              ),
            ),
          ),
        ),

        if (_loadingVoices)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          // Toggle PT-BR / Todas
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Português (Brasil)')),
                ButtonSegment(value: false, label: Text('Todas as vozes')),
              ],
              selected: {_showOnlyPtBr},
              onSelectionChanged: (s) =>
                  setState(() => _showOnlyPtBr = s.first),
            ),
          ),

          if (_visible.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                _showOnlyPtBr
                    ? 'Nenhuma voz PT-BR encontrada no dispositivo.\nTente "Todas as vozes".'
                    : 'Nenhuma voz encontrada no dispositivo.',
                style: const TextStyle(color: Colors.grey),
              ),
            )
          else
            RadioGroup<String>(
              groupValue: settings.voiceName ?? '',
              onChanged: (val) async {
                final v = _visible.firstWhere((v) => v.name == val);
                await notifier.setVoice(v.name, v.locale);
                await _preview(service, ref.read(ttsSettingsProvider));
              },
              child: Column(
                children: _visible.map((v) {
                  final selected = settings.voiceName == v.name;
                  return Container(
                    color: selected
                        ? theme.colorScheme.primaryContainer.withValues(alpha:0.25)
                        : null,
                    child: RadioListTile<String>(
                      value: v.name,
                      title: Row(
                        children: [
                          Text(
                            _voiceLabel(v),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          if (v.gender != null) ...[
                            const SizedBox(width: 8),
                            _GenderChip(v.gender!),
                          ],
                          if (!v.isLocal) ...[
                            const SizedBox(width: 4),
                            const _NetworkChip(),
                          ],
                        ],
                      ),
                      subtitle: Text(
                        v.locale,
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      secondary: selected
                          ? Icon(Icons.check_circle,
                              color: theme.colorScheme.primary)
                          : null,
                    ),
                  );
                }).toList(),
              ),
            ),

          if (settings.voiceName != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextButton.icon(
                icon: const Icon(Icons.restore, size: 18),
                label: const Text('Usar voz padrão do sistema'),
                onPressed: () => notifier.clearVoice(),
              ),
            ),
        ],

        const SizedBox(height: 24),
      ],
    );
  }

  String _voiceLabel(_VoiceInfo v) =>
      v.displayName.isNotEmpty ? v.displayName : v.name;

  String _rateLabel(double r) {
    if (r <= 0.2) return 'Muito lenta';
    if (r <= 0.4) return 'Lenta';
    if (r <= 0.6) return 'Normal';
    if (r <= 0.8) return 'Rápida';
    return 'Muito rápida';
  }
}

// ── Chips decorativos ─────────────────────────────────────────

class _GenderChip extends StatelessWidget {
  final String gender;
  const _GenderChip(this.gender);

  @override
  Widget build(BuildContext context) {
    final isFem = gender == 'Feminino';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isFem ? Colors.pink.shade50 : Colors.blue.shade50,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isFem ? Icons.female : Icons.male,
            size: 12,
            color: isFem ? Colors.pink.shade400 : Colors.blue.shade400,
          ),
          const SizedBox(width: 2),
          Text(
            gender,
            style: TextStyle(
              fontSize: 10,
              color: isFem ? Colors.pink.shade400 : Colors.blue.shade400,
            ),
          ),
        ],
      ),
    );
  }
}

class _NetworkChip extends StatelessWidget {
  const _NetworkChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        'rede',
        style: TextStyle(fontSize: 10, color: Colors.orange.shade700),
      ),
    );
  }
}
