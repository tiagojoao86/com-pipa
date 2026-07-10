class Pictogram {
  final String id;
  final String slug;
  final String label;
  final String category;
  final String assetPath;
  final List<String> synonyms;

  const Pictogram({
    required this.id,
    required this.slug,
    required this.label,
    required this.category,
    required this.assetPath,
    this.synonyms = const [],
  });
}
