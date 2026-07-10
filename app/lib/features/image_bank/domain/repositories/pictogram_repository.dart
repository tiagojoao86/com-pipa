import '../entities/pictogram.dart';

abstract class PictogramRepository {
  /// Busca pictogramas por palavra, label ou sinônimo.
  /// Retorna lista vazia se [query] estiver vazio.
  Future<List<Pictogram>> search(String query);

  Future<List<Pictogram>> getByCategory(String category);

  Future<List<Pictogram>> getAll();
}
