// lib/src/resources/source.dart

import '../models/item_model.dart';

/// Defines the contract for any data source that can provide Hacker News data.
/// This includes both remote APIs and local caches.
abstract class Source {
  Future<List<int>> fetchTopIds();

  /// Fetches a single item. Returns null if the item is not found.
  Future<ItemModel?> fetchItem(int id);
}

/// Defines the contract for a cache.
/// A cache can do everything a Source can, plus it can store items.
abstract class Cache extends Source {
  /// Adds an item to the cache. Returns the id of the inserted record.
  Future<int> addItem(ItemModel item);
  Future<int> clear();
}
