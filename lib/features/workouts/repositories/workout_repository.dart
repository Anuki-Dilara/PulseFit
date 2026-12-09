import '../models/workout.dart';
import '../models/workout_exercise.dart';
import '../services/workout_api_service.dart';

class WorkoutRepository {
  WorkoutRepository({WorkoutApiService? apiService})
    : _apiService = apiService ?? WorkoutApiService();

  final WorkoutApiService _apiService;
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
  Future<List<Workout>> getWorkouts() async {
    return List<Workout>.unmodifiable(_workouts);
  }

  Future<List<Workout>> getCustomWorkouts() async {
    return await _apiService.getWorkouts();
  }

  Future<Workout> createCustomWorkout(Workout workout) async {
    return await _apiService.createWorkout(workout);
  }

  Future<Workout> updateCustomWorkout(String id, Workout workout) async {
    return await _apiService.updateWorkout(id, workout);
  }

  Future<void> deleteCustomWorkout(String id) async {
    await _apiService.deleteWorkout(id);
  }

  Future<Workout> getCustomWorkoutById(String id) async {
    return await _apiService.getWorkoutById(id);
  }
}
