import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'user_image_store.dart';

/// Inicializado em main.dart (precisa do diretório de documentos).
final userImageStoreProvider = Provider<UserImageStore>((ref) {
  throw UnimplementedError('UserImageStore não inicializado');
});

/// Arquivo local de uma imagem `image:<id>`, baixando se necessário.
final userImageFileProvider = FutureProvider.family<File?, String>((
  ref,
  imageRef,
) {
  return ref.watch(userImageStoreProvider).resolve(imageRef);
});
