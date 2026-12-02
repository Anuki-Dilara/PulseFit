class WorkoutExercise {
  const WorkoutExercise({
    required this.id,
    required this.name,
    required this.description,
    required this.sets,
    this.repetitions,
    this.durationSeconds,
    required this.restSeconds,
  }) : assert(
         (repetitions == null) != (durationSeconds == null),
         'Provide either repetitions or durationSeconds.',
       );
  final String id;
  final String name;
  final String description;
  final int sets;
  final int? repetitions;
  final int? durationSeconds;
  final int restSeconds;
  String get targetLabel {
    if (repetitions != null) {
      return '$sets sets × $repetitions reps';
    }
    return '$sets sets × ${durationSeconds}s';
  }

  String get restLabel {
    return restSeconds == 0 ? 'No scheduled rest' : '$restSeconds seconds rest';
  }
}
