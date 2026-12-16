import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:pulsefit/features/activity/repositories/activity_repository.dart';
import 'package:pulsefit/features/activity/viewModel/activity_view_model.dart';
import 'package:pulsefit/features/activity/views/activity_view.dart';
import 'package:pulsefit/features/workouts/models/workout.dart';
import 'package:pulsefit/features/workouts/models/workout_session_record.dart';
import 'package:pulsefit/features/workouts/services/workout_local_database.dart';

class FakeActivityRepository extends ActivityRepository {
  FakeActivityRepository(this.testSessions)
    : super(
        database: WorkoutLocalDatabase.forTesting(
          databasePath: 'activity_view_test.db',
        ),
      );
  final List<WorkoutSessionRecord> testSessions;
  @override
  Future<List<WorkoutSessionRecord>> getWorkoutHistory() async {
    return testSessions;
  }
}

void main() {
  group('ActivityView', () {
    testWidgets('displays empty state when no sessions exist', (tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider<ActivityViewModel>(
          create: (_) => ActivityViewModel(FakeActivityRepository([])),
          child: const MaterialApp(home: ActivityView()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Your Fitness Journey'), findsOneWidget);
      expect(find.text('No Workout History Yet'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
    });
    testWidgets('displays completed workout history', (tester) async {
      final sessions = [
        WorkoutSessionRecord(
          sessionUid: 'session_test_001',
          workoutId: 'workout_001',
          workoutName: 'Beginner Full Body',
          category: WorkoutCategory.fullBody,
          difficulty: WorkoutDifficulty.beginner,
          completedAt: DateTime(2026, 12, 12, 10, 30),
          durationSeconds: 125,
          completedExerciseCount: 4,
          totalExerciseCount: 4,
        ),
        WorkoutSessionRecord(
          sessionUid: 'activity_test_002',
          workoutId: 'workout_002',
          workoutName: 'Cardio Starter',
          category: WorkoutCategory.cardio,
          difficulty: WorkoutDifficulty.beginner,
          completedAt: DateTime(2026, 12, 11, 9, 30),
          durationSeconds: 60,
          completedExerciseCount: 4,
          totalExerciseCount: 4,
        ),
      ];
      await tester.pumpWidget(
        ChangeNotifierProvider<ActivityViewModel>(
          create: (_) => ActivityViewModel(FakeActivityRepository(sessions)),
          child: const MaterialApp(home: ActivityView()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Beginner Full Body'), findsOneWidget);
      expect(find.text('Cardio Starter'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3m'), findsOneWidget);
      expect(find.text('2 min 5 sec'), findsOneWidget);
      expect(find.text('1 min'), findsOneWidget);
    });
  });
}
