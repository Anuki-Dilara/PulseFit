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
  factory WorkoutExercise.fromJson(Map<String, dynamic> json) {
    return WorkoutExercise(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: json['name'],
      description: json['description'],
      sets: (json['sets'] as num).toInt(),
      repetitions: json['repetitions'] == null
          ? null
          : (json['repetitions'] as num).toInt(),
      durationSeconds: json['durationSeconds'] == null
          ? null
          : (json['durationSeconds'] as num).toInt(),
      restSeconds: (json['restSeconds'] as num).toInt(),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'sets': sets,
      'repetitions': repetitions,
      'durationSeconds': durationSeconds,
      'restSeconds': restSeconds,
    };
  }
  String get targetLabel {
    if (repetitions != null) {
      return '$sets sets × $repetitions reps';
    }

    return '$sets sets × ${durationSeconds}s';
  }
  String get restLabel {
    return restSeconds == 0
        ? 'No scheduled rest'
        : '$restSeconds seconds rest';
  }
}
