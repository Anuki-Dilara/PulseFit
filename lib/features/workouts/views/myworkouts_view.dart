import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'add_workout_view.dart';
import '../../../app/theme/colors.dart';
import '../models/workout.dart';
import '../viewModel/myworkouts_view_model.dart';
import 'workout_details_view.dart';
import 'widgets/workout_sync_status_card.dart';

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
              viewModel.loadWorkouts();
            },
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Workouts',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: viewModel.loadWorkouts,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          children: [
            _buildHeaderCard(viewModel.workouts.length),
            const SizedBox(height: 16),
            // Show synchronisation status when attention is needed.
            if (viewModel.hasCompletedInitialConnectivityCheck &&
                viewModel.hasCompletedInitialLoad &&
                (viewModel.showSyncSuccess ||
                    !viewModel.hasNetworkConnection ||
                    !viewModel.isOnline ||
                    viewModel.pendingSyncCount > 0 ||
                    viewModel.syncErrorMessage != null)) ...[
              WorkoutSyncStatusCard(
                hasNetworkConnection: viewModel.hasNetworkConnection,
                isBackendAvailable: viewModel.isOnline,
                isSyncing: viewModel.isSyncing,
                pendingCount: viewModel.pendingSyncCount,
                errorMessage: viewModel.syncErrorMessage,
                onRetry: viewModel.retrySynchronization,
                showSyncSuccess: viewModel.showSyncSuccess,
              ),
              const SizedBox(height: 28),
            ] else
              const SizedBox(height: 12),
            const SizedBox(height: 12),
            if (viewModel.isLoading && viewModel.workouts.isEmpty)
              _buildLoadingState()
            else if (viewModel.errorMessage != null &&
                viewModel.workouts.isEmpty)
              _buildErrorState(viewModel)
            else if (viewModel.workouts.isEmpty)
              _buildEmptyState()
            else ...[
              _buildSectionHeading(),
              const SizedBox(height: 14),
              ...viewModel.workouts.map(
                (workout) => _buildWorkoutCard(workout),
              ),
            ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: PulseFitColors.secondary,
        foregroundColor: Colors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddWorkoutView()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text(
          'Add Workout',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  // Header
  Widget _buildHeaderCard(int workoutCount) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [PulseFitColors.primary, Color(0xFF285D6A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'YOUR PERSONAL ROUTINES',
                  style: TextStyle(
                    color: Color(0xFF8DE8C9),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Your Workouts,\nYour Way.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    height: 1.3,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '$workoutCount ${workoutCount == 1 ? 'workout' : 'workouts'} created',
                  style: const TextStyle(
                    color: Color(0xFFD5E4E8),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 65,
            height: 65,
            decoration: const BoxDecoration(
              color: Color(0x2624B58A),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.fitness_center_rounded,
              color: Color(0xFF8DE8C9),
              size: 34,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeading() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Created Workouts',
          style: TextStyle(
            color: PulseFitColors.primary,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 5),
        Text(
          'Manage your personal exercise routines.',
          style: TextStyle(color: PulseFitColors.textSecondary, fontSize: 13),
        ),
      ],
    );
  }

  //display one custom workout
  Widget _buildWorkoutCard(Workout workout) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => WorkoutDetailsView(workout: workout),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: PulseFitColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: PulseFitColors.border),
          boxShadow: [
            BoxShadow(
              color: PulseFitColors.primary.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: PulseFitColors.progressBackground,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.fitness_center_rounded,
                    color: PulseFitColors.secondary,
                    size: 25,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    workout.name,
                    style: const TextStyle(
                      color: PulseFitColors.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddWorkoutView(workout: workout),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: PulseFitColors.secondary,
                  ),
                  tooltip: 'Edit Workout',
                ),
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
            const SizedBox(height: 13),
            Text(
              workout.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: PulseFitColors.textSecondary,
                fontSize: 12,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 15),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildInformationTag(
                  Icons.category_outlined,
                  workout.category.label,
                ),
                _buildInformationTag(
                  Icons.timer_outlined,
                  workout.durationLabel,
                ),
                _buildInformationTag(
                  Icons.signal_cellular_alt,
                  workout.difficulty.label,
                ),
                _buildInformationTag(
                  Icons.list_alt,
                  '${workout.exercises.length} exercises',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  //workout card's small information tags
  Widget _buildInformationTag(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: PulseFitColors.background,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: PulseFitColors.secondary),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: PulseFitColors.primary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Padding(
      padding: EdgeInsets.all(35),
      child: Center(
        child: CircularProgressIndicator(color: PulseFitColors.secondary),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: PulseFitColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PulseFitColors.border),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.fitness_center_rounded,
            size: 48,
            color: PulseFitColors.secondary,
          ),
          SizedBox(height: 14),
          Text(
            'No custom workouts yet',
            style: TextStyle(
              color: PulseFitColors.primary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Start creating your own workout routines. Your saved workouts will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: PulseFitColors.textSecondary,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(MyWorkoutsViewModel viewModel) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: PulseFitColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PulseFitColors.border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            color: PulseFitColors.error,
            size: 45,
          ),
          const SizedBox(height: 12),
          const Text(
            'Unable to load workouts',
            style: TextStyle(
              color: PulseFitColors.primary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            viewModel.errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: PulseFitColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: viewModel.loadWorkouts,
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  //delete confirmation show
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
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: PulseFitColors.error,
              ),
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
}
