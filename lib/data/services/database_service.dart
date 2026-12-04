import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

class DatabaseService {
  static const _dbName = 'vlille_copilot.db';
  static const _dbVersion = 1;

  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() {
    final factory = kIsWeb ? databaseFactoryFfiWeb : databaseFactory;
    return factory.openDatabase(
      _dbName,
      options: OpenDatabaseOptions(version: _dbVersion, onCreate: _onCreate),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE stations_cache (
        station_id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        address TEXT,
        city TEXT,
        bikes INTEGER NOT NULL,
        docks INTEGER NOT NULL,
        state TEXT,
        connected INTEGER NOT NULL,
        lat REAL NOT NULL,
        lon REAL NOT NULL,
        updated_at TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE favorites (
        station_id INTEGER PRIMARY KEY,
        alias TEXT,
        alert_threshold INTEGER NOT NULL DEFAULT 2,
        added_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE snapshots (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        station_id INTEGER NOT NULL,
        timestamp TEXT NOT NULL,
        bikes INTEGER NOT NULL,
        docks INTEGER NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_snapshots_station_time ON snapshots (station_id, timestamp)',
    );
  }

  Future<void> replaceStationsCache(List<Map<String, Object?>> rows) async {
    final db = await _database;
    await db.transaction((txn) async {
      await txn.delete('stations_cache');
      final batch = txn.batch();
      for (final row in rows) {
        batch.insert('stations_cache', row);
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<Map<String, Object?>>> getStationsCache() async {
    final db = await _database;
    return db.query('stations_cache', orderBy: 'name');
  }

  Future<List<Map<String, Object?>>> getFavorites() async {
    final db = await _database;
    return db.query('favorites', orderBy: 'added_at');
  }

  Future<void> insertFavorite(Map<String, Object?> row) async {
    final db = await _database;
    await db.insert('favorites', row, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteFavorite(int stationId) async {
    final db = await _database;
    await db.delete('favorites', where: 'station_id = ?', whereArgs: [stationId]);
  }

  Future<void> insertSnapshots(List<Map<String, Object?>> rows) async {
    final db = await _database;
    final batch = db.batch();
    for (final row in rows) {
      batch.insert('snapshots', row);
    }
    await batch.commit(noResult: true);
  }

  Future<int> deleteSnapshotsBefore(DateTime limit) async {
    final db = await _database;
    return db.delete(
      'snapshots',
      where: 'timestamp < ?',
      whereArgs: [limit.toIso8601String()],
    );
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}