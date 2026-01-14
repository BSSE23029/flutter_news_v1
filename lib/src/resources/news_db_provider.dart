// lib/src/resources/news_db_provider.dart

import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:path/path.dart';
import 'dart:async';
import '../models/item_model.dart';
import 'source.dart';

class NewsDbProvider implements Cache {
  Database? db;

  // 1. REMOVE THE INIT CALL FROM THE CONSTRUCTOR
  // The constructor is now empty and does no work.
  NewsDbProvider();

  // 2. ADD A GUARD CLAUSE TO INIT
  // This ensures the database is only opened once.
  init() async {
    if (db != null) {
      return;
    }
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'items.db');
    db = await openDatabase(
      path,
      version: 1,
      onCreate: (Database newDb, int version) {
        // multi-line string literal
        newDb.execute("""
          CREATE TABLE Items
          (
            id INTEGER PRIMARY KEY,
            type TEXT,
            by TEXT,
            time INTEGER,
            text TEXT,
            parent INTEGER,
            kids TEXT,
            dead INTEGER,
            deleted INTEGER,
            url TEXT,
            score INTEGER,
            title TEXT,
            descendants INTEGER
          )
          """);
      },
    );
  }

  @override
  Future<List<int>> fetchTopIds() {
    return Future.value([]);
  }

  @override
  Future<ItemModel?> fetchItem(int id) async {
    // 3. THIS CHECK IS NOW CRUCIAL AND CORRECT
    // It will call init() only on the first attempt to fetch an item.
    if (db == null) {
      await init();
    }

    final maps = await db!.query(
      'Items',
      columns: null,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return ItemModel.fromDb(maps.first);
    }

    return null;
  }

  @override
  Future<int> addItem(ItemModel item) async {
    // 3. THIS CHECK IS NOW CRUCIAL AND CORRECT
    // It will call init() only on the first attempt to add an item.
    if (db == null) {
      await init();
    }
    return db!.insert(
      "Items",
      item.toMapForDb(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<int> clear() {
    return db!.delete("Items");
  }
}

final newsDbProvider = NewsDbProvider();
