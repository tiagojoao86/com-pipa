import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;

import '../network/api_client.dart';

/// Imagens enviadas pelos usuários (câmera/galeria).
///
/// Formatos de `imageRef`:
/// - `assets/...` — pictograma do banco embutido no app;
/// - `image:<uuid>` — imagem no servidor; cópia local em `user_images/<uuid>`;
/// - caminho absoluto — foto ainda não enviada (o sync faz o upload e troca
///   o caminho pela referência `image:`).
class UserImageStore {
  static const prefix = 'image:';

  final Directory dir;
  final ApiClient? _api;
  final _downloads = <String, Future<File?>>{};

  UserImageStore(this.dir, this._api);

  static bool isRemote(String? ref) => ref != null && ref.startsWith(prefix);

  static bool isLocalFile(String? ref) =>
      ref != null && !ref.startsWith('assets/') && !isRemote(ref);

  File cacheFile(String ref) =>
      File(p.join(dir.path, ref.substring(prefix.length)));

  /// Arquivo local da imagem, se já existir (sem rede).
  File? localFile(String ref) {
    if (isRemote(ref)) {
      final f = cacheFile(ref);
      return f.existsSync() ? f : null;
    }
    final f = File(ref);
    return f.existsSync() ? f : null;
  }

  /// Apaga as fotos guardadas no aparelho (pranchas tiradas do tablet). Na
  /// web não há pasta.
  Future<void> clear() async {
    _downloads.clear();
    if (kIsWeb || !dir.existsSync()) return;
    for (final f in dir.listSync()) {
      await f.delete(recursive: true);
    }
  }

  /// Arquivo local, baixando do servidor se preciso. Null se não der.
  Future<File?> resolve(String ref) async {
    final local = localFile(ref);
    if (local != null || !isRemote(ref) || _api == null) return local;
    // Chaves no corpo: devolver a Future removida faria o whenComplete
    // esperar por ela mesma (deadlock)
    return _downloads[ref] ??= _download(ref).whenComplete(() {
      _downloads.remove(ref);
    });
  }

  Future<File?> _download(String ref) async {
    try {
      final id = ref.substring(prefix.length);
      final bytes = await _api!.getBytes('/images/$id');
      final file = cacheFile(ref);
      final tmp = File('${file.path}.part');
      await tmp.writeAsBytes(bytes, flush: true);
      return await tmp.rename(file.path);
    } on ApiException {
      return null;
    }
  }

  /// Versão web (portal): não há arquivo local, então a imagem escolhida é
  /// enviada na hora e o botão já grava a referência `image:<id>`.
  Future<String> uploadBytes(Uint8List bytes, String filename) async {
    final json =
        await _api!.uploadFile('/images', 'file', bytes, filename)
            as Map<String, dynamic>;
    return json['ref'] as String;
  }

  /// Envia uma foto local e devolve a referência `image:<id>`. A foto é
  /// copiada para o cache com o nome do id, para não precisar baixar de volta.
  Future<String?> upload(String path) async {
    final file = File(path);
    if (!file.existsSync()) return null;
    final json =
        await _api!.uploadFile(
              '/images',
              'file',
              await file.readAsBytes(),
              p.basename(path),
            )
            as Map<String, dynamic>;
    final ref = json['ref'] as String;
    final cached = cacheFile(ref);
    if (!cached.existsSync()) await file.copy(cached.path);
    return ref;
  }
}
