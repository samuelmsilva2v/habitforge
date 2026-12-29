import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import 'game.dart';

/// Guarda o personagem inteiro como uma linha JSON, trocada de forma atômica.
class Store {
  Store(this._db);
  final Database _db;

  static Future<Store> open() async => Store(
    await openDatabase(
      'habitforge.db',
      version: 1,
      onCreate: (db, _) => db.execute(
        'CREATE TABLE save(id INTEGER PRIMARY KEY, data TEXT NOT NULL)',
      ),
    ),
  );

  Future<Game?> load() async {
    final rows = await _db.query('save', where: 'id = 1');
    if (rows.isEmpty) return null;
    return Game.fromJson(jsonDecode(rows.first['data'] as String));
  }

  Future<void> save(Game g) => _db.insert('save', {
    'id': 1,
    'data': jsonEncode(g.toJson()),
  }, conflictAlgorithm: ConflictAlgorithm.replace);
}
