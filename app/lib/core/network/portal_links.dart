import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'network_providers.dart';

/// Abre uma página do portal no navegador do aparelho. O portal é servido no
/// mesmo endereço da API ([kApiUrl]).
Future<void> openPortal(BuildContext context, String path) async {
  final messenger = ScaffoldMessenger.of(context);
  final url = Uri.parse('$kApiUrl$path');
  var opened = false;
  try {
    opened = await launchUrl(url, mode: LaunchMode.externalApplication);
  } catch (_) {
    opened = false;
  }
  if (!opened) {
    messenger.showSnackBar(
      SnackBar(content: Text('Não foi possível abrir o navegador. Acesse $url')),
    );
  }
}
