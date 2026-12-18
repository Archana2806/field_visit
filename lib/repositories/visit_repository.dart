import 'package:sqflite/sqflite.dart';
import '../database/visit_database.dart';
import '../models/visit.dart';

class VisitRepository {
  VisitRepository(this._database);
  final VisitDatabase _database;

  Future<List<Visit>> getTodayVisits() async {
    final db = await _database.database;
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day).toUtc().toIso8601String();
    final end = DateTime(now.year, now.month, now.day + 1).toUtc().toIso8601String();
    final rows = await db.query('visits',
        where: 'created_at >= ? AND created_at < ?',
        whereArgs: [start, end],
        orderBy: 'created_at DESC');
    return rows.map(Visit.fromMap).toList();
  }

  Future<List<Visit>> getUnfinishedVisits() async {
    final db = await _database.database;
    final rows = await db.query('visits',
        where: 'sync_status IN (?, ?)', whereArgs: ['pending', 'failed'], orderBy: 'created_at ASC');
    return rows.map(Visit.fromMap).toList();
  }

  Future<void> recoverInterruptedSyncs() async {
    final db = await _database.database;
    await db.update('visits', {'sync_status': 'pending'},
        where: 'sync_status = ?', whereArgs: ['syncing']);
  }

  Future<void> save(Visit visit) async {
    final db = await _database.database;
    await db.insert('visits', visit.toMap(), conflictAlgorithm: ConflictAlgorithm.abort);
  }

  Future<void> update(Visit visit) async {
    final db = await _database.database;
    await db.update('visits', visit.toMap(), where: 'id = ?', whereArgs: [visit.id]);
  }
}
