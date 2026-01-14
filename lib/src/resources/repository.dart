// lib/src/resources/repository.dart

import 'dart:async';
import '../models/item_model.dart';
import 'source.dart';
import 'news_api_provider.dart';
import 'news_db_provider.dart';

class Repository {
  // A list of all available data sources.
  // The order is critical: DB (cache) must come before the API.
  final List<Source> sources = <Source>[newsDbProvider, NewsApiProvider()];

  // A list of sources that are also caches.
  final List<Cache> caches = <Cache>[newsDbProvider];

  /// Fetches Top Ids.
  /// In this model, this will always be delegated to the API. Our loop
  /// works because NewsDbProvider.fetchTopIds() returns an empty list.
  Future<List<int>> fetchTopIds() async {
    // This assumes only ONE source will return a populated list for top IDs.
    for (final source in sources) {
      final ids = await source.fetchTopIds();
      if (ids.isNotEmpty) {
        return ids;
      }
    }
    return []; // Return empty if no source provides IDs.
  }

  /// Fetches a single item by iterating through sources.
  Future<ItemModel?> fetchItem(int id) async {
    ItemModel? item;
    Source? sourceFrom;

    // 1. Iterate through sources in the specified order (DB -> API).
    for (final source in sources) {
      item = await source.fetchItem(id);
      if (item != null) {
        // 2. If an item is found, record where it came from and break the loop.
        sourceFrom = source;
        break;
      }
    }

    // 3. If the item was found and it came from a source that is NOT a cache
    // (i.e., it came from the API), then add it to all available caches.
    if (item != null && sourceFrom != null && sourceFrom is! Cache) {
      for (final cache in caches) {
        cache.addItem(item); // "Fire-and-forget" write to cache
      }
    }

    return item;
  }

  Future<int> clearCaches() async {
    for (final cache in caches) {
      await cache.clear();
    }
    return 0;
  }
}
