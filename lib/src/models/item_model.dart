import 'dart:convert';

class ItemModel {
  final int id; // The item's unique id.
  final bool deleted; // True if the item is deleted.
  final String
  type; // The type of item: "job", "story", "comment", "poll", or "pollopt".
  final String by; // The username of the item's author.
  final int time; // Creation date of the item, in Unix Time.
  final String? text; // The comment, story or poll text. HTML.
  final bool dead; // True if the item is dead.
  final int? parent; // The comment's parent id.
  // final int? poll; // The pollopt's associated poll id.
  final List<int>?
  kids; // The ids of the item's comments, in ranked display order.
  final String? url; // The URL of the story.
  final int? score; // The story's score, or the votes for a pollopt.
  final String? title; // The title of the story, poll or job. HTML.
  // final List<int>? parts; // A list of related pollopts, in display order.
  final int? descendants; // Total comment count for stories or polls.

  ItemModel({
    required this.id,
    required this.deleted,
    required this.type,
    required this.by,
    required this.time,
    this.text,
    required this.dead,
    this.parent,
    // this.poll,
    this.kids,
    this.url,
    this.score,
    this.title,
    // this.parts,
    this.descendants,
  });

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    return ItemModel(
      id: json['id'],
      deleted: json['deleted'] ?? false,
      type: json['type'],
      by: json['by'] ?? '',
      time: json['time'],
      text: json['text'] ?? '',
      dead: json['dead'] ?? false,
      parent: json['parent'],

      // poll: json['poll'],
      kids:
          // Attempt to retrieve 'kids' from the JSON map.
          // It might be null, so we cast it to List? (nullable List).
          (json['kids'] as List?)
              // Use null-aware operator to only map if the list is not null.
              // If 'json['kids']' is null, the whole expression becomes null.
              ?.map(
                (kid) =>
                    // For each element in the list, cast it to int.
                    // This ensures types are correct (JSON may treat numbers as dynamic).
                    kid as int,

                // Convert the mapped Iterable back to a List<int>.
              )
              .toList() ??
          [],

      //kids: (json['kids'] as List?)?.map((kid) => kid as int).toList(),
      url: json['url'],
      score: json['score'],
      title: json['title'],
      // parts: json['parts'],
      descendants: json['descendants'] ?? 0,
    );
  }

  // The parameter is renamed from 'map' to 'dbMap' to avoid the name collision.
  // expression is returning null, and you're trying to cast it to a List
  factory ItemModel.fromDb(Map<String, dynamic> dbMap) {
    return ItemModel(
      id: dbMap['id'],
      deleted: dbMap['deleted'] == 1,
      type: dbMap['type'],
      by: dbMap['by'],
      time: dbMap['time'],
      text: dbMap['text'],
      dead: dbMap['dead'] == 1,
      parent: dbMap['parent'],
      kids: dbMap['kids'] == null
          ? null
          : jsonDecode(dbMap['kids']) == null
          ? null
          : (jsonDecode(dbMap['kids']) as List).cast<int>(),
      url: dbMap['url'],
      score: dbMap['score'],
      title: dbMap['title'],
      descendants: dbMap['descendants'],
    );
  }

  // Renamed for clarity. This map is specifically for the database.
  Map<String, dynamic> toMapForDb() {
    return {
      'id': id,
      'deleted': deleted ? 1 : 0,
      'type': type,
      'by': by,
      'time': time,
      'text': text,
      'dead': dead ? 1 : 0,
      'parent': parent,
      'kids': jsonEncode(kids),
      'url': url,
      'score': score,
      'title': title,
      'descendants': descendants,
    };
  }
}
