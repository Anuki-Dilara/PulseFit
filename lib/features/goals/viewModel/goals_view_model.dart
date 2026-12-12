import 'package:material_ui/material_ui.dart';

import '../../workouts/models/workout_session_record.dart';
import '../models/fitness_goal.dart';
import '../repositories/goal_repository.dart';

class GoalsViewModel extends ChangeNotifier {
  GoalsViewModel(this._repository);
  final GoalRepository _repository;
  List<FitnessGoal> _goals = [];
  bool _isLoading = false;
  String? _errorMessage;
  List<FitnessGoal> get goals => _goals;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  //load completed sessions and calculate weekly goal progress
  Future<void> loadGoals() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final sessions = await _repository.getWorkoutHistory();
      final now = DateTime.now();
      //Monday is the first day of tracking week.
      final weekStart = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: now.weekday - 1));
      final weekEnd = weekStart.add(const Duration(days: 7));
      //only count workouts completed during the current week
      final weeklySessions = sessions.where((session) {
        final completedAt = session.completedAt.toLocal();

        return !completedAt.isBefore(weekStart) &&
            completedAt.isBefore(weekEnd);
      }).toList();
      //calculate total workout duration
      final totalDurationSeconds = weeklySessions.fold<int>(
        0,
        (total, session) => total + session.durationSeconds,
      );
      final totalDurationMinutes = totalDurationSeconds ~/ 60;
      _goals = [
        FitnessGoal(
          type: FitnessGoalType.weeklyWorkoutCount,
          title: 'Weekly Workout Target',
          description: 'Complete 4 workouts every week.',
          targetValue: 4,
          currentValue: weeklySessions.length,
          unit: 'workouts',
        ),
        FitnessGoal(
          type: FitnessGoalType.weeklyExerciseDuration,
          title: 'Weekly Workout Duration',
          description: 'Accumulate 120 minutes of workout time every week.',
          targetValue: 120,
          currentValue: totalDurationMinutes,
          unit: 'min',
        ),
      ];
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Refresh the latest weekly goal progress.
  Future<void> refreshGoals() async {
    await loadGoals();
  }
}
