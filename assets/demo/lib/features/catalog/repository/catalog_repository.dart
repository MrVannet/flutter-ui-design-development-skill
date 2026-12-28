import '../model/catalog_model.dart';

abstract interface class CatalogRepository {
  Future<List<CatalogItem>> fetch();
}

/// In-memory demo data, not a backend implementation.
class DemoCatalogRepository implements CatalogRepository {
  @override
  Future<List<CatalogItem>> fetch() async => const [
    CatalogItem('notebook', 'Notebook', 'Hardcover · A5'),
    CatalogItem('pen', 'Pen set', 'Fine-tip · 3 colors'),
    CatalogItem('planner', 'Planner', 'Weekly layouts'),
    CatalogItem('pouch', 'Desk pouch', 'Organize essentials'),
  ];
}
