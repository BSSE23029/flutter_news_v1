// test/src/resources/news_api_provider_test.dart

import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:http/testing.dart';
import 'package:news/src/resources/news_api_provider.dart'; // Make sure this path is correct for your project

// Every test file MUST have a main function that wraps the tests.
void main() {
  test('FetchTopIds returns a list of ids', () async {
    // SETUP
    final newsApi = NewsApiProvider();

    // Create a mock client that fakes a network call
    newsApi.client = MockClient((Request request) async {
      // We expect the request to be for 'topstories.json'
      // When it is, we return our fake data.
      return Response(json.encode([1, 2, 3, 4, 5]), 200);
    });

    // EXECUTION
    final ids = await newsApi.fetchTopIds();

    // VERIFICATION
    expect(ids, [1, 2, 3, 4, 5]);
  });

  // You can add a second test for your fetchItem method too
  test('fetchItem returns an ItemModel', () async {
    // SETUP
    final newsApi = NewsApiProvider();
    final jsonMap = {
      'id': 123,
      'deleted': false,
      'type': 'story',
      'by': 'test author',
      'time': 1680000000,
      'dead': false,
      'text': 'Test text here',
      'parent': null,
      'kids': [124, 125],
      'url': 'https://example.com/story',
      'score': 42,
      'title': 'Mock Story Title',
      'descendants': 10,
    };

    newsApi.client = MockClient((request) async {
      return Response(json.encode(jsonMap), 200);
    });

    // EXECUTION
    final item = await newsApi.fetchItem(
      999,
    ); // The id doesn't matter because we're mocking

    // VERIFICATION
    expect(item!.id, 123);
    expect(item.deleted, false);
    expect(item.type, 'story');
    expect(item.by, 'test author');
    expect(item.time, 1680000000);
    expect(item.dead, false);
    expect(item.text, 'Test text here');
    expect(item.parent, null);
    expect(item.kids, [124, 125]);
    expect(item.url, 'https://example.com/story');
    expect(item.score, 42);
    expect(item.title, 'Mock Story Title');
    expect(item.descendants, 10);
  });
}
