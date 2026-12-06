import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/database_provider.dart';
import 'data/datasources/board_local_datasource.dart';
import 'data/repositories/board_repository_impl.dart';
import 'domain/repositories/board_repository.dart';
import '../sync/providers/sync_providers.dart';

final boardLocalDatasourceProvider = Provider<BoardLocalDatasource>((ref) {
  return BoardLocalDatasource(
    ref.watch(appDatabaseProvider),
    // Cada edição agenda um sync (lido na hora da chamada: sem ciclo de providers)
    onLocalChange: () => ref.read(syncNotifierProvider.notifier).scheduleSync(),
  );
});

final boardRepositoryProvider = Provider<BoardRepository>((ref) {
  return BoardRepositoryImpl(ref.watch(boardLocalDatasourceProvider));
});
