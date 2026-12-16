import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:pulsefit/features/workouts/services/workout_local_database.dart';

void main() {
  late Directory temporaryDirectory;
  late String databasePath;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'pulsefit_migration_test_',
    );

    databasePath = path.join(temporaryDirectory.path, 'pulsefit_version2.db');
  });

  tearDown(() async {
    if (await temporaryDirectory.exists()) {
      await temporaryDirectory.delete(recursive: true);
    }
  });

  test(
    'preserves existing workout history during version 2 to 3 upgrade',
    () async {
      final oldDatabase = await openDatabase(
        databasePath,
        version: 2,
        onCreate: (db, version) async {
          await db.execute('''
          CREATE TABLE custom_workouts (
            id TEXT PRIMARY KEY,
            workout_json TEXT NOT NULL,
            sync_status TEXT NOT NULL,
            is_deleted INTEGER NOT NULL DEFAULT 0,
            updated_at TEXT NOT NULL
          )
        ''');

          await db.execute('''
          CREATE TABLE workout_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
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
        },
      );
      await oldDatabase.insert('workout_history', {
        'workout_id': 'workout_001',
        'workout_name': 'Beginner Full Body',
        'category': 'fullBody',
        'difficulty': 'beginner',
        'completed_at': DateTime(2026, 12, 12, 10, 30).toIso8601String(),
        'duration_seconds': 125,
        'completed_exercises': 4,
        'total_exercises': 4,
      });
      await oldDatabase.close();
      final localDatabase = WorkoutLocalDatabase.forTesting(
        databasePath: databasePath,
      );
      try {
        final pendingSessions = await localDatabase.getPendingWorkoutSessions();
        expect(pendingSessions.length, 1);
        final session = pendingSessions.first;
        expect(session.sessionUid, isNotEmpty);
        expect(session.workoutId, 'workout_001');
        expect(session.workoutName, 'Beginner Full Body');
        expect(session.category.name, 'fullBody');
        expect(session.difficulty.name, 'beginner');
        expect(session.durationSeconds, 125);
        expect(session.completedExerciseCount, 4);
        expect(session.totalExerciseCount, 4);
        final allSessions = await localDatabase.getWorkoutHistory();

        expect(allSessions.length, 1);
        expect(allSessions.first.sessionUid, session.sessionUid);
      } finally {
        await localDatabase.close();
      }
    },
  );
}
