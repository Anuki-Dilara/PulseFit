import 'dart:convert';

import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/workout.dart';
import '../models/workout_session_record.dart';

class PendingWorkoutChange {
  const PendingWorkoutChange({required this.workout, required this.action});
  final Workout workout;
  final String action;
}

class WorkoutLocalDatabase {
  WorkoutLocalDatabase._({this._databasePath, this._accountId});
  WorkoutLocalDatabase.forTesting({required String databasePath})
    : this._(databasePath: databasePath);

  WorkoutLocalDatabase.forAccount({required String userId})
    : this._(accountId: userId);
  final String? _databasePath;
  final String? _accountId;
  static const String _tableName = 'custom_workouts';
  static const String _historyTableName = 'workout_history';
  Database? _database;
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    final databasePath =
        _databasePath ??
        path.join(
          await getDatabasesPath(),
          'pulsefit_${_accountId!.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_')}.db',
        );
    _database = await openDatabase(
      databasePath,
      version: 3,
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
        await _createWorkoutHistoryTable(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createWorkoutHistoryTable(db);
        }
        if (oldVersion >= 2 && oldVersion < 3) {
          await _upgradeWorkoutHistoryToVersion3(db);
        }
      },
    );
    return _database!;
  }

  // Create the completed workout history table
  Future<void> _createWorkoutHistoryTable(Database db) async {
    await db.execute('''
    CREATE TABLE $_historyTableName (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      session_uid TEXT NOT NULL,
      sync_status TEXT NOT NULL DEFAULT 'pending',
      workout_id TEXT NOT NULL,
      workout_name TEXT NOT NULL,
      category TEXT NOT NULL,
      difficulty TEXT NOT NULL,
      completed_at TEXT NOT NULL,
      duration_seconds INTEGER NOT NULL,
      completed_exercises INTEGER NOT NULL,
      total_exercises INTEGER NOT NULL
    )
  ''');

    await db.execute('''
    CREATE UNIQUE INDEX IF NOT EXISTS
    index_workout_history_session_uid
    ON $_historyTableName (session_uid)
  ''');
  }

  // Upgrade existing workout history to support cloud synchronisation.
  Future<void> _upgradeWorkoutHistoryToVersion3(Database db) async {
    // Add a unique session identifier.
    await db.execute('''
    ALTER TABLE $_historyTableName
    ADD COLUMN session_uid TEXT
  ''');
    await db.execute('''
    ALTER TABLE $_historyTableName
    ADD COLUMN sync_status TEXT NOT NULL DEFAULT 'pending'
  ''');
    final records = await db.query(
      _historyTableName,
      columns: ['id', 'session_uid'],
    );

    for (final record in records) {
      final sessionUid = record['session_uid'] as String?;

      if (sessionUid == null || sessionUid.isEmpty) {
        await db.update(
          _historyTableName,
          {'session_uid': WorkoutSessionRecord.generateSessionUid()},
          where: 'id = ?',
          whereArgs: [record['id']],
        );
      }
    }
    await db.execute('''
    CREATE UNIQUE INDEX IF NOT EXISTS
    index_workout_history_session_uid
    ON $_historyTableName (session_uid)
  ''');
  }

  // Close the database after an automated test
  Future<void> close() async {
    final currentDatabase = _database;
    _database = null;

    if (currentDatabase != null) {
      await currentDatabase.close();
    }
  }

  //convert workout into database record
  Map<String, dynamic> _toDatabaseRecord(Workout workout, String syncStatus) {
    return {
      'id': workout.id,
      'workout_json': jsonEncode(workout.toJson()),
      'sync_status': syncStatus,
      'is_deleted': 0,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  //convert a database record back into Workout
  Workout _fromDatabaseRecord(Map<String, dynamic> record) {
    final workoutData = Map<String, dynamic>.from(
      jsonDecode(record['workout_json'] as String) as Map,
    );
    workoutData['id'] = record['id'];
    return Workout.fromJson(workoutData);
  }

  // Get all custom workouts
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

  // Save workout locall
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

  Future<void> removeSyncedDeletion(String id) async {
    final db = await database;

    await db.delete(_tableName, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> saveWorkoutSession(WorkoutSessionRecord session) async {
    final db = await database;

    final sessionData = session.toMap()
      ..remove('id')
      ..['sync_status'] = 'pending';

    return db.insert(_historyTableName, sessionData);
  }

  Future<List<WorkoutSessionRecord>> getPendingWorkoutSessions() async {
    final db = await database;

    final records = await db.query(
      _historyTableName,
      where: 'sync_status = ?',
      whereArgs: ['pending'],
      orderBy: 'completed_at ASC',
    );

    return records.map(WorkoutSessionRecord.fromMap).toList();
  }

  Future<void> markWorkoutSessionAsSynced(String sessionUid) async {
    final db = await database;

    await db.update(
      _historyTableName,
      {'sync_status': 'synced'},
      where: 'session_uid = ?',
      whereArgs: [sessionUid],
    );
  }

  Future<void> cacheSyncedWorkoutSessions(
    List<WorkoutSessionRecord> sessions,
  ) async {
    final db = await database;

    await db.transaction((transaction) async {
      for (final session in sessions) {
        final sessionData = session.toMap()
          ..remove('id')
          ..['sync_status'] = 'synced';

        await transaction.insert(
          _historyTableName,
          sessionData,
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    });
  }

  //newest first
  Future<List<WorkoutSessionRecord>> getWorkoutHistory() async {
    final db = await database;

    final records = await db.query(
      _historyTableName,
      orderBy: 'completed_at DESC',
    );

    return records.map(WorkoutSessionRecord.fromMap).toList();
  }
}
