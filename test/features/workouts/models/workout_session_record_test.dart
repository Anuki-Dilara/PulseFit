import 'package:flutter_test/flutter_test.dart';
import 'package:pulsefit/features/workouts/models/workout.dart';
import 'package:pulsefit/features/workouts/models/workout_session_record.dart';

void main() {
  group('WorkoutSessionRecord', () {
    final completedDate = DateTime(2026, 12, 12, 10, 30);
    final session = WorkoutSessionRecord(
      sessionUid: 'session_test_001',
      workoutId: 'workout_001',
      workoutName: 'Beginner Full Body',
      category: WorkoutCategory.fullBody,
      difficulty: WorkoutDifficulty.beginner,
      completedAt: completedDate,
      durationSeconds: 125,
      completedExerciseCount: 4,
      totalExerciseCount: 4,
    );
    test('converts session record into a database map', () {
      final map = session.toMap();
      expect(map['session_uid'], 'session_test_001');
      expect(map['workout_id'], 'workout_001');
      expect(map['workout_name'], 'Beginner Full Body');
      expect(map['category'], 'fullBody');
      expect(map['difficulty'], 'beginner');
      expect(map['duration_seconds'], 125);
      expect(map['completed_exercises'], 4);
      expect(map['total_exercises'], 4);
    });
    test('creates session record from a database map', () {
      final restoredSession = WorkoutSessionRecord.fromMap({
        'id': 1,
        ...session.toMap(),
      });
      expect(restoredSession.id, 1);
      expect(restoredSession.workoutId, 'workout_001');
      expect(restoredSession.workoutName, 'Beginner Full Body');
      expect(restoredSession.category, WorkoutCategory.fullBody);
      expect(restoredSession.difficulty, WorkoutDifficulty.beginner);
      expect(restoredSession.completedAt, completedDate);
      expect(restoredSession.durationSeconds, 125);
      expect(restoredSession.completedExerciseCount, 4);
      expect(restoredSession.totalExerciseCount, 4);
    });
    test('formats workout duration correctly', () {
      expect(session.durationLabel, '2 min 5 sec');
      final oneMinuteSession = WorkoutSessionRecord(
        sessionUid: 'session_test_002',
        workoutId: 'workout_002',
        workoutName: 'Cardio Starter',
        category: WorkoutCategory.cardio,
        difficulty: WorkoutDifficulty.beginner,
        completedAt: completedDate,
        durationSeconds: 60,
        completedExerciseCount: 4,
        totalExerciseCount: 4,
      );
      expect(oneMinuteSession.durationLabel, '1 min');
    });
    test('formats durations shorter than one minute', () {
      final shortSession = WorkoutSessionRecord(
        sessionUid: 'session_test_003',
        workoutId: 'workout_003',
        workoutName: 'Morning Flexibility',
        category: WorkoutCategory.flexibility,
        difficulty: WorkoutDifficulty.beginner,
        completedAt: completedDate,
        durationSeconds: 45,
        completedExerciseCount: 4,
        totalExerciseCount: 4,
      );
      expect(shortSession.durationLabel, '45 sec');
    });
  });
}
