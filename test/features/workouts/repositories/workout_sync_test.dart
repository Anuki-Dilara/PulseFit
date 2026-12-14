import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:pulsefit/features/workouts/models/workout.dart';
import 'package:pulsefit/features/workouts/repositories/workout_repository.dart';
import 'package:pulsefit/features/workouts/services/workout_api_service.dart';
import 'package:pulsefit/features/workouts/services/workout_local_database.dart';

// A fake API service prevents tests from making real network requests.
class FakeWorkoutApiService extends WorkoutApiService {
  bool isAvailable = true;

  final List<Workout> serverWorkouts = [];

  int createCalls = 0;
  int updateCalls = 0;
  int deleteCalls = 0;
  int getWorkoutsCalls = 0;

  void _checkConnection() {
    if (!isAvailable) {
      throw Exception(
        'Cannot connect to the server. Test connection unavailable.',
      );
    }
  }

  @override
  Future<bool> checkServerHealth() async {
    return isAvailable;
  }

  @override
  Future<List<Workout>> getWorkouts() async {
    getWorkoutsCalls++;
    _checkConnection();

    return List<Workout>.from(serverWorkouts);
  }

  @override
  Future<Workout> createWorkout(Workout workout) async {
    createCalls++;
    _checkConnection();

    final existingIndex = serverWorkouts.indexWhere(
      (item) => item.id == workout.id,
    );

    if (existingIndex >= 0) {
      serverWorkouts[existingIndex] = workout;
    } else {
      serverWorkouts.add(workout);
    }

    return workout;
  }

  @override
  Future<Workout> updateWorkout(String id, Workout workout) async {
    updateCalls++;
    _checkConnection();

    final existingIndex = serverWorkouts.indexWhere((item) => item.id == id);

    if (existingIndex >= 0) {
      serverWorkouts[existingIndex] = workout;
    } else {
      serverWorkouts.add(workout);
    }

    return workout;
  }

  @override
  Future<void> deleteWorkout(String id) async {
    deleteCalls++;
    _checkConnection();

    serverWorkouts.removeWhere((item) => item.id == id);
  }
}

// Create simple test workouts.
Workout createTestWorkout({
  String id = 'custom-001',
  String name = 'My Strength Workout',
}) {
  return Workout(
    id: id,
    name: name,
    description: 'A workout created for testing offline synchronisation.',
    category: WorkoutCategory.strength,
    durationMinutes: 20,
    difficulty: WorkoutDifficulty.beginner,
    equipment: ['Dumbbells'],
  );
}

void main() {
  late WorkoutLocalDatabase localDatabase;
  late FakeWorkoutApiService apiService;
  late WorkoutRepository repository;

  // Initialise SQLite for desktop-based automated tests.
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  // Give every test a separate in-memory database.
  setUp(() {
    localDatabase = WorkoutLocalDatabase.forTesting(
      databasePath: inMemoryDatabasePath,
    );

    apiService = FakeWorkoutApiService();

    repository = WorkoutRepository(
      apiService: apiService,
      localDatabase: localDatabase,
    );
  });

  // Close the temporary database after every test.
  tearDown(() async {
    await localDatabase.close();
  });

  group('Custom workout offline synchronisation', () {
    test('saves a newly created workout locally when offline', () async {
      // Arrange
      apiService.isAvailable = false;
      final workout = createTestWorkout();

      // Act
      final result = await repository.createCustomWorkout(workout);

      // Assert
      expect(result.id, workout.id);

      final pendingChanges = await localDatabase.getPendingChanges();

      expect(pendingChanges, hasLength(1));
      expect(pendingChanges.first.action, 'create');
      expect(pendingChanges.first.workout.name, workout.name);

      final syncInfo = await repository.getSyncInfo();

      expect(syncInfo.isOnline, false);
      expect(syncInfo.pendingCount, 1);
    });

    test('saves workout updates locally when offline', () async {
      // Arrange
      final originalWorkout = createTestWorkout();

      await localDatabase.saveWorkout(originalWorkout, syncStatus: 'synced');

      apiService.isAvailable = false;

      final updatedWorkout = createTestWorkout(
        name: 'Updated Strength Workout',
      );

      // Act
      final result = await repository.updateCustomWorkout(
        originalWorkout.id,
        updatedWorkout,
      );

      // Assert
      expect(result.name, 'Updated Strength Workout');

      final savedWorkouts = await localDatabase.getCustomWorkouts();

      expect(savedWorkouts, hasLength(1));
      expect(savedWorkouts.first.name, 'Updated Strength Workout');

      final pendingChanges = await localDatabase.getPendingChanges();

      expect(pendingChanges, hasLength(1));
      expect(pendingChanges.first.action, 'update');
    });

    test('keeps a workout deletion pending when offline', () async {
      // Arrange
      final workout = createTestWorkout();

      await localDatabase.saveWorkout(workout, syncStatus: 'synced');

      apiService.isAvailable = false;

      // Act
      await repository.deleteCustomWorkout(workout.id);

      // Assert
      final visibleWorkouts = await localDatabase.getCustomWorkouts();

      expect(visibleWorkouts, isEmpty);

      final pendingChanges = await localDatabase.getPendingChanges();

      expect(pendingChanges, hasLength(1));
      expect(pendingChanges.first.action, 'delete');
      expect(pendingChanges.first.workout.id, workout.id);
    });

    test('synchronises a pending workout creation when online', () async {
      // Arrange
      final workout = createTestWorkout();

      await localDatabase.saveWorkout(workout, syncStatus: 'create');

      // Act
      final savedWorkouts = await repository.getCustomWorkouts();

      // Assert
      expect(apiService.createCalls, 1);
      expect(apiService.getWorkoutsCalls, 1);

      expect(savedWorkouts, hasLength(1));
      expect(savedWorkouts.first.id, workout.id);

      final pendingChanges = await localDatabase.getPendingChanges();

      expect(pendingChanges, isEmpty);

      final syncInfo = await repository.getSyncInfo();

      expect(syncInfo.isOnline, true);
      expect(syncInfo.pendingCount, 0);
    });

    test('keeps pending changes when synchronisation fails', () async {
      // Arrange
      final workout = createTestWorkout();

      await localDatabase.saveWorkout(workout, syncStatus: 'create');

      apiService.isAvailable = false;

      // Act
      final savedWorkouts = await repository.getCustomWorkouts();

      // Assert
      expect(savedWorkouts, hasLength(1));
      expect(savedWorkouts.first.id, workout.id);

      final pendingChanges = await localDatabase.getPendingChanges();

      expect(pendingChanges, hasLength(1));
      expect(pendingChanges.first.action, 'create');

      final syncInfo = await repository.getSyncInfo();

      expect(syncInfo.isOnline, false);
      expect(syncInfo.pendingCount, 1);
    });

    test(
      'cancels a pending creation when deleted before synchronisation',
      () async {
        // Arrange
        apiService.isAvailable = false;
        final workout = createTestWorkout();

        await repository.createCustomWorkout(workout);

        expect(await localDatabase.getPendingChanges(), hasLength(1));

        // Act
        await repository.deleteCustomWorkout(workout.id);

        // Assert
        final pendingChanges = await localDatabase.getPendingChanges();
        final savedWorkouts = await localDatabase.getCustomWorkouts();

        expect(pendingChanges, isEmpty);
        expect(savedWorkouts, isEmpty);
      },
    );

    test('synchronises a pending workout deletion when online', () async {
      // Arrange
      final workout = createTestWorkout();

      await localDatabase.saveWorkout(workout, syncStatus: 'synced');

      await localDatabase.markWorkoutForDeletion(workout.id);

      apiService.serverWorkouts.add(workout);

      // Act
      final savedWorkouts = await repository.getCustomWorkouts();

      // Assert
      expect(apiService.deleteCalls, 1);
      expect(savedWorkouts, isEmpty);

      final pendingChanges = await localDatabase.getPendingChanges();

      expect(pendingChanges, isEmpty);

      final syncInfo = await repository.getSyncInfo();

      expect(syncInfo.isOnline, true);
      expect(syncInfo.pendingCount, 0);
    });
  });
  test('synchronises a pending workout update when online', () async {
    // Arrange
    final originalWorkout = createTestWorkout(
      name: 'Original Strength Workout',
    );

    final updatedWorkout = createTestWorkout(name: 'Updated Strength Workout');

    apiService.serverWorkouts.add(originalWorkout);

    await localDatabase.saveWorkout(updatedWorkout, syncStatus: 'update');

    // Act
    final savedWorkouts = await repository.getCustomWorkouts();

    // Assert
    expect(apiService.updateCalls, 1);
    expect(savedWorkouts, hasLength(1));
    expect(savedWorkouts.first.name, 'Updated Strength Workout');

    final pendingChanges = await localDatabase.getPendingChanges();

    expect(pendingChanges, isEmpty);

    final syncInfo = await repository.getSyncInfo();

    expect(syncInfo.isOnline, true);
    expect(syncInfo.pendingCount, 0);
  });
}
