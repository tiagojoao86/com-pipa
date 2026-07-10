import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/database_provider.dart';
import 'data/datasources/board_local_datasource.dart';
import 'data/repositories/board_repository_impl.dart';
import 'domain/repositories/board_repository.dart';

final boardLocalDatasourceProvider = Provider<BoardLocalDatasource>((ref) {
  return BoardLocalDatasource(ref.watch(appDatabaseProvider));
});

final boardRepositoryProvider = Provider<BoardRepository>((ref) {
  return BoardRepositoryImpl(ref.watch(boardLocalDatasourceProvider));
});
