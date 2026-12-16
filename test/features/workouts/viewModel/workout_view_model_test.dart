import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pulsefit/features/workouts/models/workout.dart';
import 'package:pulsefit/features/workouts/repositories/workout_repository.dart';
import 'package:pulsefit/features/workouts/services/workout_local_database.dart';
import 'package:pulsefit/features/workouts/viewModel/workout_view_model.dart';

WorkoutRepository createTestWorkoutRepository() {
  return WorkoutRepository(
    localDatabase: WorkoutLocalDatabase.forTesting(
      databasePath: 'workout_view_model_test.db',
    ),
  );
}

class _DelayedWorkoutRepository extends WorkoutRepository {
  _DelayedWorkoutRepository(this.completer)
    : super(
        localDatabase: WorkoutLocalDatabase.forTesting(
          databasePath: 'delayed_workout_view_model_test.db',
        ),
      );
  final Completer<List<Workout>> completer;
  @override
  Future<List<Workout>> getWorkouts() {
    return completer.future;
  }
}

class _FailingWorkoutRepository extends WorkoutRepository {
  _FailingWorkoutRepository()
    : super(
        localDatabase: WorkoutLocalDatabase.forTesting(
          databasePath: 'failing_workout_view_model_test.db',
        ),
      );
  @override
  Future<List<Workout>> getWorkouts() async {
    throw Exception('Test loading error');
  }
}

void main() {
  late WorkoutViewModel viewModel;
  setUp(() {
    viewModel = WorkoutViewModel(createTestWorkoutRepository());
  });
  tearDown(() {
    viewModel.dispose();
  });

  group('WorkoutViewModel', () {
    test('loads all available workouts', () async {
      await viewModel.loadWorkouts();
      expect(viewModel.workoutCount, 4);
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.errorMessage, isNull);
    });

    test('searches workouts by name', () async {
      await viewModel.loadWorkouts();
      viewModel.setSearchQuery('Cardio');
      expect(viewModel.workoutCount, 1);
      expect(viewModel.filteredWorkouts.first.name, 'Cardio Starter');
    });

    test('filters workouts by category', () async {
      await viewModel.loadWorkouts();
      viewModel.selectCategory(WorkoutCategory.strength);
      expect(viewModel.workoutCount, 1);
      expect(
        viewModel.filteredWorkouts.first.category,
        WorkoutCategory.strength,
      );
    });

    test('filters workouts by difficulty', () async {
      await viewModel.loadWorkouts();
      viewModel.selectDifficulty(WorkoutDifficulty.beginner);
      expect(viewModel.workoutCount, 3);
      expect(
        viewModel.filteredWorkouts.every(
          (workout) => workout.difficulty == WorkoutDifficulty.beginner,
        ),
        isTrue,
      );
    });

    test('applies category and difficulty filters together', () async {
      await viewModel.loadWorkouts();
      viewModel.selectCategory(WorkoutCategory.cardio);
      viewModel.selectDifficulty(WorkoutDifficulty.beginner);
      expect(viewModel.workoutCount, 1);
      expect(viewModel.filteredWorkouts.first.name, 'Cardio Starter');
    });

    test('clears the selected filters', () async {
      await viewModel.loadWorkouts();
      viewModel.selectCategory(WorkoutCategory.cardio);
      viewModel.selectDifficulty(WorkoutDifficulty.beginner);
      viewModel.clearFilters();
      expect(viewModel.selectedCategory, isNull);
      expect(viewModel.selectedDifficulty, isNull);
      expect(viewModel.hasActiveFilters, isFalse);
      expect(viewModel.workoutCount, 4);
    });

    test('updates the loading state while fetching workouts', () async {
      final completer = Completer<List<Workout>>();
      final delayedViewModel = WorkoutViewModel(
        _DelayedWorkoutRepository(completer),
      );
      addTearDown(delayedViewModel.dispose);
      final loadingFuture = delayedViewModel.loadWorkouts();
      expect(delayedViewModel.isLoading, isTrue);
      completer.complete(await createTestWorkoutRepository().getWorkouts());
      await loadingFuture;
      expect(delayedViewModel.isLoading, isFalse);
      expect(delayedViewModel.workoutCount, 4);
    });

    test('handles errors when loading workouts fails', () async {
      final failingViewModel = WorkoutViewModel(_FailingWorkoutRepository());
      addTearDown(failingViewModel.dispose);
      await failingViewModel.loadWorkouts();
      expect(failingViewModel.isLoading, isFalse);
      expect(
        failingViewModel.errorMessage,
        'Unable to load workouts. Please try again.',
      );
      expect(failingViewModel.workoutCount, 0);
    });
  });
}
