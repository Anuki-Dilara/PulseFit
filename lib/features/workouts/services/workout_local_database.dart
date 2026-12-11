import 'dart:convert';

import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/workout.dart';

class PendingWorkoutChange {
  const PendingWorkoutChange({required this.workout, required this.action});
  final Workout workout;
  final String action;
}

class WorkoutLocalDatabase {
  WorkoutLocalDatabase._();
  static final WorkoutLocalDatabase instance = WorkoutLocalDatabase._();
  static const String _databaseName = 'pulsefit.db';
  static const String _tableName = 'custom_workouts';
  Database? _database;
  //open local database
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    final databaseFolder = await getDatabasesPath();
    final databasePath = path.join(databaseFolder, _databaseName);
    _database = await openDatabase(
      databasePath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id TEXT PRIMARY KEY,
            workout_json TEXT NOT NULL,
            sync_status TEXT NOT NULL,
            is_deleted INTEGER NOT NULL DEFAULT 0,
            updated_at TEXT NOT NULL
          )
        ''');
      },
    );
    return _database!;
  }

  //convert workout into db record
  Map<String, dynamic> _toDatabaseRecord(Workout workout, String syncStatus) {
    return {
      'id': workout.id,
      'workout_json': jsonEncode(workout.toJson()),
      'sync_status': syncStatus,
      'is_deleted': 0,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  //convertdb record back into Workout
  Workout _fromDatabaseRecord(Map<String, dynamic> record) {
    final workoutData = Map<String, dynamic>.from(
      jsonDecode(record['workout_json'] as String) as Map,
    );
    workoutData['id'] = record['id'];
    return Workout.fromJson(workoutData);
  }

  // Get all custom workouts saved locally
  Future<List<Workout>> getCustomWorkouts() async {
    final db = await database;
    final records = await db.query(
      _tableName,
      where: 'is_deleted = ?',
      whereArgs: [0],
      orderBy: 'updated_at DESC',
    );
    return records.map(_fromDatabaseRecord).toList();
  }

  //save workout locally
  Future<void> saveWorkout(
    Workout workout, {
    required String syncStatus,
  }) async {
    final db = await database;
    final existing = await db.query(
      _tableName,
      columns: ['sync_status'],
      where: 'id = ?',
      whereArgs: [workout.id],
      limit: 1,
    );
    String status = syncStatus;
    if (existing.isNotEmpty && existing.first['sync_status'] == 'create') {
      status = 'create';
    }
    await db.insert(
      _tableName,
      _toDatabaseRecord(workout, status),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Cache workouts received from the server
  Future<void> cacheServerWorkouts(List<Workout> workouts) async {
    final db = await database;
    await db.transaction((transaction) async {
      for (final workout in workouts) {
        final existing = await transaction.query(
          _tableName,
          columns: ['sync_status'],
          where: 'id = ?',
          whereArgs: [workout.id],
          limit: 1,
        );
        // Do not overwrite changes waiting for synchronisation
        if (existing.isNotEmpty && existing.first['sync_status'] != 'synced') {
          continue;
        }
        await transaction.insert(
          _tableName,
          _toDatabaseRecord(workout, 'synced'),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  // Get workouts waiting for synchronisation
  Future<List<PendingWorkoutChange>> getPendingChanges() async {
    final db = await database;

    final records = await db.query(
      _tableName,
      where: 'sync_status != ?',
      whereArgs: ['synced'],
      orderBy: 'updated_at ASC',
    );
    return records.map((record) {
      return PendingWorkoutChange(
        workout: _fromDatabaseRecord(record),
        action: record['sync_status'] as String,
      );
    }).toList();
  }

  //***
  Future<void> markWorkoutAsSynced(
    String previousId,
    Workout serverWorkout,
  ) async {
    final db = await database;
    await db.transaction((transaction) async {
      await transaction.delete(
        _tableName,
        where: 'id = ?',
        whereArgs: [previousId],
      );
      await transaction.insert(
        _tableName,
        _toDatabaseRecord(serverWorkout, 'synced'),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  // Mark a locally deleted workout as pending delete
  Future<void> markWorkoutForDeletion(String id) async {
    final db = await database;
    final records = await db.query(
      _tableName,
      columns: ['sync_status'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (records.isEmpty) {
      return;
    }
    if (records.first['sync_status'] == 'create') {
      await db.delete(_tableName, where: 'id = ?', whereArgs: [id]);
      return;
    }
    // Keep deletion until server confirm it
    await db.update(
      _tableName,
      {
        'sync_status': 'delete',
        'is_deleted': 1,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Remove locally deleted workout after server confirm
  Future<void> removeSyncedDeletion(String id) async {
    final db = await database;
    await db.delete(_tableName, where: 'id = ?', whereArgs: [id]);
  }
}
