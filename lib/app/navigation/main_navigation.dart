import 'package:material_ui/material_ui.dart';

import '../../features/dashboard/views/dashboard_view.dart';
import '../../features/workouts/views/workout_library_view.dart';
import '../../features/workouts/views/myworkouts_view.dart';
import '../../features/activity/views/activity_view.dart';
import '../../features/goals/views/goals_view.dart';
import '../../features/progress/views/progress_view.dart';

import 'package:provider/provider.dart';

import '../../features/activity/viewModel/activity_view_model.dart';
import '../../features/goals/viewModel/goals_view_model.dart';
import '../../features/progress/viewModel/progress_view_model.dart';

import 'dart:async';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});
  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;
  void _selectTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
    // Automatically refresh the selected screen.
    switch (index) {
      case 0:
        unawaited(context.read<ActivityViewModel>().refreshHistory());
        break;
      case 2:
        // Activity tab
        unawaited(context.read<ActivityViewModel>().refreshHistory());
        break;
      case 3:
        // Fitness Goals tab
        unawaited(context.read<GoalsViewModel>().refreshGoals());
        break;
      case 4:
        // Progress tab
        unawaited(context.read<ProgressViewModel>().refreshProgress());
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      DashboardView(
        onWorkoutsTap: () => _selectTab(1),
        onGoalsTap: () => _selectTab(3),
        onMyWorkoutsTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const MyWorkoutsView()),
          );
        },
      ),
      const WorkoutLibraryView(),
      const ActivityView(),
      const GoalsView(),
      const ProgressView(),
    ];
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _selectedIndex, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center),
            label: 'Workouts',
          ),
          NavigationDestination(
            icon: Icon(Icons.directions_run_outlined),
            selectedIcon: Icon(Icons.directions_run),
            label: 'Activity',
          ),
          NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            selectedIcon: Icon(Icons.flag),
            label: 'Goals',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Progress',
          ),
        ],
      ),
    );
  }
}
