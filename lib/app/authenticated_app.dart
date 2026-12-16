import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../features/authentication/viewModel/auth_view_model.dart';
import '../features/workouts/services/workout_api_service.dart';
import '../features/workouts/services/workout_local_database.dart';
import '../features/workouts/repositories/workout_repository.dart';
import '../features/workouts/repositories/workout_history_repository.dart';
import '../features/workouts/viewModel/workout_view_model.dart';
import '../features/workouts/viewModel/myworkouts_view_model.dart';
import '../features/workouts/viewModel/workout_history_sync_view_model.dart';
import '../features/activity/repositories/activity_repository.dart';
import '../features/activity/viewModel/activity_view_model.dart';
import '../features/goals/repositories/goal_repository.dart';
import '../features/goals/viewModel/goals_view_model.dart';
import '../features/progress/repositories/progress_repository.dart';
import '../features/progress/viewModel/progress_view_model.dart';

class AuthenticatedApp extends StatelessWidget {
  const AuthenticatedApp({
    super.key,
    required this.userId,
    required this.child,
  });
  final String userId;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<WorkoutLocalDatabase>(
          create: (_) => WorkoutLocalDatabase.forAccount(userId: userId),
          dispose: (_, database) {
            unawaited(database.close());
          },
        ),
        Provider<WorkoutApiService>(
          create: (context) {
            final authViewModel = context.read<AuthViewModel>();

            return WorkoutApiService(
              tokenProvider: () async => authViewModel.token,
            );
          },
        ),
        Provider<WorkoutRepository>(
          create: (context) {
            return WorkoutRepository(
              database: context.read<WorkoutLocalDatabase>(),
              apiService: context.read<WorkoutApiService>(),
            );
          },
        ),
        Provider<WorkoutHistoryRepository>(
          create: (context) {
            return WorkoutHistoryRepository(
              database: context.read<WorkoutLocalDatabase>(),
              apiService: context.read<WorkoutApiService>(),
            );
          },
        ),
        ChangeNotifierProvider<WorkoutViewModel>(
          create: (context) =>
              WorkoutViewModel(context.read<WorkoutRepository>()),
        ),
        ChangeNotifierProvider<MyWorkoutsViewModel>(
          create: (context) =>
              MyWorkoutsViewModel(context.read<WorkoutRepository>()),
        ),
        ChangeNotifierProvider<ActivityViewModel>(
          create: (context) => ActivityViewModel(
            ActivityRepository(
              database: context.read<WorkoutLocalDatabase>(),
              historyRepository: context.read<WorkoutHistoryRepository>(),
            ),
          ),
        ),
        ChangeNotifierProvider<GoalsViewModel>(
          create: (context) => GoalsViewModel(
            GoalRepository(
              database: context.read<WorkoutLocalDatabase>(),
              historyRepository: context.read<WorkoutHistoryRepository>(),
            ),
          ),
        ),
        ChangeNotifierProvider<ProgressViewModel>(
          create: (context) => ProgressViewModel(
            ProgressRepository(
              database: context.read<WorkoutLocalDatabase>(),
              historyRepository: context.read<WorkoutHistoryRepository>(),
            ),
          ),
        ),
        ChangeNotifierProvider<WorkoutHistorySyncViewModel>(
          lazy: false,
          create: (context) => WorkoutHistorySyncViewModel(
            repository: context.read<WorkoutHistoryRepository>(),
            apiService: context.read<WorkoutApiService>(),
            activityViewModel: context.read<ActivityViewModel>(),
            goalsViewModel: context.read<GoalsViewModel>(),
            progressViewModel: context.read<ProgressViewModel>(),
          ),
        ),
      ],
      child: child,
    );
  }
}
