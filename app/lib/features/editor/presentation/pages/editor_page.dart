import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class EditorPage extends StatelessWidget {
  const EditorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editor de Pranchas'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: const Center(
        child: Text('Editor — em construção', style: TextStyle(fontSize: 24)),
      ),
    );
  }
}
