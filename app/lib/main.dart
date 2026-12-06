import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/images/image_providers.dart';
import 'core/images/user_image_store.dart';
import 'core/network/network_providers.dart';
import 'core/network/token_store.dart';
import 'features/auth/providers/auth_providers.dart';
import 'features/board/board_providers.dart';
import 'features/board/dev_seeder.dart';
import 'features/sync/providers/sync_providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final tokens = TokenStore();
  await tokens.load();

  final docs = await getApplicationDocumentsDirectory();
  final imagesDir = Directory(p.join(docs.path, 'user_images'));
  await imagesDir.create(recursive: true);

  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      tokenStoreProvider.overrideWithValue(tokens),
      userImageStoreProvider.overrideWith(
        (ref) => UserImageStore(
          imagesDir,
          kApiUrl.isEmpty ? null : ref.watch(apiClientProvider),
        ),
      ),
      clearLocalDataProvider.overrideWith(
        (ref) =>
            () => ref.read(syncServiceProvider).clearLocalData(),
      ),
    ],
  );

  // Pranchas de exemplo só no modo offline (sem API): com login, o conteúdo
  // vem da conta e uma prancha de teste seria enviada para ela
  if (kDebugMode && kApiUrl.isEmpty) {
    await DevSeeder(container.read(boardRepositoryProvider)).seed();
  }

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  runApp(
    UncontrolledProviderScope(container: container, child: const PipaApp()),
  );
}
