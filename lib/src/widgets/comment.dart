import 'package:flutter/material.dart';
import 'dart:async';
import '../models/item_model.dart';
import 'loading_container.dart';
import 'package:html/parser.dart';

class Comment extends StatelessWidget {
  final int? itemId;
  final Map<int, Future<ItemModel?>>? itemsMap;
  final int depth;

  const Comment({super.key, this.itemId, this.itemsMap, this.depth = 0});

  Widget build(context) {
    return FutureBuilder(
      future: itemsMap![itemId!],
      builder: (context, AsyncSnapshot<ItemModel?> snapshot) {
        if (!snapshot.hasData) return LoadingContainer();

        final children = <Widget>[];

        final item = snapshot.data!;

        children.add(
          ListTile(
            title: buildText(item),
            subtitle: Text(item.by),
            contentPadding: EdgeInsets.only(
              left: (depth + 1) * 16.0,
              right: 16.0,
            ),
          ),
        );
        children.add(Divider());

        item.kids!.forEach((kidId) {
          children.add(
            Comment(itemId: kidId, itemsMap: itemsMap, depth: depth + 1),
          );
        });

        return Column(children: children);
      },
    );
  }

  Widget buildText(ItemModel item) {
    // 1. Handle the case where text might be null.
    final rawHtml = item.text;
    if (rawHtml == null || rawHtml.isEmpty) {
      // Return an empty widget if there's no text.
      return const SizedBox.shrink();
    }

    // 2. Parse the HTML string.
    // The 'parse' function creates a document object.
    final document = parse(rawHtml);

    // 3. Extract the plain text from the parsed document.
    // This automatically decodes all HTML entities like ", ', etc.
    // The 'body?.text' safely gets text even if the body is null.
    final String parsedString = document.body?.text ?? '';

    // 4. Return the Text widget with the cleaned-up string.
    // Using trim() is good practice to remove leading/trailing whitespace.
    return Text(parsedString.trim());
  }
}
