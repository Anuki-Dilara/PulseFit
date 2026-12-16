import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';

import '../../activity/viewModel/activity_view_model.dart';
import '../../goals/viewModel/goals_view_model.dart';
import '../../progress/viewModel/progress_view_model.dart';
import '../repositories/workout_history_repository.dart';
import '../services/workout_api_service.dart';

class WorkoutHistorySyncViewModel extends ChangeNotifier
    with WidgetsBindingObserver {
  WorkoutHistorySyncViewModel({
    required this.repository,
    required this.apiService,
    required this.activityViewModel,
    required this.goalsViewModel,
    required this.progressViewModel,
  }) {
    WidgetsBinding.instance.addObserver(this);
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (results) {
        if (_hasNetworkConnection(results)) {
          unawaited(synchronizeNow());
        }
      },
      onError: (Object error) {
        debugPrint('WORKOUT HISTORY SYNC: Connectivity error: $error');
      },
    );
    _syncTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_isAppResumed) {
        unawaited(synchronizeNow());
      }
    });
    unawaited(synchronizeNow(refreshLocalData: true));
  }

  final WorkoutHistoryRepository repository;
  final WorkoutApiService apiService;
  final ActivityViewModel activityViewModel;
  final GoalsViewModel goalsViewModel;
  final ProgressViewModel progressViewModel;

  final Connectivity _connectivity = Connectivity();

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  Timer? _syncTimer;

  bool _isSyncing = false;
  bool _isDisposed = false;
  bool _isAppResumed = true;
  bool _syncRequested = false;
  bool _refreshLocalDataAfterSync = false;

  bool get isSyncing => _isSyncing;
  bool _hasNetworkConnection(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }

  Future<void> synchronizeNow({bool refreshLocalData = false}) async {
    if (_isDisposed) return;
    if (_isSyncing) {
      _syncRequested = true;
      _refreshLocalDataAfterSync =
          _refreshLocalDataAfterSync || refreshLocalData;
      return;
    }
    _isSyncing = true;
    if (!_isDisposed) {
      notifyListeners();
    }
    bool shouldRefresh = refreshLocalData;
    try {
      final results = await _connectivity.checkConnectivity();

      if (_hasNetworkConnection(results)) {
        final backendAvailable = await apiService.checkServerHealth();
        if (backendAvailable) {
          await repository.synchronizeWorkoutHistory();
          shouldRefresh = true;
        }
      }
    } catch (error) {
      debugPrint('WORKOUT HISTORY SYNC FAILED: $error');
    } finally {
      if (shouldRefresh && !_isDisposed) {
        await _refreshFeatureData();
      }
      _isSyncing = false;
      if (!_isDisposed) {
        notifyListeners();
      }
      final runAgain = _syncRequested;
      final refreshAgain = _refreshLocalDataAfterSync;
      _syncRequested = false;
      _refreshLocalDataAfterSync = false;
      if (runAgain && !_isDisposed) {
        unawaited(synchronizeNow(refreshLocalData: refreshAgain));
      }
    }
  }

  Future<void> _refreshFeatureData() async {
    try {
      await Future.wait([
        activityViewModel.refreshHistory(),
        goalsViewModel.refreshGoals(),
        progressViewModel.refreshProgress(),
      ]);
    } catch (error) {
      debugPrint('WORKOUT HISTORY REFRESH FAILED: $error');
    }
  }

  Future<void> refreshAfterLocalSave() async {
    if (_isDisposed) return;
    await _refreshFeatureData();
    unawaited(synchronizeNow());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isAppResumed = state == AppLifecycleState.resumed;
    if (_isAppResumed) {
      unawaited(synchronizeNow(refreshLocalData: true));
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _connectivitySubscription?.cancel();
    _syncTimer?.cancel();
    super.dispose();
  }
}
