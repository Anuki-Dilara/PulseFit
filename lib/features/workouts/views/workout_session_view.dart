import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../app/theme/colors.dart';
import '../models/workout.dart';
import '../models/workout_exercise.dart';
import '../models/workout_session_record.dart';
import '../repositories/workout_history_repository.dart';
import '../viewModel/workout_history_sync_view_model.dart';

import 'package:provider/provider.dart';

class WorkoutSessionView extends StatefulWidget {
  final Workout workout;
  const WorkoutSessionView({super.key, required this.workout});
  @override
  State<WorkoutSessionView> createState() => _WorkoutSessionViewState();
}

class _WorkoutSessionViewState extends State<WorkoutSessionView> {
  int _currentExerciseIndex = 0;
  int _currentSet = 1;
  int? _remainingSeconds;
  bool _isPaused = false;
  bool _isResting = false;
  bool _isExerciseCompleted = false;
  bool _isCompleted = false;
  late final DateTime _sessionStartedAt;
  bool _isSavingHistory = false;
  bool _hasSavedSession = false;
  String? _historySaveError;
  Timer? _countdownTimer;
  @override
  void initState() {
    super.initState();
    _sessionStartedAt = DateTime.now();
    if (widget.workout.exercises.isNotEmpty) {
      final firstExercise = widget.workout.exercises.first;
      _remainingSeconds = firstExercise.durationSeconds;
      if (_remainingSeconds != null) {
        _startCountdown();
      }
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  //save the completed workout to local history exactly once
  Future<void> _saveCompletedSession() async {
    if (_hasSavedSession || _isSavingHistory) {
      return;
    }
    setState(() {
      _isSavingHistory = true;
      _historySaveError = null;
    });
    try {
      final completedAt = DateTime.now();
      final session = WorkoutSessionRecord(
        sessionUid: WorkoutSessionRecord.generateSessionUid(),
        workoutId: widget.workout.id,
        workoutName: widget.workout.name,
        category: widget.workout.category,
        difficulty: widget.workout.difficulty,
        completedAt: completedAt,
        durationSeconds: completedAt.difference(_sessionStartedAt).inSeconds,
        completedExerciseCount: widget.workout.exercises.length,
        totalExerciseCount: widget.workout.exercises.length,
      );
      await context.read<WorkoutHistoryRepository>().saveCompletedSession(
        session,
      );
      if (!mounted) return;
      await context.read<WorkoutHistorySyncViewModel>().refreshAfterLocalSave();
      if (!mounted) return;
      if (!mounted) return;
      setState(() {
        _hasSavedSession = true;
        _isSavingHistory = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _historySaveError = error.toString().replaceFirst('Exception: ', '');
        _isSavingHistory = false;
      });
    }
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final remaining = _remainingSeconds ?? 0;
      if (remaining <= 1) {
        timer.cancel();
        _countdownTimer = null;
        if (_isResting) {
          _startNextSet();
        } else {
          _completeCurrentSet();
        }
        return;
      }
      setState(() {
        _remainingSeconds = remaining - 1;
      });
    });
  }

  void _pauseCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    setState(() {
      _isPaused = true;
    });
  }

  void _resumeCountdown() {
    if (_remainingSeconds == null || _remainingSeconds! <= 0) {
      return;
    }
    setState(() {
      _isPaused = false;
    });
    _startCountdown();
  }

  void _completeCurrentSet() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    final exercise = widget.workout.exercises[_currentExerciseIndex];
    if (_currentSet >= exercise.sets) {
      _markExerciseCompleted();
      return;
    }
    if (exercise.restSeconds > 0) {
      setState(() {
        _isResting = true;
        _isPaused = false;
        _remainingSeconds = exercise.restSeconds;
      });
      _startCountdown();
    } else {
      _startNextSet();
    }
  }

  void _startNextSet() {
    setState(() {
      _currentSet++;
      _isResting = false;
      _isPaused = false;
      _remainingSeconds =
          widget.workout.exercises[_currentExerciseIndex].durationSeconds;
    });
    if (_remainingSeconds != null) {
      _startCountdown();
    }
  }

  void _markExerciseCompleted() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    setState(() {
      _isExerciseCompleted = true;
      _isResting = false;
      _isPaused = false;
      _remainingSeconds = null;
    });
  }

  void _resetCurrentExercise() {
    _currentSet = 1;
    _isPaused = false;
    _isResting = false;
    _isExerciseCompleted = false;
    _remainingSeconds =
        widget.workout.exercises[_currentExerciseIndex].durationSeconds;
  }

  void _moveToNextExercise() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    if (_currentExerciseIndex >= widget.workout.exercises.length - 1) {
      setState(() {
        _isCompleted = true;
      });

      unawaited(_saveCompletedSession());
      return;
    }
    setState(() {
      _currentExerciseIndex++;
      _resetCurrentExercise();
    });
    if (_remainingSeconds != null) {
      _startCountdown();
    }
  }

  void _moveToPreviousExercise() {
    if (_currentExerciseIndex <= 0) {
      return;
    }
    _countdownTimer?.cancel();
    _countdownTimer = null;
    setState(() {
      _currentExerciseIndex--;
      _resetCurrentExercise();
    });
    if (_remainingSeconds != null) {
      _startCountdown();
    }
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${remainingSeconds.toString().padLeft(2, '0')}';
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
        ? '${exercise.sets} sets x ${exercise.repetitions} reps'
        : '${exercise.sets} sets x ${exercise.durationSeconds} seconds';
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
        _buildExerciseCard(exercise),
        const SizedBox(height: 24),
        _buildSessionInformation(Icons.repeat, 'Exercise Target', target),
        const SizedBox(height: 12),
        _buildSessionInformation(
          Icons.format_list_numbered,
          'Current Set',
          'Set $_currentSet of ${exercise.sets}',
        ),
        const SizedBox(height: 12),
        _buildSessionInformation(
          Icons.timer_outlined,
          'Rest Period',
          exercise.restLabel,
        ),
        if (_isResting ||
            (exercise.durationSeconds != null && !_isExerciseCompleted)) ...[
          const SizedBox(height: 24),
          _buildTimerCard(),
        ],
        if (_isExerciseCompleted) ...[
          const SizedBox(height: 24),
          _buildExerciseCompletedMessage(),
        ],
        const SizedBox(height: 32),
        _buildSessionButtons(),
      ],
    );
  }

  Widget _buildExerciseCard(WorkoutExercise exercise) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: PulseFitColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.fitness_center, color: Color(0xFF8DE8C9), size: 40),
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
    );
  }

  Widget _buildTimerCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _isResting
            ? PulseFitColors.progressBackground
            : PulseFitColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _isResting
              ? PulseFitColors.secondary.withValues(alpha: 0.35)
              : PulseFitColors.border,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _isResting
                    ? Icons.self_improvement_rounded
                    : Icons.timer_outlined,
                color: PulseFitColors.secondary,
                size: 21,
              ),
              const SizedBox(width: 8),
              Text(
                _isResting ? 'REST & RECOVER' : 'EXERCISE COUNTDOWN',
                style: const TextStyle(
                  color: PulseFitColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _formatTime(_remainingSeconds ?? 0),
            style: TextStyle(
              color: _isResting
                  ? PulseFitColors.primary
                  : PulseFitColors.secondary,
              fontSize: 44,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _isPaused
                ? 'Timer paused'
                : _isResting
                ? 'Take a moment to recover'
                : 'Keep moving at a steady pace',
            style: const TextStyle(
              color: PulseFitColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseCompletedMessage() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PulseFitColors.secondary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        children: [
          Icon(Icons.check_circle, color: PulseFitColors.secondary),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Exercise completed! You can continue to the next exercise.',
              style: TextStyle(
                color: PulseFitColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionButtons() {
    final exercise = widget.workout.exercises[_currentExerciseIndex];
    Widget primaryButton;
    if (_isExerciseCompleted) {
      final isLastExercise =
          _currentExerciseIndex == widget.workout.exercises.length - 1;
      primaryButton = FilledButton.icon(
        onPressed: _moveToNextExercise,
        icon: Icon(isLastExercise ? Icons.check : Icons.arrow_forward),
        label: Text(isLastExercise ? 'Complete Workout' : 'Next Exercise'),
      );
    } else if (_isResting || exercise.durationSeconds != null) {
      primaryButton = FilledButton.icon(
        onPressed: _isPaused ? _resumeCountdown : _pauseCountdown,
        icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause),
        label: Text(_isPaused ? 'Resume' : 'Pause'),
      );
    } else {
      primaryButton = FilledButton.icon(
        onPressed: _completeCurrentSet,
        icon: const Icon(Icons.check),
        label: const Text('Complete Set'),
      );
    }
    return Row(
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
        Expanded(child: primaryButton),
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

            if (_isSavingHistory) ...[
              const CircularProgressIndicator(),
              const SizedBox(height: 12),
              const Text('Saving workout history...'),
            ] else if (_hasSavedSession) ...[
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, color: PulseFitColors.secondary),
                  SizedBox(width: 8),
                  Text(
                    'Session saved to Activity History',
                    style: TextStyle(
                      color: PulseFitColors.secondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ] else if (_historySaveError != null) ...[
              Text(
                'Could not save workout history: $_historySaveError',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _isSavingHistory ? null : _saveCompletedSession,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry Saving'),
              ),
            ],
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isSavingHistory
                    ? null
                    : () => Navigator.of(context).pop(),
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
