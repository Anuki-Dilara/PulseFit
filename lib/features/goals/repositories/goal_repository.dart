import '../../workouts/models/workout_session_record.dart';
import '../../workouts/services/workout_local_database.dart';

class GoalRepository {
  GoalRepository({WorkoutLocalDatabase? localDatabase})
    : _localDatabase = localDatabase ?? WorkoutLocalDatabase.instance;
  final WorkoutLocalDatabase _localDatabase;
  //retrieve completed workout sessions for goal calculation
  Future<List<WorkoutSessionRecord>> getWorkoutHistory() async {
    return _localDatabase.getWorkoutHistory();
  }
}
