import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app/navigation/main_navigation.dart';
import 'app/theme/theme.dart';
import 'features/workouts/repositories/workout_repository.dart';
import 'features/workouts/viewModel/workout_view_model.dart';
import 'features/workouts/viewModel/myworkouts_view_model.dart';
import 'features/activity/repositories/activity_repository.dart';
import 'features/activity/viewModel/activity_view_model.dart';
import 'features/goals/repositories/goal_repository.dart';
import 'features/goals/viewModel/goals_view_model.dart';
import 'features/progress/repositories/progress_repository.dart';
import 'features/progress/viewModel/progress_view_model.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<WorkoutViewModel>(
          create: (_) => WorkoutViewModel(WorkoutRepository()),
        ),
        ChangeNotifierProvider<MyWorkoutsViewModel>(
          create: (_) => MyWorkoutsViewModel(WorkoutRepository()),
        ),
        ChangeNotifierProvider<ActivityViewModel>(
          create: (_) => ActivityViewModel(ActivityRepository()),
        ),
        ChangeNotifierProvider<GoalsViewModel>(
          create: (_) => GoalsViewModel(GoalRepository()),
        ),
        ChangeNotifierProvider<ProgressViewModel>(
          create: (_) => ProgressViewModel(ProgressRepository()),
        ),
      ],
      child: const PulseFitApp(),
    ),
  );
}

class PulseFitApp extends StatelessWidget {
  const PulseFitApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PulseFit',
      debugShowCheckedModeBanner: false,
      theme: PulseFitTheme.lightTheme,
      home: const MainNavigation(),
    );
  }
}
