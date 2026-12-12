import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';
import '../repositories/workout_repository.dart';

class MyWorkoutsViewModel extends ChangeNotifier {
  MyWorkoutsViewModel(this._repository);
  final WorkoutRepository _repository;
  List<Workout> _workouts = [];
  bool _isLoading = false;
  bool _isSyncing = false;
  bool _isOnline = false;
  int _pendingSyncCount = 0;
  String? _errorMessage;
  String? _syncErrorMessage;
  List<Workout> get workouts => _workouts;
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;
  bool get isOnline => _isOnline;
  int get pendingSyncCount => _pendingSyncCount;
  String? get errorMessage => _errorMessage;
  String? get syncErrorMessage => _syncErrorMessage;

  // refresh synchronisation info from repo
  Future<void> _refreshSyncInfo() async {
    final syncInfo = await _repository.getSyncInfo();
    _isOnline = syncInfo.isOnline;
    _pendingSyncCount = syncInfo.pendingCount;
    _syncErrorMessage = syncInfo.errorMessage;
  }

  //load custom workouts and check synchronisation status
  Future<void> loadWorkouts() async {
    _isLoading = true;
    _isSyncing = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _workouts = await _repository.getCustomWorkouts();
      await _refreshSyncInfo();
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
      try {
        await _refreshSyncInfo();
      } catch (_) {
        // Keep the existing status if local status fail
      }
    } finally {
      _isLoading = false;
      _isSyncing = false;
      notifyListeners();
    }
  }

  // Retry pending synchronisation and refresh workout list
  Future<void> retrySynchronization() async {
    if (_isSyncing) return;
    await loadWorkouts();
  }

  // Create custom workout
  Future<bool> addWorkout(Workout workout) async {
    _errorMessage = null;
    try {
      final newWorkout = await _repository.createCustomWorkout(workout);
      _workouts.insert(0, newWorkout);
      await _refreshSyncInfo();
      notifyListeners();
      return true;
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  //update existing custom workout
  Future<bool> updateWorkout(String id, Workout workout) async {
    _errorMessage = null;
    try {
      final updatedWorkout = await _repository.updateCustomWorkout(id, workout);
      final index = _workouts.indexWhere((item) => item.id == id);
      if (index != -1) {
        _workouts[index] = updatedWorkout;
      }
      await _refreshSyncInfo();
      notifyListeners();
      return true;
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  // Delete existing custom workout
  Future<bool> deleteWorkout(String id) async {
    _errorMessage = null;
    try {
      await _repository.deleteCustomWorkout(id);
      _workouts.removeWhere((workout) => workout.id == id);
      await _refreshSyncInfo();
      notifyListeners();
      return true;
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
