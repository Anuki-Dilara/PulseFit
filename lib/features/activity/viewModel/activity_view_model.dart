import 'package:material_ui/material_ui.dart';

import '../../workouts/models/workout_session_record.dart';
import '../repositories/activity_repository.dart';

class ActivityViewModel extends ChangeNotifier {
  ActivityViewModel(this._repository);
  final ActivityRepository _repository;
  List<WorkoutSessionRecord> _sessions = [];
  bool _isLoading = false;
  String? _errorMessage;
  List<WorkoutSessionRecord> get sessions => _sessions;
  // Get completed workouts from today.
  List<WorkoutSessionRecord> get todaySessions {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final tomorrow = todayStart.add(const Duration(days: 1));
    final todayWorkouts = _sessions.where((session) {
      final completedAt = session.completedAt.toLocal();

      return !completedAt.isBefore(todayStart) &&
          completedAt.isBefore(tomorrow);
    }).toList();
    todayWorkouts.sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return todayWorkouts;
  }

  // Calculate today's total workout duration
  int get todayDurationSeconds {
    return todaySessions.fold(
      0,
      (total, session) => total + session.durationSeconds,
    );
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  // Total number of completed workout sessions
  int get totalSessions => _sessions.length;
  // Total elapsed workout time
  int get totalDurationSeconds {
    return _sessions.fold(
      0,
      (total, session) => total + session.durationSeconds,
    );
  }

  // Number of workouts completed this week
  int get weeklySessions {
    final now = DateTime.now();
    final weekStart = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    return _sessions.where((session) {
      return !session.completedAt.isBefore(weekStart);
    }).length;
  }

  // Load workout history from SQLite
  Future<void> loadHistory() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _sessions = await _repository.getWorkoutHistory();
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Refresh workout history
  Future<void> refreshHistory() async {
    await loadHistory();
  }
}
