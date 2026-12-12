import 'workout.dart';

class WorkoutSessionRecord {
  const WorkoutSessionRecord({
    this.id,
    required this.workoutId,
    required this.workoutName,
    required this.category,
    required this.difficulty,
    required this.completedAt,
    required this.durationSeconds,
    required this.completedExerciseCount,
    required this.totalExerciseCount,
  });
  final int? id;
  final String workoutId;
  final String workoutName;
  final WorkoutCategory category;
  final WorkoutDifficulty difficulty;
  final DateTime completedAt;
  final int durationSeconds;
  final int completedExerciseCount;
  final int totalExerciseCount;

  // Convert a SQLite record into a WorkoutSessionRecord
  factory WorkoutSessionRecord.fromMap(Map<String, dynamic> map) {
    return WorkoutSessionRecord(
      id: map['id'] as int?,
      workoutId: map['workout_id'] as String,
      workoutName: map['workout_name'] as String,
      category: WorkoutCategory.values.firstWhere(
        (item) => item.name == map['category'],
        orElse: () => WorkoutCategory.fullBody,
      ),
      difficulty: WorkoutDifficulty.values.firstWhere(
        (item) => item.name == map['difficulty'],
        orElse: () => WorkoutDifficulty.beginner,
      ),
      completedAt: DateTime.parse(map['completed_at'] as String),
      durationSeconds: (map['duration_seconds'] as num).toInt(),
      completedExerciseCount: (map['completed_exercises'] as num).toInt(),
      totalExerciseCount: (map['total_exercises'] as num).toInt(),
    );
  }
  // Convert the session record into a SQLite db
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'workout_id': workoutId,
      'workout_name': workoutName,
      'category': category.name,
      'difficulty': difficulty.name,
      'completed_at': completedAt.toIso8601String(),
      'duration_seconds': durationSeconds,
      'completed_exercises': completedExerciseCount,
      'total_exercises': totalExerciseCount,
    };
  }

  // Format the actual workout duration for display
  String get durationLabel {
    final minutes = durationSeconds ~/ 60;
    final seconds = durationSeconds % 60;

    if (minutes == 0) {
      return '$seconds sec';
    }

    return seconds == 0 ? '$minutes min' : '$minutes min $seconds sec';
  }
}
