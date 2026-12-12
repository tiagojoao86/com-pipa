import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/images/image_providers.dart';
import '../../../../core/theme/brand.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/widgets/pictogram_image.dart';
import '../../../board/domain/entities/board_button.dart';
import '../../../board/domain/entities/board_page.dart';
import '../../../board/domain/entities/sidebar_button.dart';
import '../../../image_bank/presentation/pictogram_picker_modal.dart';
import '../../domain/verb_conjugation.dart';
import '../../providers/player_providers.dart';
import '../../providers/player_state.dart';
import 'settings/settings_drawer.dart' show confirmDelete;
import 'color_field.dart';
import 'verb_conjugation_dialog.dart';

const _uuid = Uuid();

/// Foto da câmera/galeria para um botão. No tablet, copia para a pasta de
/// imagens e o sync envia depois. Na web (portal) não há pasta: envia na hora
/// e devolve a referência `image:<id>`. Null se cancelou ou falhou.
Future<String?> _pickButtonImage(
  BuildContext context,
  WidgetRef ref,
  ImageSource source,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final xfile = await ImagePicker().pickImage(source: source, imageQuality: 85);
  if (xfile == null) return null;

  if (kIsWeb) {
    try {
      return await ref
          .read(userImageStoreProvider)
          .uploadBytes(await xfile.readAsBytes(), xfile.name);
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
      return null;
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Não foi possível ler a imagem.')),
      );
      return null;
    }
  }

  final dir = await getApplicationDocumentsDirectory();
  final imgDir = Directory(p.join(dir.path, 'user_images'));
  await imgDir.create(recursive: true);
  final dest = p.join(imgDir.path, '${_uuid.v4()}.jpg');
  await File(xfile.path).copy(dest);
  return dest;
}

// ─── Entrypoints ─────────────────────────────────────────────────────────────

void showSingleButtonEditor(
  BuildContext context, {
  required PlayerNotifier notifier,
  required PlayerState state,
  BoardButton? button,
  int row = 0,
  int col = 0,
  int subPageIndex = 0,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => _SingleEditor(
      notifier: notifier,
      pages: state.pages,
      currentPageId: state.currentPageId ?? '',
      button: button,
      row: row,
      col: col,
      subPageIndex: subPageIndex,
    ),
  );
}

void showBatchButtonEditor(
  BuildContext context, {
  required PlayerNotifier notifier,
  required PlayerState state,
}) {
  final buttons = state.currentPageButtons
      .where((b) => state.selectedButtonIds.contains(b.id))
      .toList();
  if (buttons.isEmpty) return;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => _BatchEditor(
      notifier: notifier,
      pages: state.pages,
      buttons: buttons,
    ),
  );
}

// ─── Editor único ────────────────────────────────────────────────────────────

class _SingleEditor extends ConsumerStatefulWidget {
  final PlayerNotifier notifier;
  final List<BoardPage> pages;
  final String currentPageId;
  final BoardButton? button;
  final int row;
  final int col;
  final int subPageIndex;

  const _SingleEditor({
    required this.notifier,
    required this.pages,
    required this.currentPageId,
    this.button,
    this.row = 0,
    this.col = 0,
    this.subPageIndex = 0,
  });

  @override
  ConsumerState<_SingleEditor> createState() => _SingleEditorState();
}

class _SingleEditorState extends ConsumerState<_SingleEditor> {
  late final TextEditingController _displayCtrl;
  late final TextEditingController _ttsCtrl;
  late bool _vocalize;
  late bool _conjugate;
  late String? _navigateToPageId;
  late int? _bgColor;
  late int? _borderColor;
  late String? _imageRef;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final b = widget.button;
    _displayCtrl = TextEditingController(text: b?.textDisplay ?? '');
    _ttsCtrl     = TextEditingController(text: b?.textTts ?? '');
    _vocalize         = b?.actionVocalize ?? true;
    _conjugate        = b?.conjugateVerb ?? false;
    _navigateToPageId = b?.actionNavigateToPageId;
    _bgColor          = b?.bgColor;
    _borderColor      = b?.borderColor;
    _imageRef         = b?.imageRef;
  }

  @override
  void dispose() {
    _displayCtrl.dispose();
    _ttsCtrl.dispose();
    super.dispose();
  }

  void _previewConjugation() {
    final now = DateTime.now();
    showVerbConjugation(
      context,
      button: BoardButton(
        id: widget.button?.id ?? '',
        pageId: widget.currentPageId,
        subPageIndex: 0,
        row: 0,
        col: 0,
        textDisplay: _displayCtrl.text.trim(),
        textTts: _ttsCtrl.text.trim().isEmpty ? null : _ttsCtrl.text.trim(),
        imageRef: _imageRef,
        bgColor: _bgColor,
        borderColor: _borderColor,
        actionVocalize: true,
        createdAt: now,
        updatedAt: now,
      ),
      useTu: ref.read(playerNotifierProvider).board?.useTu ?? false,
      onSelect: (_, _) {},
    );
  }

  Future<void> _openPictogramPicker() async {
    final picked = await showPictogramPicker(context);
    if (picked != null && mounted) {
      setState(() => _imageRef = picked.assetPath);
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final ref = await _pickButtonImage(context, this.ref, source);
    if (ref != null && mounted) setState(() => _imageRef = ref);
  }

  Future<void> _save() async {
    if (_displayCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('O texto do botão não pode estar vazio.')),
      );
      return;
    }
    setState(() => _saving = true);
    final b = widget.button;
    final now = DateTime.now();
    final button = BoardButton(
      id: b?.id ?? _uuid.v4(),
      pageId: b?.pageId ?? widget.currentPageId,
      subPageIndex: b?.subPageIndex ?? widget.subPageIndex,
      row: b?.row ?? widget.row,
      col: b?.col ?? widget.col,
      textDisplay: _displayCtrl.text.trim(),
      textTts: _ttsCtrl.text.trim().isEmpty ? null : _ttsCtrl.text.trim(),
      imageRef: _imageRef,
      bgColor: _bgColor,
      borderColor: _borderColor,
      actionVocalize: _vocalize,
      actionNavigateToPageId: _navigateToPageId,
      conjugateVerb: _conjugate && canConjugate(_displayCtrl.text),
      createdAt: b?.createdAt ?? now,
      updatedAt: now,
    );
    await widget.notifier.saveButton(button);
    await ref.read(recentColorsProvider.notifier).use([_bgColor, _borderColor]);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final b = widget.button;
    if (b == null) return;
    final ok = await confirmDelete(
      context,
      'Excluir o botão "${b.textDisplay}"?',
    );
    if (ok && mounted) {
      await widget.notifier.deleteButton(b.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.button != null;

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.85,
      child: Column(
        children: [
          _Handle(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
            child: Row(
              children: [
                Text(
                  isEditing ? 'Editar botão' : 'Novo botão',
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: 'Cancelar',
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                16, 4, 16, MediaQuery.of(context).viewInsets.bottom + 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionLabel('Texto'),
                  TextField(
                    controller: _displayCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Exibido no botão',
                      border: OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    autofocus: !isEditing,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _ttsCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Falado pelo TTS (vazio = usa o texto exibido)',
                      border: OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  const SizedBox(height: 16),
                  _SectionLabel('Ações'),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Vocalizar ao tocar'),
                    value: _vocalize,
                    onChanged: (v) => setState(() => _vocalize = v),
                  ),
                  // Só aparece quando o texto começa com um verbo
                  ListenableBuilder(
                    listenable: _displayCtrl,
                    builder: (context, _) {
                      final verb =
                          _vocalize ? conjugate(_displayCtrl.text) : null;
                      if (verb == null) return const SizedBox.shrink();
                      final examples = [
                        for (final t in VerbTense.values)
                          '"${verb.form(t, VerbPerson.eu)}"',
                      ].join(', ');
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Conjugar o verbo'),
                            subtitle: Text(
                              'Mostra as formas do verbo: $examples…',
                            ),
                            value: _conjugate,
                            onChanged: (v) => setState(() => _conjugate = v),
                          ),
                          if (_conjugate && !isKnownVerb(_displayCtrl.text))
                            const _VerbWarning(),
                          // Conferir antes de salvar: palavra que não é verbo
                          // ou escrita errada gera formas sem sentido
                          if (_conjugate)
                            TextButton.icon(
                              icon: const Icon(Icons.visibility_outlined),
                              label: const Text('Ver todas as formas'),
                              onPressed: _previewConjugation,
                            ),
                        ],
                      );
                    },
                  ),
                  _PageSelector(
                    label: 'Navegar para página',
                    pages: widget.pages,
                    selectedPageId: _navigateToPageId,
                    onSelected: (id) => setState(() => _navigateToPageId = id),
                  ),
                  const SizedBox(height: 16),
                  _SectionLabel('Imagem'),
                  _ImagePicker(
                    imageRef: _imageRef,
                    onOpenPicker: _openPictogramPicker,
                    onPickFromCamera: () => _pickImage(ImageSource.camera),
                    onPickFromGallery: () => _pickImage(ImageSource.gallery),
                    onClear: () => setState(() => _imageRef = null),
                  ),
                  const SizedBox(height: 16),
                  _SectionLabel('Cor de fundo'),
                  ColorField(
                    selected: _bgColor,
                    onSelected: (c) => setState(() => _bgColor = c),
                  ),
                  const SizedBox(height: 16),
                  _SectionLabel('Cor da borda'),
                  ColorField(
                    selected: _borderColor,
                    onSelected: (c) => setState(() => _borderColor = c),
                    includeNull: true,
                  ),
                  ColorClipboardRow(
                    current: (bg: _bgColor, border: _borderColor),
                    onPaste: (c) => setState(() {
                      _bgColor = c.bg;
                      _borderColor = c.border;
                    }),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      if (isEditing)
                        IconButton(
                          icon: Icon(Icons.delete_outline,
                              color: Colors.red.shade300),
                          tooltip: 'Excluir botão',
                          onPressed: _delete,
                        ),
                      if (isEditing) const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: _saving ? null : _save,
                          style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(48)),
                          child: _saving
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2),
                                )
                              : Text(isEditing ? 'Salvar' : 'Criar botão'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Editor em lote ──────────────────────────────────────────────────────────

class _BatchEditor extends ConsumerStatefulWidget {
  final PlayerNotifier notifier;
  final List<BoardPage> pages;
  final List<BoardButton> buttons;

  const _BatchEditor({
    required this.notifier,
    required this.pages,
    required this.buttons,
  });

  @override
  ConsumerState<_BatchEditor> createState() => _BatchEditorState();
}

class _BatchEditorState extends ConsumerState<_BatchEditor> {
  bool _changeDisplay = false;
  bool _changeTts = false;
  bool _changeBgColor = false;
  bool _changeBorderColor = false;
  bool _changeVocalize = false;
  bool _changeNavigate = false;

  final _displayCtrl = TextEditingController();
  final _ttsCtrl = TextEditingController();
  bool _vocalize = true;
  String? _navigateToPageId;
  int? _bgColor;
  int? _borderColor;
  bool _saving = false;

  @override
  void dispose() {
    _displayCtrl.dispose();
    _ttsCtrl.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    if (_changeDisplay && _displayCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('O texto não pode estar vazio.')),
      );
      return;
    }
    setState(() => _saving = true);
    await widget.notifier.applyBatchEdit(BatchEdit(
      textDisplay: _changeDisplay ? _displayCtrl.text.trim() : null,
      changeTextTts: _changeTts,
      textTts: _changeTts
          ? (_ttsCtrl.text.trim().isEmpty ? null : _ttsCtrl.text.trim())
          : null,
      changeBgColor: _changeBgColor,
      bgColor: _bgColor,
      changeBorderColor: _changeBorderColor,
      borderColor: _borderColor,
      changeActionVocalize: _changeVocalize,
      actionVocalize: _vocalize,
      changeActionNavigate: _changeNavigate,
      actionNavigateToPageId: _navigateToPageId,
    ));
    await ref.read(recentColorsProvider.notifier).use([
      if (_changeBgColor) _bgColor,
      if (_changeBorderColor) _borderColor,
    ]);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.85,
      child: Column(
        children: [
          _Handle(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Row(
              children: [
                Icon(Icons.checklist, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Editar ${widget.buttons.length} botões',
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              'Marque apenas os campos que deseja alterar. Os demais serão preservados individualmente.',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ),
          const Divider(),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                16, 4, 16, MediaQuery.of(context).viewInsets.bottom + 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionLabel('Texto'),
                  _BatchField(
                    label: 'Texto exibido',
                    enabled: _changeDisplay,
                    onToggle: (v) => setState(() => _changeDisplay = v),
                    child: TextField(
                      controller: _displayCtrl,
                      enabled: _changeDisplay,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _BatchField(
                    label: 'Texto falado (TTS)',
                    enabled: _changeTts,
                    onToggle: (v) => setState(() => _changeTts = v),
                    child: TextField(
                      controller: _ttsCtrl,
                      enabled: _changeTts,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SectionLabel('Ações'),
                  _BatchField(
                    label: 'Vocalizar ao tocar',
                    enabled: _changeVocalize,
                    onToggle: (v) => setState(() => _changeVocalize = v),
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Vocalizar'),
                      value: _vocalize,
                      onChanged: _changeVocalize
                          ? (v) => setState(() => _vocalize = v)
                          : null,
                    ),
                  ),
                  _BatchField(
                    label: 'Navegar para página',
                    enabled: _changeNavigate,
                    onToggle: (v) => setState(() => _changeNavigate = v),
                    child: _PageSelector(
                      label: 'Página de destino',
                      pages: widget.pages,
                      selectedPageId: _navigateToPageId,
                      onSelected: _changeNavigate
                          ? (id) => setState(() => _navigateToPageId = id)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SectionLabel('Aparência'),
                  _BatchField(
                    label: 'Cor de fundo',
                    enabled: _changeBgColor,
                    onToggle: (v) => setState(() => _changeBgColor = v),
                    child: ColorField(
                      selected: _bgColor,
                      enabled: _changeBgColor,
                      onSelected: (c) => setState(() => _bgColor = c),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _BatchField(
                    label: 'Cor da borda',
                    enabled: _changeBorderColor,
                    onToggle: (v) => setState(() => _changeBorderColor = v),
                    child: ColorField(
                      selected: _borderColor,
                      enabled: _changeBorderColor,
                      onSelected: (c) => setState(() => _borderColor = c),
                      includeNull: true,
                    ),
                  ),
                  ColorClipboardRow(
                    onPaste: (c) => setState(() {
                      _changeBgColor = true;
                      _bgColor = c.bg;
                      _changeBorderColor = true;
                      _borderColor = c.border;
                    }),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _saving ? null : _apply,
                    style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48)),
                    child: _saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Aplicar a todos os selecionados'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Editor de botão da barra lateral ────────────────────────────────────────

void showSidebarButtonEditor(
  BuildContext context, {
  required PlayerNotifier notifier,
  required PlayerState state,
  SidebarButton? button,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => _SidebarEditor(
      notifier: notifier,
      pages: state.pages,
      boardId: state.board?.id ?? '',
      sortOrder: state.sidebarButtons.length,
      button: button,
    ),
  );
}

class _SidebarEditor extends ConsumerStatefulWidget {
  final PlayerNotifier notifier;
  final List<BoardPage> pages;
  final String boardId;
  final int sortOrder;
  final SidebarButton? button;

  const _SidebarEditor({
    required this.notifier,
    required this.pages,
    required this.boardId,
    required this.sortOrder,
    this.button,
  });

  @override
  ConsumerState<_SidebarEditor> createState() => _SidebarEditorState();
}

class _SidebarEditorState extends ConsumerState<_SidebarEditor> {
  late final TextEditingController _displayCtrl;
  late final TextEditingController _ttsCtrl;
  late bool _vocalize;
  late String? _navigateToPageId;
  late int? _bgColor;
  late int? _borderColor;
  late String? _imageRef;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final b = widget.button;
    _displayCtrl = TextEditingController(text: b?.textDisplay ?? '');
    _ttsCtrl = TextEditingController(text: b?.textTts ?? '');
    _vocalize = b?.actionVocalize ?? true;
    _navigateToPageId = b?.actionNavigateToPageId;
    _bgColor = b?.bgColor;
    _borderColor = b?.borderColor;
    _imageRef = b?.imageRef;
  }

  @override
  void dispose() {
    _displayCtrl.dispose();
    _ttsCtrl.dispose();
    super.dispose();
  }

  Future<void> _openPictogramPicker() async {
    final picked = await showPictogramPicker(context);
    if (picked != null && mounted) {
      setState(() => _imageRef = picked.assetPath);
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final ref = await _pickButtonImage(context, this.ref, source);
    if (ref != null && mounted) setState(() => _imageRef = ref);
  }

  Future<void> _save() async {
    if (_displayCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('O texto do botão não pode estar vazio.')),
      );
      return;
    }
    setState(() => _saving = true);
    final b = widget.button;
    final now = DateTime.now();
    final button = SidebarButton(
      id: b?.id ?? _uuid.v4(),
      boardId: b?.boardId ?? widget.boardId,
      sortOrder: b?.sortOrder ?? widget.sortOrder,
      textDisplay: _displayCtrl.text.trim(),
      textTts: _ttsCtrl.text.trim().isEmpty ? null : _ttsCtrl.text.trim(),
      imageRef: _imageRef,
      bgColor: _bgColor,
      borderColor: _borderColor,
      actionVocalize: _vocalize,
      actionNavigateToPageId: _navigateToPageId,
      createdAt: b?.createdAt ?? now,
      updatedAt: now,
    );
    await widget.notifier.saveSidebarButton(button);
    await ref.read(recentColorsProvider.notifier).use([_bgColor, _borderColor]);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final b = widget.button;
    if (b == null) return;
    final ok = await confirmDelete(
      context,
      'Excluir "${b.textDisplay}" da barra lateral?',
    );
    if (ok && mounted) {
      await widget.notifier.deleteSidebarButton(b.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.button != null;

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.85,
      child: Column(
        children: [
          _Handle(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
            child: Row(
              children: [
                Text(
                  isEditing
                      ? 'Editar botão da barra lateral'
                      : 'Novo botão da barra lateral',
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: 'Cancelar',
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                  16, 4, 16, MediaQuery.of(context).viewInsets.bottom + 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionLabel('Texto'),
                  TextField(
                    controller: _displayCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Exibido no botão',
                      border: OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    autofocus: !isEditing,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _ttsCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Falado pelo TTS (vazio = usa o texto exibido)',
                      border: OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  const SizedBox(height: 16),
                  _SectionLabel('Ações'),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Vocalizar ao tocar'),
                    value: _vocalize,
                    onChanged: (v) => setState(() => _vocalize = v),
                  ),
                  _PageSelector(
                    label: 'Navegar para página',
                    pages: widget.pages,
                    selectedPageId: _navigateToPageId,
                    onSelected: (id) => setState(() => _navigateToPageId = id),
                  ),
                  const SizedBox(height: 16),
                  _SectionLabel('Imagem'),
                  _ImagePicker(
                    imageRef: _imageRef,
                    onOpenPicker: _openPictogramPicker,
                    onPickFromCamera: () => _pickImage(ImageSource.camera),
                    onPickFromGallery: () => _pickImage(ImageSource.gallery),
                    onClear: () => setState(() => _imageRef = null),
                  ),
                  const SizedBox(height: 16),
                  _SectionLabel('Cor de fundo'),
                  ColorField(
                    selected: _bgColor,
                    onSelected: (c) => setState(() => _bgColor = c),
                  ),
                  const SizedBox(height: 16),
                  _SectionLabel('Cor da borda'),
                  ColorField(
                    selected: _borderColor,
                    onSelected: (c) => setState(() => _borderColor = c),
                    includeNull: true,
                  ),
                  ColorClipboardRow(
                    current: (bg: _bgColor, border: _borderColor),
                    onPaste: (c) => setState(() {
                      _bgColor = c.bg;
                      _borderColor = c.border;
                    }),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      if (isEditing)
                        IconButton(
                          icon: Icon(Icons.delete_outline,
                              color: Colors.red.shade300),
                          tooltip: 'Excluir botão',
                          onPressed: _delete,
                        ),
                      if (isEditing) const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: _saving ? null : _save,
                          style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(48)),
                          child: _saving
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2),
                                )
                              : Text(isEditing ? 'Salvar' : 'Criar botão'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Widgets auxiliares ───────────────────────────────────────────────────────

class _Handle extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      );
}

/// A palavra não está na lista de verbos conhecidos: pode não ser verbo ou
/// estar escrita errada. Só avisa, não impede de ligar.
class _VerbWarning extends StatelessWidget {
  const _VerbWarning();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: VilaAzul.argilaClaro,
      borderRadius: BorderRadius.circular(8),
    ),
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.warning_amber_rounded,
          size: 20,
          color: VilaAzul.terracotaTexto,
        ),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            'Esta palavra não é reconhecida como verbo. Confira as formas '
            'em "Ver todas as formas".',
            style: TextStyle(color: VilaAzul.terracotaEscuro),
          ),
        ),
      ],
    ),
  );
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
            letterSpacing: 1,
          ),
        ),
      );
}

class _BatchField extends StatelessWidget {
  final String label;
  final bool enabled;
  final void Function(bool) onToggle;
  final Widget child;

  const _BatchField({
    required this.label,
    required this.enabled,
    required this.onToggle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Checkbox(
          value: enabled,
          onChanged: (v) => onToggle(v ?? false),
          visualDensity: VisualDensity.compact,
        ),
        Expanded(
          child: Opacity(
            opacity: enabled ? 1.0 : 0.4,
            child: child,
          ),
        ),
      ],
    );
  }
}

// ─── Seletor de imagem ────────────────────────────────────────────────────────

class _ImagePicker extends StatelessWidget {
  final String? imageRef;
  final VoidCallback onOpenPicker;
  final VoidCallback onPickFromCamera;
  final VoidCallback onPickFromGallery;
  final VoidCallback onClear;

  const _ImagePicker({
    required this.imageRef,
    required this.onOpenPicker,
    required this.onPickFromCamera,
    required this.onPickFromGallery,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Preview + botão de seleção
        Row(
          children: [
            // Preview
            GestureDetector(
              onTap: onOpenPicker,
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: imageRef != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(7),
                        child: PictogramImage(imageRef: imageRef!),
                      )
                    : Icon(Icons.image_outlined,
                        size: 32, color: Colors.grey.shade400),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FilledButton.icon(
                    icon: const Icon(Icons.grid_view, size: 18),
                    label: Text(imageRef == null
                        ? 'Selecionar pictograma'
                        : 'Trocar pictograma'),
                    onPressed: onOpenPicker,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(40),
                    ),
                  ),
                  if (imageRef != null) ...[
                    const SizedBox(height: 4),
                    TextButton.icon(
                      icon: const Icon(Icons.clear, size: 16),
                      label: const Text('Remover imagem'),
                      onPressed: onClear,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.red.shade400,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Na web (portal): um seletor de arquivo do computador
        if (kIsWeb)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.upload_file, size: 18),
              label: const Text('Enviar imagem do computador'),
              onPressed: onPickFromGallery,
            ),
          )
        else ...[
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.camera_alt, size: 18),
                  label: const Text('Câmera'),
                  onPressed: onPickFromCamera,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.photo_library, size: 18),
                  label: const Text('Galeria'),
                  onPressed: onPickFromGallery,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _PageSelector extends StatelessWidget {
  final String label;
  final List<BoardPage> pages;
  final String? selectedPageId;
  final void Function(String?)? onSelected;

  const _PageSelector({
    required this.label,
    required this.pages,
    required this.selectedPageId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final selectedPage =
        pages.where((p) => p.id == selectedPageId).firstOrNull;

    return Row(
      children: [
        Text(label, style: const TextStyle(fontSize: 14)),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton(
            onPressed: onSelected == null
                ? null
                : () => _showPagePicker(context),
            child: Text(
              selectedPage?.title ?? 'Nenhuma',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        if (selectedPageId != null && onSelected != null)
          IconButton(
            icon: const Icon(Icons.clear, size: 18),
            tooltip: 'Remover navegação',
            onPressed: () => onSelected!(null),
            visualDensity: VisualDensity.compact,
          ),
      ],
    );
  }

  Future<void> _showPagePicker(BuildContext context) async {
    final picked = await showDialog<String?>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Navegar para'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, null),
            child: const Text('Nenhuma (não navegar)'),
          ),
          ...pages.map(
            (page) => SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, page.id),
              child: Text(page.title),
            ),
          ),
        ],
      ),
    );
    if (context.mounted) onSelected!(picked);
  }
}
