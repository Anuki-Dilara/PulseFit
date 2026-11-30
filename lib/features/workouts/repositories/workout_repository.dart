import '../models/workout.dart';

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
