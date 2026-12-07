import 'package:flutter/material.dart';

/// No portal o login é pelo próprio portal: quando a sessão acaba (ao abrir ou
/// no meio do uso), o app mostra este aviso em vez da tela de login do app.
class PortalSessionEndedPage extends StatelessWidget {
  const PortalSessionEndedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Sua sessão no portal terminou. Entre de novo no portal e abra a '
            'prancha outra vez.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18),
          ),
        ),
      ),
    );
  }
}
