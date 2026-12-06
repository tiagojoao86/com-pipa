import 'dart:io';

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

  Widget _file(File file) =>
      Image.file(file, fit: fit, errorBuilder: (_, _, _) => _placeholder());

  Widget _placeholder() =>
      const Icon(Icons.image_not_supported_outlined, color: Colors.grey);
}
