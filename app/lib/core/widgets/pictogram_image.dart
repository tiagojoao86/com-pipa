import 'dart:io';
import 'package:flutter/material.dart';

/// Renderiza um pictograma a partir de [imageRef].
///
/// Se [imageRef] começa com "assets/" → usa Image.asset (banco bundled).
/// Caso contrário → usa Image.file (câmera ou galeria do usuário).
class PictogramImage extends StatelessWidget {
  final String imageRef;
  final BoxFit fit;

  const PictogramImage({
    super.key,
    required this.imageRef,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    if (imageRef.startsWith('assets/')) {
      return Image.asset(
        imageRef,
        fit: fit,
        errorBuilder: (_, _, _) => _placeholder(),
      );
    }
    return Image.file(
      File(imageRef),
      fit: fit,
      errorBuilder: (_, _, _) => _placeholder(),
    );
  }

  Widget _placeholder() => const Icon(
        Icons.image_not_supported_outlined,
        color: Colors.grey,
      );
}
