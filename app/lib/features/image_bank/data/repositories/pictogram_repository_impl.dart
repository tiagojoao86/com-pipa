import '../../domain/entities/pictogram.dart';
import '../../domain/repositories/pictogram_repository.dart';
import '../datasources/pictogram_local_datasource.dart';

class PictogramRepositoryImpl implements PictogramRepository {
  final PictogramLocalDatasource _datasource;

  PictogramRepositoryImpl(this._datasource);

  @override
  Future<List<Pictogram>> search(String query) => _datasource.search(query);

  @override
  Future<List<Pictogram>> getByCategory(String category) =>
      _datasource.getByCategory(category);

  @override
  Future<List<Pictogram>> getAll() => _datasource.getAll();
}
