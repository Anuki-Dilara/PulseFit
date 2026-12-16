import 'dart:math';

import 'workout.dart';

class WorkoutSessionRecord {
  const WorkoutSessionRecord({
    this.id,
    required this.sessionUid,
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
  final String sessionUid;
  final String workoutId;
  final String workoutName;
  final WorkoutCategory category;
  final WorkoutDifficulty difficulty;
  final DateTime completedAt;
  final int durationSeconds;
  final int completedExerciseCount;
  final int totalExerciseCount;
  static String generateSessionUid() {
    final random = Random.secure();

    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  factory WorkoutSessionRecord.fromMap(Map<String, dynamic> map) {
    return WorkoutSessionRecord(
      id: map['id'] as int?,
      sessionUid: map['session_uid'] as String,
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
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'session_uid': sessionUid,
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

  Map<String, dynamic> toJson() {
    return {
      'sessionUid': sessionUid,
      'workoutId': workoutId,
      'workoutName': workoutName,
      'category': category.name,
      'difficulty': difficulty.name,
      'completedAt': completedAt.toUtc().toIso8601String(),
      'durationSeconds': durationSeconds,
      'completedExerciseCount': completedExerciseCount,
      'totalExerciseCount': totalExerciseCount,
    };
  }

  factory WorkoutSessionRecord.fromJson(Map<String, dynamic> json) {
    return WorkoutSessionRecord(
      sessionUid: json['sessionUid'] as String,
      workoutId: json['workoutId'] as String,
      workoutName: json['workoutName'] as String,
      category: WorkoutCategory.values.firstWhere(
        (item) => item.name == json['category'],
        orElse: () => WorkoutCategory.fullBody,
      ),
      difficulty: WorkoutDifficulty.values.firstWhere(
        (item) => item.name == json['difficulty'],
        orElse: () => WorkoutDifficulty.beginner,
      ),
      completedAt: DateTime.parse(json['completedAt'].toString()).toLocal(),
      durationSeconds: (json['durationSeconds'] as num).toInt(),
      completedExerciseCount: (json['completedExerciseCount'] as num).toInt(),
      totalExerciseCount: (json['totalExerciseCount'] as num).toInt(),
    );
  }
  String get durationLabel {
    final minutes = durationSeconds ~/ 60;
    final seconds = durationSeconds % 60;

    if (minutes == 0) {
      return '$seconds sec';
    }

    return seconds == 0 ? '$minutes min' : '$minutes min $seconds sec';
  }
}
