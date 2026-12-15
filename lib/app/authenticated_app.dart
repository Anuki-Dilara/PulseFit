import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'navigation/main_navigation.dart';
import 'theme/theme.dart';

import '../features/authentication/viewModel/auth_view_model.dart';

import '../features/workouts/services/workout_api_service.dart';
import '../features/workouts/services/workout_local_database.dart';
import '../features/workouts/repositories/workout_repository.dart';
import '../features/workouts/viewModel/workout_view_model.dart';
import '../features/workouts/viewModel/myworkouts_view_model.dart';

import '../features/activity/repositories/activity_repository.dart';
import '../features/activity/viewModel/activity_view_model.dart';

import '../features/goals/repositories/goal_repository.dart';
import '../features/goals/viewModel/goals_view_model.dart';

import '../features/progress/repositories/progress_repository.dart';
import '../features/progress/viewModel/progress_view_model.dart';

class AuthenticatedApp extends StatelessWidget {
  const AuthenticatedApp({super.key, required this.userId});

  final String userId;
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
        Provider<WorkoutRepository>(
          create: (context) {
            final authViewModel = context.read<AuthViewModel>();
            return WorkoutRepository(
              localDatabase: context.read<WorkoutLocalDatabase>(),
              apiService: WorkoutApiService(
                tokenProvider: () async => authViewModel.token,
              ),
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
              localDatabase: context.read<WorkoutLocalDatabase>(),
            ),
          ),
        ),

        ChangeNotifierProvider<GoalsViewModel>(
          create: (context) => GoalsViewModel(
            GoalRepository(localDatabase: context.read<WorkoutLocalDatabase>()),
          ),
        ),

        ChangeNotifierProvider<ProgressViewModel>(
          create: (context) => ProgressViewModel(
            ProgressRepository(
              localDatabase: context.read<WorkoutLocalDatabase>(),
            ),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'PulseFit',
        debugShowCheckedModeBanner: false,
        theme: PulseFitTheme.lightTheme,
        home: const MainNavigation(),
      ),
    );
  }
}
