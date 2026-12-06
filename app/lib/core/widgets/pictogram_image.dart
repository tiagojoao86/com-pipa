import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../images/image_providers.dart';
import '../images/user_image_store.dart';

/// Renderiza um pictograma a partir de [imageRef].
///
/// - `assets/...` → banco de imagens embutido;
/// - `image:<id>` → imagem enviada (cache local, baixada se faltar);
/// - caminho de arquivo → foto local ainda não sincronizada.
class PictogramImage extends ConsumerWidget {
  final String imageRef;
  final BoxFit fit;

  const PictogramImage({
    super.key,
    required this.imageRef,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (kIsWeb) return _web();
    if (imageRef.startsWith('assets/')) {
      return Image.asset(
        imageRef,
        fit: fit,
        errorBuilder: (_, _, _) => _placeholder(),
      );
    }
    if (UserImageStore.isRemote(imageRef)) {
      final local = ref.read(userImageStoreProvider).localFile(imageRef);
      if (local != null) return _file(local);
      return ref
          .watch(userImageFileProvider(imageRef))
          .when(
            data: (file) => file != null ? _file(file) : _placeholder(),
            loading: () => const Center(
              child: SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            error: (_, _) => _placeholder(),
          );
    }
    return _file(File(imageRef));
  }

  /// Na web (dentro do portal): pictogramas do banco em WebP servidos pelo
  /// nginx, e imagens enviadas direto da API (o cookie da sessão autentica).
  Widget _web() {
    final bank = RegExp(r'^assets/image-bank/([\w-]+)\.png$').firstMatch(imageRef);
    final String url;
    if (bank != null) {
      url = '/image-bank/${bank.group(1)}.webp';
    } else if (UserImageStore.isRemote(imageRef)) {
      url = '/api/v1/images/${imageRef.substring(UserImageStore.prefix.length)}';
    } else {
      return _placeholder(); // foto que só existe no tablet
    }
    return Image.network(
      url,
      fit: fit,
      errorBuilder: (_, _, _) => _placeholder(),
    );
  }

  Widget _file(File file) =>
      Image.file(file, fit: fit, errorBuilder: (_, _, _) => _placeholder());

  Widget _placeholder() =>
      const Icon(Icons.image_not_supported_outlined, color: Colors.grey);
}
