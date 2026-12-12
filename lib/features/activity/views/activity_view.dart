import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/colors.dart';
import '../viewModel/activity_view_model.dart';
import '../../workouts/models/workout_session_record.dart';

class ActivityView extends StatefulWidget {
  const ActivityView({super.key});
  @override
  State<ActivityView> createState() => _ActivityViewState();
}

class _ActivityViewState extends State<ActivityView> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ActivityViewModel>().loadHistory();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ActivityViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: PulseFitColors.background,
          appBar: AppBar(
            title: const Text(
              'Activity',
              style: TextStyle(
                color: PulseFitColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: PulseFitColors.background,
            elevation: 0,
          ),
          body: RefreshIndicator(
            onRefresh: viewModel.refreshHistory,
            color: PulseFitColors.secondary,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              children: [
                _buildWelcomeSection(),
                const SizedBox(height: 24),
                _buildStatistics(viewModel),
                const SizedBox(height: 28),
                _buildHistoryHeader(viewModel.totalSessions),
                const SizedBox(height: 16),
                if (viewModel.isLoading && viewModel.sessions.isEmpty)
                  const SizedBox(
                    height: 180,
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (viewModel.errorMessage != null &&
                    viewModel.sessions.isEmpty)
                  _buildErrorState(viewModel)
                else if (viewModel.sessions.isEmpty)
                  _buildEmptyState()
                else
                  ...viewModel.sessions.map(_buildHistoryCard),
                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildWelcomeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your Fitness Journey',
          style: TextStyle(
            color: PulseFitColors.primary,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Review your completed workouts and track your activity.',
          style: TextStyle(
            color: PulseFitColors.textSecondary,
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildStatistics(ActivityViewModel viewModel) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.fitness_center_rounded,
            title: 'Completed',
            value: '${viewModel.totalSessions}',
            subtitle: 'Total sessions',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            icon: Icons.timer_outlined,
            title: 'Workout Time',
            value: _formatTotalDuration(viewModel.totalDurationSeconds),
            subtitle: 'Total duration',
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: PulseFitColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PulseFitColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: PulseFitColors.secondary, size: 26),
          const SizedBox(height: 15),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: PulseFitColors.primary,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              color: PulseFitColors.primary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: const TextStyle(
              color: PulseFitColors.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryHeader(int totalSessions) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Recent Workouts',
          style: TextStyle(
            color: PulseFitColors.primary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          '$totalSessions sessions',
          style: const TextStyle(
            color: PulseFitColors.secondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryCard(WorkoutSessionRecord session) {
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PulseFitColors.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: PulseFitColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: PulseFitColors.progressBackground,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.fitness_center_rounded,
                  color: PulseFitColors.secondary,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.workoutName,
                      style: const TextStyle(
                        color: PulseFitColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _formatDate(session.completedAt),
                      style: const TextStyle(
                        color: PulseFitColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.check_circle,
                color: PulseFitColors.secondary,
                size: 21,
              ),
            ],
          ),
          const SizedBox(height: 15),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildInfoTag(Icons.category_outlined, session.category.label),
              _buildInfoTag(
                Icons.signal_cellular_alt,
                session.difficulty.label,
              ),
              _buildInfoTag(Icons.timer_outlined, session.durationLabel),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${session.completedExerciseCount} of '
            '${session.totalExerciseCount} exercises completed',
            style: const TextStyle(
              color: PulseFitColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTag(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: PulseFitColors.progressBackground,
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

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 35),
      decoration: BoxDecoration(
        color: PulseFitColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PulseFitColors.border),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.history_rounded,
            size: 55,
            color: PulseFitColors.secondary,
          ),
          SizedBox(height: 16),
          Text(
            'No Workout History Yet',
            style: TextStyle(
              color: PulseFitColors.primary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Complete your first workout to start tracking '
            'your fitness journey.',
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

  Widget _buildErrorState(ActivityViewModel viewModel) {
    return Center(
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 42),
          const SizedBox(height: 12),
          Text(
            viewModel.errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: PulseFitColors.textSecondary),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: viewModel.refreshHistory,
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  String _formatTotalDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    if (minutes > 0) {
      return '${minutes}m';
    }
    return '$seconds sec';
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final localDate = date.toLocal();
    return '${months[localDate.month - 1]} '
        '${localDate.day}, ${localDate.year}';
  }
}
