import 'package:drift/drift.dart';
import '../../../../core/database/app_database.dart';
import '../../domain/entities/pictogram.dart';

class PictogramLocalDatasource {
  final AppDatabase _db;

  PictogramLocalDatasource(this._db);

  Future<List<Pictogram>> search(String query) async {
    if (query.trim().isEmpty) return [];
    final q = '%${query.toLowerCase()}%';
    final rows = await (_db.select(_db.pictograms)
          ..where((t) =>
              t.slug.lower().like(q) |
              t.label.lower().like(q) |
              t.synonyms.lower().like(q))
          ..limit(20))
        .get();
    return rows.map(_toPictogram).toList();
  }

  Future<List<Pictogram>> getAll() async {
    final rows = await (_db.select(_db.pictograms)
          ..orderBy([
            (t) => OrderingTerm.asc(t.category),
            (t) => OrderingTerm.asc(t.label),
          ]))
        .get();
    return rows.map(_toPictogram).toList();
  }

  Future<List<Pictogram>> getByCategory(String category) async {
    final rows = await (_db.select(_db.pictograms)
          ..where((t) => t.category.equals(category))
          ..orderBy([(t) => OrderingTerm.asc(t.label)]))
        .get();
    return rows.map(_toPictogram).toList();
  }

  Pictogram _toPictogram(PictogramRow r) => Pictogram(
        id: r.id,
        slug: r.slug,
        label: r.label,
        category: r.category,
        assetPath: r.assetPath,
        synonyms: r.synonyms?.split('|') ?? [],
      );
}
