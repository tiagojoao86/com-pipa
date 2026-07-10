import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database_provider.dart';
import '../data/datasources/pictogram_local_datasource.dart';
import '../data/repositories/pictogram_repository_impl.dart';
import '../domain/entities/pictogram.dart';
import '../domain/repositories/pictogram_repository.dart';

final pictogramRepositoryProvider = Provider<PictogramRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return PictogramRepositoryImpl(PictogramLocalDatasource(db));
});

final pictogramSearchProvider =
    FutureProvider.family<List<Pictogram>, String>((ref, query) {
  return ref.read(pictogramRepositoryProvider).search(query);
});

final allPictogramsProvider = FutureProvider<List<Pictogram>>((ref) {
  return ref.read(pictogramRepositoryProvider).getAll();
});
