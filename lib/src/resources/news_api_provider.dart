// lib/src/resources/news_api_provider.dart

import 'dart:convert';
import 'package:http/http.dart' show Client;
import '../models/item_model.dart';
import 'source.dart'; // Import the new abstract classes

final _root = 'https://hacker-news.firebaseio.com/v0';

class NewsApiProvider implements Source {
  // Implement the Source interface
  Client client = Client();

  @override
  Future<List<int>> fetchTopIds() async {
    final response = await client.get(Uri.parse('$_root/topstories.json'));
    final ids = json.decode(response.body);

    return ids.cast<int>();
  }

  @override
  Future<ItemModel?> fetchItem(int id) async {
    final response = await client.get(Uri.parse('$_root/item/$id.json'));

    // The HN API returns 'null' for items that don't exist or were deleted.
    if (response.body == 'null') {
      return null;
    }

    final parsedJson = json.decode(response.body);

    return ItemModel.fromJson(parsedJson);
  }
}
