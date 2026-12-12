import 'package:material_ui/material_ui.dart';

import '../../../app/theme/colors.dart';

import 'package:provider/provider.dart';

import '../../activity/viewModel/activity_view_model.dart';
import '../../workouts/models/workout_session_record.dart';

class DashboardView extends StatelessWidget {
  final VoidCallback? onWorkoutsTap;
  final VoidCallback? onGoalsTap;
  final VoidCallback? onMyWorkoutsTap;
  const DashboardView({
    super.key,
    this.onWorkoutsTap,
    this.onGoalsTap,
    this.onMyWorkoutsTap,
  });
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildHeader(),
        const SizedBox(height: 28),
        _buildGreeting(context),
        const SizedBox(height: 22),
        _buildWelcomeCard(),
        const SizedBox(height: 28),
        _buildSectionTitle('Today\'s Activity'),
        const SizedBox(height: 12),
        _buildTodayActivity(),
        const SizedBox(height: 28),
        _buildSectionTitle('Your Fitness Journey'),
        const SizedBox(height: 12),
        _buildFeatureCards(context),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: PulseFitColors.secondary,
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.monitor_heart_rounded,
            color: Colors.white,
            size: 27,
          ),
        ),
        const SizedBox(width: 12),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'PulseFit',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: PulseFitColors.primary,
              ),
            ),
            Text(
              'PERSONAL FITNESS TRACKER',
              style: TextStyle(
                fontSize: 9,
                letterSpacing: 1,
                color: PulseFitColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGreeting(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome to PulseFit!',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: PulseFitColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Ready to make today count?',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: PulseFitColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [PulseFitColors.primary, Color(0xFF28566A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'YOUR FITNESS JOURNEY',
            style: TextStyle(
              color: Color(0xFF8DE8C9),
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Small steps.\nStronger habits.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              height: 1.3,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Build a healthier routine, one workout at a time.',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 18),
          const Align(
            alignment: Alignment.centerRight,
            child: Icon(
              Icons.monitor_heart_outlined,
              color: Color(0xFF8DE8C9),
              size: 55,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: PulseFitColors.primary,
      ),
    );
  }

  Widget _buildActivityEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: PulseFitColors.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: PulseFitColors.border),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.directions_run_outlined,
            size: 38,
            color: PulseFitColors.secondary,
          ),
          SizedBox(height: 12),
          Text(
            'No activity recorded yet',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: PulseFitColors.primary,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Complete your first workout to start tracking your progress.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              height: 1.5,
              color: PulseFitColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // Display actual completed workouts from today's history.
  Widget _buildTodayActivity() {
    return Consumer<ActivityViewModel>(
      builder: (context, viewModel, child) {
        if (viewModel.isLoading && viewModel.sessions.isEmpty) {
          return const SizedBox(
            height: 100,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (viewModel.errorMessage != null && viewModel.sessions.isEmpty) {
          return Text(
            'Unable to load today\'s activity.',
            style: const TextStyle(color: PulseFitColors.textSecondary),
          );
        }

        final todaySessions = viewModel.todaySessions;

        if (todaySessions.isEmpty) {
          return _buildActivityEmptyState();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Today's workout summary.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: PulseFitColors.progressBackground,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.today_rounded,
                    color: PulseFitColors.secondary,
                    size: 27,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${todaySessions.length} '
                          '${todaySessions.length == 1 ? 'workout' : 'workouts'} completed today',
                          style: const TextStyle(
                            color: PulseFitColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Total time: ${_formatActivityDuration(viewModel.todayDurationSeconds)}',
                          style: const TextStyle(
                            color: PulseFitColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Show today's completed workouts.
            ...todaySessions.take(3).map(_buildTodayWorkoutCard),

            if (todaySessions.length > 3)
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(
                  '+ ${todaySessions.length - 3} more completed workouts',
                  style: const TextStyle(
                    color: PulseFitColors.secondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  // Individual completed workout card.
  Widget _buildTodayWorkoutCard(WorkoutSessionRecord session) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PulseFitColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: PulseFitColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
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
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  session.category.label,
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
  }

  // Format workout duration.
  String _formatActivityDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }

    if (minutes > 0) {
      return '$minutes minutes';
    }

    return '$seconds seconds';
  }

  Widget _buildFeatureCards(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildFeatureCard(
                icon: Icons.fitness_center,
                title: 'Workouts',
                description: 'Explore exercise routines',
                onTap: onWorkoutsTap,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildFeatureCard(
                icon: Icons.flag_outlined,
                title: 'Fitness Goals',
                description: 'Set personal targets',
                onTap: onGoalsTap,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildMyWorkoutsCard(),
      ],
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String description,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: PulseFitColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: PulseFitColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 26, color: PulseFitColors.secondary),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: PulseFitColors.primary,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              description,
              style: const TextStyle(
                fontSize: 11,
                height: 1.4,
                color: PulseFitColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMyWorkoutsCard() {
    return InkWell(
      onTap: onMyWorkoutsTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: PulseFitColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: PulseFitColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: PulseFitColors.progressBackground,
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.library_add_check,
                color: PulseFitColors.secondary,
                size: 25,
              ),
            ),
            const SizedBox(width: 13),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'My Workouts',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: PulseFitColors.primary,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Create and manage your own routines',
                    style: TextStyle(
                      fontSize: 11,
                      color: PulseFitColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_rounded,
              color: PulseFitColors.secondary,
            ),
          ],
        ),
      ),
    );
  }
}
