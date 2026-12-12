import 'package:material_ui/material_ui.dart';

import '../../workouts/models/workout_session_record.dart';
import '../repositories/progress_repository.dart';

// Represents one day's workout activity
class WeeklyActivityDay {
  const WeeklyActivityDay({
    required this.day,
    required this.durationMinutes,
    required this.sessionCount,
  });
  final String day;
  final int durationMinutes;
  final int sessionCount;
}

class ProgressViewModel extends ChangeNotifier {
  ProgressViewModel(this._repository);
  final ProgressRepository _repository;
  List<WorkoutSessionRecord> _sessions = [];
  bool _isLoading = false;
  String? _errorMessage;
  List<WorkoutSessionRecord> get sessions => _sessions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get totalSessions => _sessions.length;
  int get totalDurationSeconds {
    return _sessions.fold(
      0,
      (total, session) => total + session.durationSeconds,
    );
  }

  //calculate the beginning of current week
  DateTime get _weekStart {
    final now = DateTime.now();
    return DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
  }

  // Completed workouts during the current week
  List<WorkoutSessionRecord> get weeklySessions {
    final start = _weekStart;
    final end = start.add(const Duration(days: 7));
    return _sessions.where((session) {
      final date = session.completedAt.toLocal();
      return !date.isBefore(start) && date.isBefore(end);
    }).toList();
  }

  // Total workout duration this week
  int get weeklyDurationSeconds {
    return weeklySessions.fold(
      0,
      (total, session) => total + session.durationSeconds,
    );
  }

  // Completed workouts during the current month
  List<WorkoutSessionRecord> get monthlySessions {
    final now = DateTime.now();
    return _sessions.where((session) {
      final date = session.completedAt.toLocal();
      return date.year == now.year && date.month == now.month;
    }).toList();
  }

  // Total workout time this month
  int get monthlyDurationSeconds {
    return monthlySessions.fold(
      0,
      (total, session) => total + session.durationSeconds,
    );
  }

  // Average workout duration this month
  int get averageMonthlyDurationSeconds {
    if (monthlySessions.isEmpty) return 0;
    return monthlyDurationSeconds ~/ monthlySessions.length;
  }

  // Calculate activity for each day of the current week
  List<WeeklyActivityDay> get weeklyActivity {
    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final start = _weekStart;
    return List.generate(7, (index) {
      final day = start.add(Duration(days: index));
      final dailySessions = _sessions.where((session) {
        final date = session.completedAt.toLocal();
        return date.year == day.year &&
            date.month == day.month &&
            date.day == day.day;
      }).toList();
      final totalSeconds = dailySessions.fold<int>(
        0,
        (total, session) => total + session.durationSeconds,
      );
      return WeeklyActivityDay(
        day: dayNames[index],
        durationMinutes: totalSeconds ~/ 60,
        sessionCount: dailySessions.length,
      );
    });
  }

  // Load workout history from SQLite
  Future<void> loadProgress() async {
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

  // Refresh progress information
  Future<void> refreshProgress() async {
    await loadProgress();
  }
}
