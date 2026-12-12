import 'package:material_ui/material_ui.dart';

import 'workout_session_view.dart';
import '../../../app/theme/colors.dart';
import '../models/workout.dart';

class WorkoutDetailsView extends StatelessWidget {
  final Workout workout;
  const WorkoutDetailsView({super.key, required this.workout});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Workout Details')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildWorkoutBanner(),
          const SizedBox(height: 24),
          _buildWorkoutInformation(),
          const SizedBox(height: 24),
          _buildDescription(),
          _buildEquipmentSection(),
          const SizedBox(height: 24),
          _buildExercisesSection(),
          if (workout.exercises.isNotEmpty) ...[
            const SizedBox(height: 24),
            _buildStartWorkoutButton(context),
          ],
        ],
      ),
    );
  }

  Widget _buildWorkoutBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [PulseFitColors.primary, Color(0xFF285D6A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Stack(
        children: [
          const Positioned(
            right: 0,
            top: 0,
            child: Icon(
              Icons.fitness_center_rounded,
              color: Color(0x268DE8C9),
              size: 95,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0x2624B58A),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'WORKOUT OVERVIEW',
                  style: TextStyle(
                    color: Color(0xFF8DE8C9),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                workout.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Icons.category_outlined,
                    color: Color(0xFF8DE8C9),
                    size: 17,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    workout.category.label,
                    style: const TextStyle(
                      color: Color(0xFF8DE8C9),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWorkoutInformation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Workout Information',
          style: TextStyle(
            color: PulseFitColors.primary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _buildInformationCard(
                icon: Icons.timer_outlined,
                label: 'Duration',
                value: workout.durationLabel,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildInformationCard(
                icon: Icons.signal_cellular_alt,
                label: 'Difficulty',
                value: workout.difficulty.label,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInformationCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PulseFitColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: PulseFitColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: PulseFitColors.secondary, size: 25),
          const SizedBox(height: 12),
          Text(
            label,
            style: const TextStyle(
              color: PulseFitColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: PulseFitColors.primary,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescription() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'About This Workout',
          style: TextStyle(
            color: PulseFitColors.primary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: PulseFitColors.surface,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: PulseFitColors.border),
          ),
          child: Text(
            workout.description,
            style: const TextStyle(
              color: PulseFitColors.textSecondary,
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEquipmentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Required Equipment',
          style: TextStyle(
            color: PulseFitColors.primary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: PulseFitColors.surface,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: PulseFitColors.border),
          ),
          child: workout.equipment.isEmpty
              ? const Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      color: PulseFitColors.secondary,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'No equipment required.',
                        style: TextStyle(
                          color: PulseFitColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                )
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: workout.equipment.map((item) {
                    return Chip(
                      avatar: const Icon(Icons.fitness_center, size: 16),
                      label: Text(item),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildExercisesSection() {
    if (workout.exercises.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Exercises (${workout.exercises.length})',
          style: const TextStyle(
            color: PulseFitColors.primary,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Follow each exercise to complete your workout.',
          style: TextStyle(color: PulseFitColors.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 16),
        ...workout.exercises.asMap().entries.map((entry) {
          final index = entry.key;
          final exercise = entry.value;
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(17),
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
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: PulseFitColors.progressBackground,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        (index + 1).toString().padLeft(2, '0'),
                        style: const TextStyle(
                          color: PulseFitColors.secondary,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'EXERCISE ${index + 1}',
                            style: const TextStyle(
                              color: PulseFitColors.secondary,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            exercise.name,
                            style: const TextStyle(
                              color: PulseFitColors.primary,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Text(
                  exercise.description,
                  style: const TextStyle(
                    color: PulseFitColors.textSecondary,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 15),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildExerciseTag(Icons.repeat, exercise.targetLabel),
                    _buildExerciseTag(Icons.timer_outlined, exercise.restLabel),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildExerciseTag(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: PulseFitColors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: PulseFitColors.secondary),
          const SizedBox(width: 7),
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

  Widget _buildStartWorkoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: PulseFitColors.secondary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 17),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => WorkoutSessionView(workout: workout),
            ),
          );
        },
        icon: const Icon(Icons.play_arrow_rounded, size: 24),
        label: const Text(
          'Start Workout',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
