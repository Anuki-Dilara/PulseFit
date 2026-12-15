import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'workout_details_view.dart';
import '../../../app/theme/colors.dart';
import '../models/workout.dart';
import '../viewModel/workout_view_model.dart';
import 'myworkouts_view.dart';
class WorkoutLibraryView extends StatefulWidget {
  const WorkoutLibraryView({super.key});
  @override
  State<WorkoutLibraryView> createState() => _WorkoutLibraryViewState();
}

class _WorkoutLibraryViewState extends State<WorkoutLibraryView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<WorkoutViewModel>().loadWorkouts();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<WorkoutViewModel>();
    final workouts = viewModel.filteredWorkouts;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildHeading(context),
        const SizedBox(height: 24),
        _buildSearchField(viewModel),
        const SizedBox(height: 24),
        _buildSectionTitle('Workout Categories'),
        const SizedBox(height: 12),
        _buildCategoryFilters(viewModel),
        const SizedBox(height: 24),
        _buildSectionTitle('Difficulty Level'),
        const SizedBox(height: 12),
        _buildDifficultyFilters(viewModel),
        const SizedBox(height: 24),
        _buildWorkoutResults(viewModel, workouts),
      ],
    );
  }

  Widget _buildHeading(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Workout Library',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: PulseFitColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Find workouts that match your fitness goals.',
          style: TextStyle(
            color: PulseFitColors.textSecondary,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 16),
        //navigate to myworkouts
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const MyWorkoutsView(),
                ),
              );
            },
            icon: const Icon(Icons.bookmark_outline),
            label: const Text('My Workouts'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color.fromARGB(255, 23, 77, 28),
              side: const BorderSide(color: PulseFitColors.border),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }
  Widget _buildSearchField(WorkoutViewModel viewModel) {
    return TextField(
      onChanged: viewModel.setSearchQuery,
      decoration: InputDecoration(
        hintText: 'Search workouts...',
        prefixIcon: const Icon(
          Icons.search,
          color: PulseFitColors.textSecondary,
        ),
        filled: true,
        fillColor: PulseFitColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: PulseFitColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: PulseFitColors.secondary),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: PulseFitColors.primary,
        fontSize: 17,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildCategoryFilters(WorkoutViewModel viewModel) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: const Text('All'),
          selected: viewModel.selectedCategory == null,
          onSelected: (_) => viewModel.selectCategory(null),
          selectedColor: PulseFitColors.secondary.withValues(alpha: 0.2),
        ),
        ...WorkoutCategory.values.map((category) {
          return ChoiceChip(
            label: Text(category.label),
            selected: viewModel.selectedCategory == category,
            onSelected: (_) => viewModel.selectCategory(category),
            selectedColor: PulseFitColors.secondary.withValues(alpha: 0.2),
          );
        }),
      ],
    );
  }

  Widget _buildDifficultyFilters(WorkoutViewModel viewModel) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: const Text('All Levels'),
          selected: viewModel.selectedDifficulty == null,
          onSelected: (_) => viewModel.selectDifficulty(null),
          selectedColor: PulseFitColors.secondary.withValues(alpha: 0.2),
        ),
        ...WorkoutDifficulty.values.map((difficulty) {
          return ChoiceChip(
            label: Text(difficulty.label),
            selected: viewModel.selectedDifficulty == difficulty,
            onSelected: (_) => viewModel.selectDifficulty(difficulty),
            selectedColor: PulseFitColors.secondary.withValues(alpha: 0.2),
          );
        }),
      ],
    );
  }

  Widget _buildWorkoutResults(
    WorkoutViewModel viewModel,
    List<Workout> workouts,
  ) {
    if (viewModel.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(
          child: CircularProgressIndicator(color: PulseFitColors.secondary),
        ),
      );
    }
    if (viewModel.errorMessage != null) {
      return _buildErrorState(viewModel);
    }
    if (workouts.isEmpty) {
      return _buildEmptyState(viewModel);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${workouts.length} workouts available',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: PulseFitColors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        ...workouts.map(_buildWorkoutCard),
      ],
    );
  }

  Widget _buildWorkoutCard(Workout workout) {
    return Card(
      color: PulseFitColors.surface,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: const BorderSide(color: PulseFitColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => WorkoutDetailsView(workout: workout),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 43,
                    height: 43,
                    decoration: BoxDecoration(
                      color: PulseFitColors.secondary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.fitness_center,
                      color: PulseFitColors.secondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      workout.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: PulseFitColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                workout.description,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: PulseFitColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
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
                ],
              ),
              const SizedBox(height: 12),
              Text(
                workout.equipment.isEmpty
                    ? 'Equipment: No equipment'
                    : 'Equipment: ${workout.equipment.join(', ')}',
                style: const TextStyle(
                  fontSize: 12,
                  color: PulseFitColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInformationTag(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: PulseFitColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: PulseFitColors.secondary),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: PulseFitColors.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(WorkoutViewModel viewModel) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: PulseFitColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.search_off,
            color: PulseFitColors.textSecondary,
            size: 42,
          ),
          const SizedBox(height: 12),
          const Text(
            'No workouts found',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: PulseFitColors.primary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Try changing your search or filters.',
            textAlign: TextAlign.center,
            style: TextStyle(color: PulseFitColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () {
              viewModel.setSearchQuery('');
              viewModel.clearFilters();
            },
            child: const Text('Clear search and filters'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(WorkoutViewModel viewModel) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: PulseFitColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline,
            color: PulseFitColors.error,
            size: 42,
          ),
          const SizedBox(height: 12),
          Text(
            viewModel.errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: PulseFitColors.textPrimary),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: viewModel.loadWorkouts,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}
