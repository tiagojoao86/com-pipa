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
import 'core/platform.dart';
import 'core/web/portal_session.dart';
import 'features/auth/providers/auth_providers.dart';
import 'features/board/board_providers.dart';
import 'features/board/dev_seeder.dart';
import 'features/sync/providers/sync_providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final tokens = TokenStore();
  if (kInPortal) {
    // Dentro do portal: entra com a sessão de quem está logado nele
    final portal = await sessionFromPortal(kApiUrl);
    if (portal == null) {
      runApp(const PortalSessionMissing());
      return;
    }
    await tokens.save(portal.session);
    await prefs.setString('device_nickname', portal.nickname);
    await prefs.remove('guest_mode');
    portalAccountId = portal.session.userId;
  } else {
    await tokens.load();
  }

  // Na web não há sistema de arquivos: as imagens vêm direto da rede
  // (PictogramImage) e o diretório nunca é usado
  final Directory imagesDir;
  if (kIsWeb) {
    imagesDir = Directory('');
  } else {
    final docs = await getApplicationDocumentsDirectory();
    imagesDir = Directory(p.join(docs.path, 'user_images'));
    await imagesDir.create(recursive: true);
  }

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
      detachLocalDataProvider.overrideWith(
        (ref) =>
            () => ref.read(syncServiceProvider).detach(),
      ),
    ],
  );

  // Pranchas de exemplo só no modo offline (sem API): com login, o conteúdo
  // vem da conta e uma prancha de teste seria enviada para ela
  if (kDebugMode && kApiUrl.isEmpty) {
    await DevSeeder(container.read(boardRepositoryProvider)).seed();
  }

  if (!kIsWeb) {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  runApp(
    UncontrolledProviderScope(container: container, child: const PipaApp()),
  );
}

/// Portal sem sessão (expirou ou saiu em outra aba): o login é pelo portal.
class PortalSessionMissing extends StatelessWidget {
  const PortalSessionMissing({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Sua sessão no portal terminou. Entre de novo no portal e '
              'abra a prancha outra vez.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18),
            ),
          ),
        ),
      ),
    );
  }
}
