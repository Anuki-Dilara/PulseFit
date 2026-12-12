import '../../workouts/models/workout_session_record.dart';
import '../../workouts/services/workout_local_database.dart';

class ActivityRepository {
  ActivityRepository({WorkoutLocalDatabase? localDatabase})
    : _localDatabase = localDatabase ?? WorkoutLocalDatabase.instance;
  final WorkoutLocalDatabase _localDatabase;
  // Retrieve completed workout sessions from SQLite.
  Future<List<WorkoutSessionRecord>> getWorkoutHistory() async {
    return _localDatabase.getWorkoutHistory();
  }
}
