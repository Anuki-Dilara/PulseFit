import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';
import '../repositories/workout_repository.dart';

class MyWorkoutsViewModel extends ChangeNotifier {
  MyWorkoutsViewModel(this._repository);
  final WorkoutRepository _repository;
  List<Workout> _workouts = [];
  bool _isLoading = false;
  String? _errorMessage;
  List<Workout> get workouts => _workouts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  // Load custom workouts from the backend
  Future<void> loadWorkouts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _workouts = await _repository.getCustomWorkouts();
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create a new custom workout
  Future<bool> addWorkout(Workout workout) async {
    _errorMessage = null;
    try {
      final newWorkout = await _repository.createCustomWorkout(workout);
      _workouts.insert(0, newWorkout);
      notifyListeners();
      return true;
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  // Update an existing custom workout
  Future<bool> updateWorkout(String id, Workout workout) async {
    _errorMessage = null;
    try {
      final updatedWorkout = await _repository.updateCustomWorkout(id, workout);
      final index = _workouts.indexWhere((item) => item.id == id);
      if (index != -1) {
        _workouts[index] = updatedWorkout;
      }
      notifyListeners();
      return true;
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  // Delete an existing custom workout.
  Future<bool> deleteWorkout(String id) async {
    _errorMessage = null;
    try {
      await _repository.deleteCustomWorkout(id);
      _workouts.removeWhere(
        (workout) => workout.id == id,
      );
      notifyListeners();
      return true;
    } catch (error) {
      _errorMessage = error.toString().replaceFirst(
        'Exception: ',
        '',
      );
      notifyListeners();
      return false;
    }
  }
}
