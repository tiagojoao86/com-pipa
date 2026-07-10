import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'features/auth/providers/auth_providers.dart';
import 'features/board/board_providers.dart';
import 'features/board/dev_seeder.dart';

const _supabaseUrl =
    String.fromEnvironment('SUPABASE_URL', defaultValue: '');
const _supabaseAnonKey =
    String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final supabaseConfigured = _supabaseUrl.isNotEmpty;

  if (supabaseConfigured) {
    await Supabase.initialize(
      url: _supabaseUrl,
      publishableKey: _supabaseAnonKey,
    );
  }

  final prefs = await SharedPreferences.getInstance();

  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      supabaseConfiguredProvider.overrideWithValue(supabaseConfigured),
    ],
  );

  if (kDebugMode) {
    await DevSeeder(container.read(boardRepositoryProvider)).seed();
  }

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  runApp(UncontrolledProviderScope(
    container: container,
    child: const PipaApp(),
  ));
}
