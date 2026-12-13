import '../models/workout.dart';
import '../models/workout_exercise.dart';
import '../services/workout_api_service.dart';
import '../services/workout_local_database.dart';

import 'package:flutter/foundation.dart';

class WorkoutSyncInfo {
  const WorkoutSyncInfo({
    required this.isOnline,
    required this.pendingCount,
    this.errorMessage,
  });
  final bool isOnline;
  final int pendingCount;
  final String? errorMessage;
}

class WorkoutRepository {
  WorkoutRepository({
    WorkoutApiService? apiService,
    WorkoutLocalDatabase? localDatabase,
  }) : _apiService = apiService ?? WorkoutApiService(),
       _localDatabase = localDatabase ?? WorkoutLocalDatabase.instance;
  final WorkoutApiService _apiService;
  final WorkoutLocalDatabase _localDatabase;
  bool _isOnline = false;
  String? _syncErrorMessage;
  Future<WorkoutSyncInfo> getSyncInfo() async {
    final pendingChanges = await _localDatabase.getPendingChanges();
    return WorkoutSyncInfo(
      isOnline: _isOnline,
      pendingCount: pendingChanges.length,
      errorMessage: _syncErrorMessage,
    );
  }

  // Check whether the PulseFit backend is available
  Future<bool> checkServerHealth() async {
    final isAvailable = await _apiService.checkServerHealth();

    _isOnline = isAvailable;

    if (isAvailable) {
      _syncErrorMessage = null;
    }

    return isAvailable;
  }

  // Update status when device has no network connection
  void markOffline() {
    _isOnline = false;
    _syncErrorMessage = null;
  }

  final List<Workout> _workouts = const [
    Workout(
      id: 'workout_001',
      name: 'Beginner Full Body',
      description: 'A gentle full-body workout using bodyweight exercises.',
      category: WorkoutCategory.fullBody,
      durationMinutes: 15,
      difficulty: WorkoutDifficulty.beginner,
      equipment: [],
      exercises: [
        WorkoutExercise(
          id: 'exercise_001',
          name: 'Bodyweight Squats',
          description: 'Stand with your feet shoulder-width apart, bend your knees and hips, then return to standing.',
          sets: 2,
          repetitions: 10,
          restSeconds: 30,
        ),
        WorkoutExercise(
          id: 'exercise_002',
          name: 'Wall Push-ups',
          description: 'Stand facing a wall, place your hands against it and gently bend and straighten your elbows.',
          sets: 2,
          repetitions: 8,
          restSeconds: 30,
        ),
        WorkoutExercise(
          id: 'exercise_003',
          name: 'Glute Bridges',
          description: 'Lie on your back with your knees bent and lift your hips before slowly lowering them.',
          sets: 2,
          repetitions: 12,
          restSeconds: 30,
        ),
        WorkoutExercise(
          id: 'exercise_004',
          name: 'Bird-Dog',
          description: 'Start on your hands and knees, then extend the opposite arm and leg.',
          sets: 2,
          repetitions: 8,
          restSeconds: 30,
        ),
      ],
    ),
    Workout(
      id: 'workout_002',
      name: 'Cardio Starter',
      description: 'A beginner-friendly cardio routine to improve movement and cardiovascular fitness.',
      category: WorkoutCategory.cardio,
      durationMinutes: 20,
      difficulty: WorkoutDifficulty.beginner,
      equipment: [],
      exercises: [
        WorkoutExercise(
          id: 'exercise_005',
          name: 'March in Place',
          description: 'Stand upright and march gently on the spot, lifting your knees alternately.',
          sets: 2,
          durationSeconds: 60,
          restSeconds: 30,
        ),
        WorkoutExercise(
          id: 'exercise_006',
          name: 'Step Touch',
          description: 'Step to one side and bring the other foot towards it. Repeat in the opposite direction.',
          sets: 2,
          durationSeconds: 60,
          restSeconds: 30,
        ),
        WorkoutExercise(
          id: 'exercise_007',
          name: 'Standing Knee Raises',
          description: 'Stand upright and lift one knee towards your waist, then alternate legs.',
          sets: 2,
          durationSeconds: 45,
          restSeconds: 30,
        ),
        WorkoutExercise(
          id: 'exercise_008',
          name: 'Low-Impact Jacks',
          description: 'Step one foot out at a time while raising your arms, then return to the starting position.',
          sets: 2,
          durationSeconds: 45,
          restSeconds: 30,
        ),
      ],
    ),
    Workout(
      id: 'workout_003',
      name: 'Upper Body Strength',
      description: 'A beginner-friendly upper body workout using dumbbells to develop strength and control.',
      category: WorkoutCategory.strength,
      durationMinutes: 25,
      difficulty: WorkoutDifficulty.intermediate,
      equipment: ['Dumbbells'],
      exercises: [
        WorkoutExercise(
          id: 'exercise_009',
          name: 'Dumbbell Bicep Curls',
          description: 'Stand upright holding dumbbells with your palms facing forward. Bend your elbows to lift the weights, then lower them slowly.',
          sets: 2,
          repetitions: 10,
          restSeconds: 45,
        ),
        WorkoutExercise(
          id: 'exercise_010',
          name: 'Dumbbell Shoulder Press',
          description: 'Hold dumbbells at shoulder height and press them upwards with control, then slowly return to the starting position.',
          sets: 2,
          repetitions: 10,
          restSeconds: 45,
        ),
        WorkoutExercise(
          id: 'exercise_011',
          name: 'Bent-Over Dumbbell Rows',
          description: 'Hinge forward at your hips with a straight back. Pull the dumbbells towards your waist, then lower them slowly.',
          sets: 2,
          repetitions: 10,
          restSeconds: 45,
        ),
        WorkoutExercise(
          id: 'exercise_012',
          name: 'Dumbbell Floor Press',
          description: 'Lie on your back with your knees bent. Hold dumbbells above your chest, lower them towards the floor and press upwards.',
          sets: 2,
          repetitions: 10,
          restSeconds: 45,
        ),
      ],
    ),
    Workout(
      id: 'workout_004',
      name: 'Morning Flexibility',
      description: 'A gentle stretching routine to improve flexibility and support comfortable everyday movement.',
      category: WorkoutCategory.flexibility,
      durationMinutes: 10,
      difficulty: WorkoutDifficulty.beginner,
      equipment: ['Yoga mat'],
      exercises: [
        WorkoutExercise(
          id: 'exercise_013',
          name: 'Cat-Cow Stretch',
          description: 'Start on your hands and knees. Gently round your back upwards, then slowly lower your abdomen and lift your chest.',
          sets: 2,
          durationSeconds: 45,
          restSeconds: 20,
        ),
        WorkoutExercise(
          id: 'exercise_014',
          name: "Child's Pose",
          description: 'Kneel on your mat, sit back towards your heels and gently extend your arms forward while relaxing your upper body.',
          sets: 2,
          durationSeconds: 45,
          restSeconds: 20,
        ),
        WorkoutExercise(
          id: 'exercise_015',
          name: 'Standing Hamstring Stretch',
          description: 'Place one heel slightly forward, keep your back straight and gently hinge at your hips. Alternate sides.',
          sets: 2,
          durationSeconds: 30,
          restSeconds: 20,
        ),
        WorkoutExercise(
          id: 'exercise_016',
          name: 'Standing Side Stretch',
          description: 'Stand upright, raise one arm overhead and gently lean to the opposite side. Alternate sides.',
          sets: 2,
          durationSeconds: 30,
          restSeconds: 20,
        ),
      ],
    ),
  ];
  //return the predefined workouts
  Future<List<Workout>> getWorkouts() async {
    return List<Workout>.unmodifiable(_workouts);
  }

  // Load custom workouts and synchronise pending changes
  Future<List<Workout>> getCustomWorkouts() async {
    debugPrint('WORKOUT SYNC: getCustomWorkouts() called');
    try {
      final syncSucceeded = await _synchronizePendingChanges();
      if (!syncSucceeded) {
        final savedWorkouts = await _localDatabase.getCustomWorkouts();
        if (savedWorkouts.isNotEmpty) {
          return savedWorkouts;
        }
        throw Exception('No saved custom workouts are available offline.');
      }
      final onlineWorkouts = await _apiService.getWorkouts();
      _isOnline = true;
      _syncErrorMessage = null;
      await _localDatabase.cacheServerWorkouts(onlineWorkouts);
      return await _localDatabase.getCustomWorkouts();
    } catch (error) {
      if (_isConnectionError(error)) {
        _isOnline = false;
        _syncErrorMessage = null;
      } else {
        _syncErrorMessage = error.toString().replaceFirst('Exception: ', '');
      }
      final savedWorkouts = await _localDatabase.getCustomWorkouts();
      if (savedWorkouts.isNotEmpty) {
        return savedWorkouts;
      }
      rethrow;
    }
  }

  // Create custom workout
  Future<Workout> createCustomWorkout(Workout workout) async {
    try {
      final createdWorkout = await _apiService.createWorkout(workout);

      await _localDatabase.saveWorkout(createdWorkout, syncStatus: 'synced');

      _isOnline = true;
      _syncErrorMessage = null;

      return createdWorkout;
    } catch (error) {
      if (!_isConnectionError(error)) {
        rethrow;
      }
      // Backend is unavailable. Save the workout locally
      _isOnline = false;
      _syncErrorMessage = null;

      await _localDatabase.saveWorkout(workout, syncStatus: 'create');

      return workout;
    }
  }

  // Update custom workout
  // Update existing custom workout
  Future<Workout> updateCustomWorkout(String id, Workout workout) async {
    try {
      final updatedWorkout = await _apiService.updateWorkout(id, workout);

      await _localDatabase.saveWorkout(updatedWorkout, syncStatus: 'synced');

      _isOnline = true;
      _syncErrorMessage = null;

      return updatedWorkout;
    } catch (error) {
      if (!_isConnectionError(error)) {
        rethrow;
      }

      // Keep the updated workout locally until synchronisation.
      _isOnline = false;
      _syncErrorMessage = null;

      await _localDatabase.saveWorkout(workout, syncStatus: 'update');

      return workout;
    }
  }

  // Delete custom workout
  // Delete existing custom workout
  Future<void> deleteCustomWorkout(String id) async {
    try {
      await _apiService.deleteWorkout(id);

      await _localDatabase.markWorkoutForDeletion(id);
      await _localDatabase.removeSyncedDeletion(id);

      _isOnline = true;
      _syncErrorMessage = null;
    } catch (error) {
      if (!_isConnectionError(error)) {
        rethrow;
      }

      // Keep the deletion pending until the backend is available.
      _isOnline = false;
      _syncErrorMessage = null;

      await _localDatabase.markWorkoutForDeletion(id);
    }
  }

  //find custom workout, using SQLite when offline
  Future<Workout> getCustomWorkoutById(String id) async {
    try {
      final workout = await _apiService.getWorkoutById(id);
      await _localDatabase.saveWorkout(workout, syncStatus: 'synced');
      return workout;
    } catch (error) {
      if (!_isConnectionError(error)) {
        rethrow;
      }
      final savedWorkouts = await _localDatabase.getCustomWorkouts();
      for (final workout in savedWorkouts) {
        if (workout.id == id) {
          return workout;
        }
      }
      throw Exception('This workout is not saved on this device.');
    }
  }

  // Synchronise locally created, edited and deleted workouts
  Future<bool> _synchronizePendingChanges() async {
    final pendingChanges = await _localDatabase.getPendingChanges();
    debugPrint('WORKOUT SYNC: ${pendingChanges.length} pending changes found.');
    for (final change in pendingChanges) {
      try {
        switch (change.action) {
          case 'create':
            final createdWorkout = await _apiService.createWorkout(
              change.workout,
            );
            await _localDatabase.markWorkoutAsSynced(
              change.workout.id,
              createdWorkout,
            );
            break;
          case 'update':
            final updatedWorkout = await _apiService.updateWorkout(
              change.workout.id,
              change.workout,
            );
            await _localDatabase.markWorkoutAsSynced(
              change.workout.id,
              updatedWorkout,
            );
            break;
          case 'delete':
            await _apiService.deleteWorkout(change.workout.id);
            await _localDatabase.removeSyncedDeletion(change.workout.id);
            break;

          default:
            break;
        }
        debugPrint(
          'WORKOUT SYNC: ${change.action} completed for '
          '"${change.workout.name}".',
        );
      } catch (error, stackTrace) {
        debugPrint(
          'WORKOUT SYNC FAILED: ${change.action} - '
          '${change.workout.name}',
        );
        debugPrint('Error: $error');
        debugPrintStack(stackTrace: stackTrace);
        if (_isConnectionError(error)) {
          _isOnline = false;
          _syncErrorMessage = null;
        } else {
          _isOnline = true;
          _syncErrorMessage = error.toString().replaceFirst('Exception: ', '');
        }
        return false;
      }
    }
    _syncErrorMessage = null;
    return true;
  }

  //Identify temporary connection, server errors
  bool _isConnectionError(Object error) {
    final message = error.toString().toLowerCase();

    return message.contains('cannot connect to the server') ||
        message.contains('request timed out') ||
        message.contains('socketexception') ||
        message.contains('failed host lookup') ||
        message.contains('connection refused') ||
        message.contains('connection reset') ||
        message.contains('network is unreachable');
  }
}
