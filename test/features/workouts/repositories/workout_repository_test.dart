import 'package:flutter_test/flutter_test.dart';
import 'package:pulsefit/features/workouts/models/workout.dart';
import 'package:pulsefit/features/workouts/repositories/workout_repository.dart';
import 'package:pulsefit/features/workouts/services/workout_local_database.dart';

void main() {
  final workoutRepository = WorkoutRepository(
    localDatabase: WorkoutLocalDatabase.forTesting(
      databasePath: 'workout_repository_test.db',
    ),
  );
  group('WorkoutRepository', () {
    test('returns all available workouts', () async {
      final workouts = await workoutRepository.getWorkouts();
      expect(workouts.length, 4);
    });
    test('returns workout details correctly', () async {
      final workouts = await workoutRepository.getWorkouts();
      final firstWorkout = workouts.first;
      expect(firstWorkout.id, 'workout_001');
      expect(firstWorkout.name, 'Beginner Full Body');
      expect(firstWorkout.category, WorkoutCategory.fullBody);
      expect(firstWorkout.durationMinutes, 15);
      expect(firstWorkout.difficulty, WorkoutDifficulty.beginner);
    });
    test('does not allow modification of the returned workout list', () async {
      final workouts = await workoutRepository.getWorkouts();
      expect(() => workouts.clear(), throwsUnsupportedError);
    });
    test('returns exercises for Beginner Full Body', () async {
      final workouts = await workoutRepository.getWorkouts();

      final beginnerWorkout = workouts.firstWhere(
        (workout) => workout.id == 'workout_001',
      );
      expect(beginnerWorkout.exercises.length, 4);
      expect(
        beginnerWorkout.exercises.map((exercise) => exercise.name).toList(),
        ['Bodyweight Squats', 'Wall Push-ups', 'Glute Bridges', 'Bird-Dog'],
      );
      expect(beginnerWorkout.exercises.first.sets, 2);
      expect(beginnerWorkout.exercises.first.repetitions, 10);
      expect(beginnerWorkout.exercises.first.restSeconds, 30);
    });
    test('returns exercises for Cardio Starter', () async {
      final workouts = await workoutRepository.getWorkouts();
      final cardioWorkout = workouts.firstWhere(
        (workout) => workout.id == 'workout_002',
      );
      expect(cardioWorkout.exercises.length, 4);
      expect(cardioWorkout.category, WorkoutCategory.cardio);
      expect(
        cardioWorkout.exercises.map((exercise) => exercise.name).toList(),
        [
          'March in Place',
          'Step Touch',
          'Standing Knee Raises',
          'Low-Impact Jacks',
        ],
      );
      expect(cardioWorkout.exercises.first.sets, 2);
      expect(cardioWorkout.exercises.first.durationSeconds, 60);
      expect(cardioWorkout.exercises.first.repetitions, isNull);
      expect(cardioWorkout.exercises.first.restSeconds, 30);
    });
    test('returns exercises for Upper Body Strength', () async {
      final workouts = await workoutRepository.getWorkouts();

      final strengthWorkout = workouts.firstWhere(
        (workout) => workout.id == 'workout_003',
      );
      expect(strengthWorkout.exercises.length, 4);
      expect(strengthWorkout.category, WorkoutCategory.strength);
      expect(
        strengthWorkout.exercises.map((exercise) => exercise.name).toList(),
        [
          'Dumbbell Bicep Curls',
          'Dumbbell Shoulder Press',
          'Bent-Over Dumbbell Rows',
          'Dumbbell Floor Press',
        ],
      );
      expect(strengthWorkout.exercises.first.sets, 2);
      expect(strengthWorkout.exercises.first.repetitions, 10);
      expect(strengthWorkout.exercises.first.durationSeconds, isNull);
      expect(strengthWorkout.exercises.first.restSeconds, 45);
    });

    test('returns exercises for Morning Flexibility', () async {
      final workouts = await workoutRepository.getWorkouts();
      final flexibilityWorkout = workouts.firstWhere(
        (workout) => workout.id == 'workout_004',
      );
      expect(flexibilityWorkout.exercises.length, 4);
      expect(flexibilityWorkout.category, WorkoutCategory.flexibility);
      expect(
        flexibilityWorkout.exercises.map((exercise) => exercise.name).toList(),
        [
          'Cat-Cow Stretch',
          "Child's Pose",
          'Standing Hamstring Stretch',
          'Standing Side Stretch',
        ],
      );
      expect(flexibilityWorkout.exercises.first.sets, 2);
      expect(flexibilityWorkout.exercises.first.durationSeconds, 45);
      expect(flexibilityWorkout.exercises.first.repetitions, isNull);
      expect(flexibilityWorkout.exercises.first.restSeconds, 20);
    });
  });
}
