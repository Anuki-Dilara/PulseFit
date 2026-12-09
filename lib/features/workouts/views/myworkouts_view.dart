import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'add_workout_view.dart';
import '../../../app/theme/colors.dart';
import '../viewModel/myworkouts_view_model.dart';

class MyWorkoutsView extends StatefulWidget {
  const MyWorkoutsView({super.key});
  @override
  State<MyWorkoutsView> createState() => _MyWorkoutsViewState();
}

class _MyWorkoutsViewState extends State<MyWorkoutsView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<MyWorkoutsViewModel>().loadWorkouts();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<MyWorkoutsViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Workouts'),
        actions: [
          IconButton(
            onPressed: () {
              context.read<MyWorkoutsViewModel>().loadWorkouts();
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildWorkoutList(viewModel),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddWorkoutView()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Workout'),
      ),
    );
  }

  // show confirmation before deleting workout
  Future<void> confirmDeleteWorkout(String id, String name) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Workout'),
          content: Text('Are you sure you want to delete "$name"?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (shouldDelete != true || !mounted) {
      return;
    }
    final viewModel = context.read<MyWorkoutsViewModel>();
    final success = await viewModel.deleteWorkout(id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? '$name deleted successfully.'
              : viewModel.errorMessage ?? 'Unable to delete workout.',
        ),
      ),
    );
  }

  Widget _buildWorkoutList(MyWorkoutsViewModel viewModel) {
    if (viewModel.isLoading && viewModel.workouts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (viewModel.errorMessage != null && viewModel.workouts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 45,
                color: PulseFitColors.error,
              ),
              const SizedBox(height: 12),
              Text(viewModel.errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 15),
              ElevatedButton(
                onPressed: viewModel.loadWorkouts,
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }
    if (viewModel.workouts.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.fitness_center,
              size: 55,
              color: PulseFitColors.secondary,
            ),
            SizedBox(height: 15),
            Text(
              'No custom workouts yet.',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: PulseFitColors.primary,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Your created workouts will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: PulseFitColors.textSecondary),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: viewModel.loadWorkouts,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: viewModel.workouts.length,
        itemBuilder: (context, index) {
          final workout = viewModel.workouts[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.fitness_center)),

              title: Text(
                workout.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${workout.category.label} • '
                '${workout.durationLabel} • '
                '${workout.difficulty.label}',
              ),

              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Edit workout
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              AddWorkoutView(workout: workout),
                        ),
                      );
                    },
                    icon: const Icon(Icons.edit),
                    tooltip: 'Edit Workout',
                  ),
                  // Delete workout
                  IconButton(
                    onPressed: () {
                      confirmDeleteWorkout(workout.id, workout.name);
                    },
                    icon: const Icon(
                      Icons.delete_outline,
                      color: PulseFitColors.error,
                    ),
                    tooltip: 'Delete Workout',
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
