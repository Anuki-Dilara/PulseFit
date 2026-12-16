import '../../workouts/models/workout_session_record.dart';
import '../../workouts/repositories/workout_history_repository.dart';
import '../../workouts/services/workout_local_database.dart';

class ActivityRepository {
  ActivityRepository({
    required WorkoutLocalDatabase database,
    this._historyRepository,
  }) : _localDatabase = database;

  final WorkoutLocalDatabase _localDatabase;
  final WorkoutHistoryRepository? _historyRepository;

  Future<List<WorkoutSessionRecord>> getWorkoutHistory() async {
    if (_historyRepository != null) {
      return _historyRepository.getWorkoutHistory();
    }

    return _localDatabase.getWorkoutHistory();
  }
}
