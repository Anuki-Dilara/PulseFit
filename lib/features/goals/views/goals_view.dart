
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../app/theme/colors.dart';
import '../models/fitness_goal.dart';
import '../viewModel/goals_view_model.dart';
class GoalsView extends StatefulWidget {
  const GoalsView({super.key});
  @override
  State<GoalsView> createState() => _GoalsViewState();
}
class _GoalsViewState extends State<GoalsView> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<GoalsViewModel>().loadGoals();
      }
    });
  }
  @override
  Widget build(BuildContext context) {
    return Consumer<GoalsViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: PulseFitColors.background,
          appBar: AppBar(
            title: const Text(
              'Fitness Goals',
              style: TextStyle(
                color: PulseFitColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: PulseFitColors.background,
            elevation: 0,
          ),
          body: RefreshIndicator(
            onRefresh: viewModel.refreshGoals,
            color: PulseFitColors.secondary,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              children: [
                _buildWelcomeSection(),
                const SizedBox(height: 24),
                _buildGoalInformation(),
                const SizedBox(height: 24),
                if (viewModel.isLoading && viewModel.goals.isEmpty)
                  const SizedBox(
                    height: 180,
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (viewModel.errorMessage != null &&
                    viewModel.goals.isEmpty)
                  _buildErrorState(viewModel)
                else ...[
                  ...viewModel.goals.map(_buildGoalCard),
                  const SizedBox(height: 16),
                  _buildMotivationCard(),
                ],
                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      },
    );
  }
  Widget _buildWelcomeSection() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Weekly Goals',
          style: TextStyle(
            color: PulseFitColors.primary,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Stay consistent and track your fitness achievements '
          'throughout the week.',
          style: TextStyle(
            color: PulseFitColors.textSecondary,
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }
  Widget _buildGoalInformation() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: PulseFitColors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.flag_rounded,
            color: Color(0xFF8DE8C9),
            size: 32,
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Small Steps, Big Results',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Your weekly targets are automatically tracked '
                  'when you complete workouts.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildGoalCard(FitnessGoal goal) {
    final isWorkoutGoal =
        goal.type == FitnessGoalType.weeklyWorkoutCount;
    final icon = isWorkoutGoal
        ? Icons.fitness_center_rounded
        : Icons.timer_outlined;
    final progressColor = goal.isCompleted
        ? PulseFitColors.secondary
        : PulseFitColors.primary;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: PulseFitColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PulseFitColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: PulseFitColors.progressBackground,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: PulseFitColors.secondary,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  goal.title,
                  style: const TextStyle(
                    color: PulseFitColors.primary,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (goal.isCompleted)
                const Icon(
                  Icons.check_circle,
                  color: PulseFitColors.secondary,
                  size: 22,
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            goal.description,
            style: const TextStyle(
              color: PulseFitColors.textSecondary,
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                goal.progressLabel,
                style: const TextStyle(
                  color: PulseFitColors.primary,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${goal.progressPercentage}%',
                style: TextStyle(
                  color: progressColor,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: goal.progress,
              minHeight: 10,
              backgroundColor: PulseFitColors.progressBackground,
              color: PulseFitColors.secondary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            goal.isCompleted
                ? 'Weekly target achieved! Great work!'
                : '${goal.remainingValue} ${goal.unit} '
                    'remaining to reach your target.',
            style: TextStyle(
              color: goal.isCompleted
                  ? PulseFitColors.secondary
                  : PulseFitColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildMotivationCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PulseFitColors.progressBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.favorite_rounded,
            color: PulseFitColors.secondary,
            size: 23,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Every completed workout brings you '
              'one step closer to your goals. Keep going!',
              style: TextStyle(
                color: PulseFitColors.primary,
                fontSize: 12,
                height: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(GoalsViewModel viewModel) {
    return Column(
      children: [
        const Icon(
          Icons.error_outline,
          color: Colors.red,
          size: 42,
        ),
        const SizedBox(height: 12),
        Text(
          viewModel.errorMessage!,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: PulseFitColors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: viewModel.refreshGoals,
          icon: const Icon(Icons.refresh),
          label: const Text('Try Again'),
        ),
      ],
    );
  }
}
