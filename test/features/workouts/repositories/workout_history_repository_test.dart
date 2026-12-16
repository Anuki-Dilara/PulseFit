import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:pulsefit/features/workouts/models/workout.dart';
import 'package:pulsefit/features/workouts/models/workout_session_record.dart';
import 'package:pulsefit/features/workouts/repositories/workout_history_repository.dart';
import 'package:pulsefit/features/workouts/services/workout_api_service.dart';
import 'package:pulsefit/features/workouts/services/workout_local_database.dart';

class FakeWorkoutHistoryApiService extends WorkoutApiService {
  bool isAvailable = true;
  final List<WorkoutSessionRecord> serverSessions = [];
  int uploadCalls = 0;
  int downloadCalls = 0;
  @override
  Future<void> createWorkoutSession(WorkoutSessionRecord session) async {
    uploadCalls++;
    if (!isAvailable) {
      throw Exception('Test server unavailable.');
    }
    final existingIndex = serverSessions.indexWhere(
      (item) => item.sessionUid == session.sessionUid,
    );
    if (existingIndex == -1) {
      serverSessions.add(session);
    }
  }

  @override
  Future<List<WorkoutSessionRecord>> getWorkoutSessions() async {
    downloadCalls++;

    if (!isAvailable) {
      throw Exception('Test server unavailable.');
    }

    return List<WorkoutSessionRecord>.from(serverSessions);
  }
}

WorkoutSessionRecord createTestSession({
  String sessionUid = 'session_test_001',
  String workoutName = 'Beginner Full Body',
}) {
  return WorkoutSessionRecord(
    sessionUid: sessionUid,
    workoutId: 'workout_001',
    workoutName: workoutName,
    category: WorkoutCategory.fullBody,
    difficulty: WorkoutDifficulty.beginner,
    completedAt: DateTime(2026, 12, 12, 10, 30),
    durationSeconds: 125,
    completedExerciseCount: 4,
    totalExerciseCount: 4,
  );
}

void main() {
  late WorkoutLocalDatabase localDatabase;
  late FakeWorkoutHistoryApiService apiService;
  late WorkoutHistoryRepository repository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    localDatabase = WorkoutLocalDatabase.forTesting(
      databasePath: inMemoryDatabasePath,
    );

    apiService = FakeWorkoutHistoryApiService();

    repository = WorkoutHistoryRepository(
      database: localDatabase,
      apiService: apiService,
    );
  });

  tearDown(() async {
    await localDatabase.close();
  });

  group('Workout history synchronisation', () {
    test('uploads pending sessions and marks them as synced', () async {
      final session = createTestSession();

      await localDatabase.saveWorkoutSession(session);

      expect(await repository.hasPendingWorkoutSessions(), isTrue);

      await repository.synchronizeWorkoutHistory();

      expect(apiService.uploadCalls, 1);
      expect(await repository.hasPendingWorkoutSessions(), isFalse);

      final history = await localDatabase.getWorkoutHistory();

      expect(history.length, 1);
      expect(history.first.sessionUid, session.sessionUid);
    });

    test('downloads server sessions into local SQLite', () async {
      final session = createTestSession();

      apiService.serverSessions.add(session);

      await repository.synchronizeWorkoutHistory();

      final history = await localDatabase.getWorkoutHistory();

      expect(apiService.downloadCalls, 1);
      expect(history.length, 1);
      expect(history.first.sessionUid, session.sessionUid);
      expect(history.first.workoutName, session.workoutName);

      expect(await repository.hasPendingWorkoutSessions(), isFalse);
    });

    test('keeps pending sessions when upload fails', () async {
      apiService.isAvailable = false;

      final session = createTestSession();

      await localDatabase.saveWorkoutSession(session);

      await repository.synchronizeWorkoutHistory();

      expect(apiService.uploadCalls, 1);

      expect(await repository.hasPendingWorkoutSessions(), isTrue);

      final history = await localDatabase.getWorkoutHistory();

      expect(history.length, 1);
      expect(history.first.sessionUid, session.sessionUid);
    });

    test('does not upload or store duplicate sessions', () async {
      final session = createTestSession();

      await localDatabase.saveWorkoutSession(session);

      await repository.synchronizeWorkoutHistory();
      await repository.synchronizeWorkoutHistory();

      expect(apiService.uploadCalls, 1);

      final history = await localDatabase.getWorkoutHistory();

      expect(history.length, 1);
      expect(history.first.sessionUid, session.sessionUid);

      expect(await repository.hasPendingWorkoutSessions(), isFalse);
    });
  });
}
