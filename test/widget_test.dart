import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:pulsefit/features/activity/repositories/activity_repository.dart';
import 'package:pulsefit/features/activity/viewModel/activity_view_model.dart';
import 'package:pulsefit/features/workouts/models/workout_session_record.dart';
import 'package:pulsefit/features/workouts/repositories/workout_repository.dart';
import 'package:pulsefit/features/workouts/viewModel/workout_view_model.dart';
import 'package:pulsefit/main.dart';
import 'package:pulsefit/features/goals/repositories/goal_repository.dart';
import 'package:pulsefit/features/goals/viewModel/goals_view_model.dart';
import 'package:pulsefit/features/progress/repositories/progress_repository.dart';
import 'package:pulsefit/features/progress/viewModel/progress_view_model.dart';

// Use a fake repository so widget tests do not require SQLite.
class FakeActivityRepository extends ActivityRepository {
  FakeActivityRepository() : super();

  @override
  Future<List<WorkoutSessionRecord>> getWorkoutHistory() async {
    return [];
  }
}

class FakeGoalRepository extends GoalRepository {
  FakeGoalRepository() : super();

  @override
  Future<List<WorkoutSessionRecord>> getWorkoutHistory() async {
    return [];
  }
}

class FakeProgressRepository extends ProgressRepository {
  FakeProgressRepository() : super();

  @override
  Future<List<WorkoutSessionRecord>> getWorkoutHistory() async {
    return [];
  }
}

void main() {
  testWidgets('PulseFit application displays its name', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<WorkoutViewModel>(
            create: (_) => WorkoutViewModel(WorkoutRepository()),
          ),
          ChangeNotifierProvider<ActivityViewModel>(
            create: (_) => ActivityViewModel(FakeActivityRepository()),
          ),
          ChangeNotifierProvider<GoalsViewModel>(
            create: (_) => GoalsViewModel(FakeGoalRepository()),
          ),
          ChangeNotifierProvider<ProgressViewModel>(
            create: (_) => ProgressViewModel(FakeProgressRepository()),
          ),
        ],
        child: const PulseFitApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('PulseFit'), findsOneWidget);
  });
}
