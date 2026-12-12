import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/colors.dart';
import '../viewModel/progress_view_model.dart';

class ProgressView extends StatefulWidget {
  const ProgressView({super.key});
  @override
  State<ProgressView> createState() => _ProgressViewState();
}

class _ProgressViewState extends State<ProgressView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProgressViewModel>().loadProgress();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProgressViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: PulseFitColors.background,
          appBar: AppBar(
            title: const Text(
              'Progress',
              style: TextStyle(
                color: PulseFitColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: PulseFitColors.background,
            elevation: 0,
          ),
          body: RefreshIndicator(
            onRefresh: viewModel.refreshProgress,
            color: PulseFitColors.secondary,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              children: [
                _buildWelcomeSection(),
                const SizedBox(height: 24),
                if (viewModel.isLoading && viewModel.sessions.isEmpty)
                  const SizedBox(
                    height: 180,
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (viewModel.errorMessage != null &&
                    viewModel.sessions.isEmpty)
                  _buildErrorState(viewModel)
                else ...[
                  _buildOverallStatistics(viewModel),
                  const SizedBox(height: 28),
                  _buildWeeklyActivity(viewModel),
                  const SizedBox(height: 28),
                  _buildMonthlySummary(viewModel),
                  const SizedBox(height: 28),
                  _buildRecentActivity(viewModel),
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
          'Your Fitness Progress',
          style: TextStyle(
            color: PulseFitColors.primary,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Track your workout achievements and see how far '
          'you have progressed.',
          style: TextStyle(
            color: PulseFitColors.textSecondary,
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildOverallStatistics(ProgressViewModel viewModel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Overall Statistics',
          style: TextStyle(
            color: PulseFitColors.primary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: _buildStatisticCard(
                icon: Icons.fitness_center_rounded,
                title: 'Completed',
                value: '${viewModel.totalSessions}',
                subtitle: 'Total workouts',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatisticCard(
                icon: Icons.timer_outlined,
                title: 'Duration',
                value: _formatDuration(viewModel.totalDurationSeconds),
                subtitle: 'Total workout time',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatisticCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: PulseFitColors.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: PulseFitColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: PulseFitColors.secondary, size: 26),
          const SizedBox(height: 14),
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

  Widget _buildWeeklyActivity(ProgressViewModel viewModel) {
    final activities = viewModel.weeklyActivity;

    final maxMinutes = activities.fold<int>(
      0,
      (maximum, day) =>
          day.durationMinutes > maximum ? day.durationMinutes : maximum,
    );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: PulseFitColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PulseFitColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weekly Activity',
            style: TextStyle(
              color: PulseFitColors.primary,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Workout duration for each day of this week.',
            style: TextStyle(color: PulseFitColors.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: activities.map((day) {
              final barHeight = maxMinutes == 0
                  ? 4.0
                  : (day.durationMinutes / maxMinutes * 90)
                        .clamp(4.0, 90.0)
                        .toDouble();

              return Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '${day.durationMinutes}',
                      style: const TextStyle(
                        color: PulseFitColors.textSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 7),
                    SizedBox(
                      height: 95,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          width: 19,
                          height: barHeight,
                          decoration: BoxDecoration(
                            color: day.durationMinutes > 0
                                ? PulseFitColors.secondary
                                : PulseFitColors.border,
                            borderRadius: BorderRadius.circular(7),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      day.day,
                      style: const TextStyle(
                        color: PulseFitColors.textSecondary,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: PulseFitColors.progressBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'This week',
                  style: TextStyle(
                    color: PulseFitColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${viewModel.weeklySessions.length} workouts · '
                  '${_formatDuration(viewModel.weeklyDurationSeconds)}',
                  style: const TextStyle(
                    color: PulseFitColors.secondary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlySummary(ProgressViewModel viewModel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Monthly Summary',
          style: TextStyle(
            color: PulseFitColors.primary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: _buildMonthlyCard(
                'Workouts',
                '${viewModel.monthlySessions.length}',
                Icons.fitness_center,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMonthlyCard(
                'Total Time',
                _formatDuration(viewModel.monthlyDurationSeconds),
                Icons.timer_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMonthlyCard(
                'Average',
                _formatDuration(viewModel.averageMonthlyDurationSeconds),
                Icons.trending_up,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMonthlyCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: PulseFitColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: PulseFitColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: PulseFitColors.secondary, size: 21),
          const SizedBox(height: 12),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: PulseFitColors.primary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              color: PulseFitColors.textSecondary,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivity(ProgressViewModel viewModel) {
    final recentSessions = viewModel.sessions.take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Activity',
          style: TextStyle(
            color: PulseFitColors.primary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        if (recentSessions.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: PulseFitColors.surface,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: PulseFitColors.border),
            ),
            child: const Text(
              'Complete a workout to start building your progress.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: PulseFitColors.textSecondary,
                fontSize: 13,
              ),
            ),
          )
        else
          ...recentSessions.map((session) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: PulseFitColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: PulseFitColors.border),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: PulseFitColors.secondary,
                    size: 23,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.workoutName,
                          style: const TextStyle(
                            color: PulseFitColors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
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
                  Text(
                    session.durationLabel,
                    style: const TextStyle(
                      color: PulseFitColors.secondary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  Widget _buildErrorState(ProgressViewModel viewModel) {
    return Column(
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
          onPressed: viewModel.refreshProgress,
          icon: const Icon(Icons.refresh),
          label: const Text('Try Again'),
        ),
      ],
    );
  }

  String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    if (minutes > 0) {
      return '${minutes}m';
    }
    return '${seconds}s';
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
