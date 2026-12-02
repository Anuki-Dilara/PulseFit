import '../models/workout.dart';
import '../models/workout_exercise.dart';

class WorkoutRepository {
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
      description: 'A simple cardio routine to get your body moving.',
      category: WorkoutCategory.cardio,
      durationMinutes: 20,
      difficulty: WorkoutDifficulty.beginner,
      equipment: [],
    ),
    Workout(
      id: 'workout_003',
      name: 'Upper Body Strength',
      description: 'Exercises designed to train the upper body.',
      category: WorkoutCategory.strength,
      durationMinutes: 25,
      difficulty: WorkoutDifficulty.intermediate,
      equipment: ['Dumbbells'],
    ),
    Workout(
      id: 'workout_004',
      name: 'Morning Flexibility',
      description: 'Gentle stretching exercises for everyday movement.',
      category: WorkoutCategory.flexibility,
      durationMinutes: 10,
      difficulty: WorkoutDifficulty.beginner,
      equipment: ['Yoga mat'],
    ),
  ];
  Future<List<Workout>> getWorkouts() async {
    return List<Workout>.unmodifiable(_workouts);
  }
}
