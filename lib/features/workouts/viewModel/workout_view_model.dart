import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';
import '../repositories/workout_repository.dart';

class WorkoutViewModel extends ChangeNotifier {
  WorkoutViewModel({required WorkoutRepository repository})
    : _repository = repository;
  final WorkoutRepository _repository;
  List<Workout> _workouts = [];
  String _searchQuery = '';
  WorkoutCategory? _selectedCategory;
  WorkoutDifficulty? _selectedDifficulty;
  bool _isLoading = false;
  String? _errorMessage;
  String get searchQuery => _searchQuery;
  WorkoutCategory? get selectedCategory => _selectedCategory;
  WorkoutDifficulty? get selectedDifficulty => _selectedDifficulty;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasActiveFilters =>
      _selectedCategory != null || _selectedDifficulty != null;
  Future<void> loadWorkouts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _workouts = await _repository.getWorkouts();
    } catch (_) {
      _errorMessage = 'Unable to load workouts. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String value) {
    if (_searchQuery == value) return;

    _searchQuery = value;
    notifyListeners();
  }

  void selectCategory(WorkoutCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void selectDifficulty(WorkoutDifficulty? difficulty) {
    _selectedDifficulty = difficulty;
    notifyListeners();
  }

  void clearFilters() {
    _selectedCategory = null;
    _selectedDifficulty = null;
    notifyListeners();
  }

  List<Workout> get filteredWorkouts {
    final query = _searchQuery.trim().toLowerCase();

    return _workouts
        .where((workout) {
          final matchesSearch =
              query.isEmpty ||
              workout.name.toLowerCase().contains(query) ||
              workout.description.toLowerCase().contains(query) ||
              workout.category.label.toLowerCase().contains(query);

          final matchesCategory =
              _selectedCategory == null ||
              workout.category == _selectedCategory;

          final matchesDifficulty =
              _selectedDifficulty == null ||
              workout.difficulty == _selectedDifficulty;

          return matchesSearch && matchesCategory && matchesDifficulty;
        })
        .toList(growable: false);
  }

  int get workoutCount => filteredWorkouts.length;
}
