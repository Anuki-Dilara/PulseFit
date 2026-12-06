import 'package:material_ui/material_ui.dart';

import '../../../app/theme/colors.dart';
import '../models/workout.dart';

class WorkoutSessionView extends StatefulWidget {
  final Workout workout;

  const WorkoutSessionView({super.key, required this.workout});
  @override
  State<WorkoutSessionView> createState() => _WorkoutSessionViewState();
}

class _WorkoutSessionViewState extends State<WorkoutSessionView> {
  int _currentExerciseIndex = 0;
  bool _isCompleted = false;

  void _moveToNextExercise() {
    if (_currentExerciseIndex < widget.workout.exercises.length - 1) {
      setState(() {
        _currentExerciseIndex++;
      });
    } else {
      setState(() {
        _isCompleted = true;
      });
    }
  }

  void _moveToPreviousExercise() {
    if (_currentExerciseIndex > 0) {
      setState(() {
        _currentExerciseIndex--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Workout Session')),
      body: widget.workout.exercises.isEmpty
          ? _buildEmptyState()
          : _isCompleted
          ? _buildCompletionView()
          : _buildExerciseView(),
    );
  }

  Widget _buildExerciseView() {
    final exercises = widget.workout.exercises;
    final exercise = exercises[_currentExerciseIndex];
    final progress = (_currentExerciseIndex + 1) / exercises.length;
    final target = exercise.repetitions != null
        ? '${exercise.sets} sets × ${exercise.repetitions} reps'
        : '${exercise.sets} sets × ${exercise.durationSeconds} seconds';
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          widget.workout.name,
          style: const TextStyle(
            color: PulseFitColors.primary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Workout Progress',
              style: TextStyle(
                color: PulseFitColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${_currentExerciseIndex + 1} of ${exercises.length}',
              style: const TextStyle(
                color: PulseFitColors.secondary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(
          value: progress,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
          backgroundColor: PulseFitColors.border,
          color: PulseFitColors.secondary,
        ),
        const SizedBox(height: 32),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: PulseFitColors.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.fitness_center,
                color: Color(0xFF8DE8C9),
                size: 40,
              ),
              const SizedBox(height: 22),
              Text(
                exercise.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                exercise.description,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _buildSessionInformation(Icons.repeat, 'Exercise Target', target),
        const SizedBox(height: 12),
        _buildSessionInformation(
          Icons.timer_outlined,
          'Rest Period',
          exercise.restLabel,
        ),
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _currentExerciseIndex == 0
                    ? null
                    : _moveToPreviousExercise,
                icon: const Icon(Icons.arrow_back),
                label: const Text('Previous'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: _moveToNextExercise,
                icon: Icon(
                  _currentExerciseIndex == exercises.length - 1
                      ? Icons.check
                      : Icons.arrow_forward,
                ),
                label: Text(
                  _currentExerciseIndex == exercises.length - 1
                      ? 'Complete'
                      : 'Next Exercise',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSessionInformation(IconData icon, String title, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PulseFitColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: PulseFitColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: PulseFitColors.secondary, size: 25),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: PulseFitColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: PulseFitColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.check_circle,
              color: PulseFitColors.secondary,
              size: 80,
            ),
            const SizedBox(height: 24),
            const Text(
              'Workout Completed!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: PulseFitColors.primary,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Well done! You have completed ${widget.workout.name}.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: PulseFitColors.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Back to Workout Details'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Text(
        'No exercises are available for this workout.',
        textAlign: TextAlign.center,
        style: TextStyle(color: PulseFitColors.textSecondary),
      ),
    );
  }
}
