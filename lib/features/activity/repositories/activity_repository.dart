import '../../workouts/models/workout_session_record.dart';
import '../../workouts/services/workout_local_database.dart';

class ActivityRepository {
  ActivityRepository({required WorkoutLocalDatabase database})
    : _localDatabase = database;

  final WorkoutLocalDatabase _localDatabase;
  Future<List<WorkoutSessionRecord>> getWorkoutHistory() async {
    return _localDatabase.getWorkoutHistory();
  }
}
