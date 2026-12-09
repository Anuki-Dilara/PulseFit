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
}
