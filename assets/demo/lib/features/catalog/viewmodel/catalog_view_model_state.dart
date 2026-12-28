import '../model/catalog_model.dart';

enum CatalogStatus { initial, loading, success, failure }

class CatalogViewModelState {
  CatalogViewModelState(this.status, {List<CatalogItem>? items})
    : items = items == null ? null : List.unmodifiable(items);

  /// Status of the latest request; [items] may be from an earlier one.
  final CatalogStatus status;

  /// Null until the first successful load; an empty list is a real result.
  final List<CatalogItem>? items;
}
