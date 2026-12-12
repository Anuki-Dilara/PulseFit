import 'package:material_ui/material_ui.dart';

import '../theme/colors.dart';
import '../../features/dashboard/views/dashboard_view.dart';
import '../../features/workouts/views/workout_library_view.dart';
import '../../features/workouts/views/myworkouts_view.dart';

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
      const _NavigationPlaceholder(
        title: 'Activity',
        description: 'Track your daily fitness activities.',
        icon: Icons.directions_run,
      ),
      const _NavigationPlaceholder(
        title: 'Fitness Goals',
        description: 'Set and monitor your personal fitness goals.',
        icon: Icons.flag_outlined,
      ),
      const _NavigationPlaceholder(
        title: 'Progress',
        description: 'Review your fitness progress and achievements.',
        icon: Icons.bar_chart,
      ),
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

class _NavigationPlaceholder extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  const _NavigationPlaceholder({
    required this.title,
    required this.description,
    required this.icon,
  });
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: PulseFitColors.secondary),
            const SizedBox(height: 20),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: PulseFitColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: PulseFitColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
