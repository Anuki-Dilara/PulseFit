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
  });

  final String id;
  final String name;
  final String description;
  final WorkoutCategory category;
  final int durationMinutes;
  final WorkoutDifficulty difficulty;
  final List<String> equipment;

  String get durationLabel => '$durationMinutes min';
}
