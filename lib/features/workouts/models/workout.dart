import 'workout_exercise.dart';

enum WorkoutCategory {
  cardio('Cardio'),
  strength('Strength'),
  flexibility('Flexibility'),
  fullBody('Full Body');

  const WorkoutCategory(this.label);
  final String label;
}

enum WorkoutDifficulty {
  beginner('Beginner'),
  intermediate('Intermediate'),
  advanced('Advanced');

  const WorkoutDifficulty(this.label);
  final String label;
}

class Workout {
  const Workout({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.durationMinutes,
    required this.difficulty,
    required this.equipment,
    this.exercises = const [],
  });
  final String id;
  final String name;
  final String description;
  final WorkoutCategory category;
  final int durationMinutes;
  final WorkoutDifficulty difficulty;
  final List<String> equipment;
  final List<WorkoutExercise> exercises;
  factory Workout.fromJson(Map<String, dynamic> json) {
    return Workout(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: json['name'],
      description: json['description'],
      category: WorkoutCategory.values.firstWhere(
        (item) => item.name == json['category'],
        orElse: () => WorkoutCategory.fullBody,
      ),
      durationMinutes: (json['durationMinutes'] as num).toInt(),
      difficulty: WorkoutDifficulty.values.firstWhere(
        (item) => item.name == json['difficulty'],
        orElse: () => WorkoutDifficulty.beginner,
      ),
      equipment: List<String>.from(json['equipment'] ?? []),
      exercises: (json['exercises'] as List<dynamic>? ?? [])
          .map(
            (item) => WorkoutExercise.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'category': category.name,
      'durationMinutes': durationMinutes,
      'difficulty': difficulty.name,
      'equipment': equipment,
      'exercises': exercises.map((item) => item.toJson()).toList(),
    };
  }

  String get durationLabel => '$durationMinutes min';
}
