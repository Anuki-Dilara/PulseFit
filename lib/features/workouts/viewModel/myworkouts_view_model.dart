import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';
import '../repositories/workout_repository.dart';

class MyWorkoutsViewModel extends ChangeNotifier with WidgetsBindingObserver {
  MyWorkoutsViewModel(this._repository) {
    WidgetsBinding.instance.addObserver(this);
    _startConnectivityMonitoring();
    _startAutomaticSyncRetry();
  }
  // Check for pending changes every 10 sec
  void _startAutomaticSyncRetry() {
    _automaticSyncTimer?.cancel();

    _automaticSyncTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      unawaited(_checkPendingChangesAndRetry());
    });
  }

  // Automatically retry when pending changes exist
  // Automatically monitor the backend and retry pending changes.
  Future<void> _checkPendingChangesAndRetry() async {
    if (_isDisposed ||
        !_isAppResumed ||
        _isSyncing ||
        _isCheckingAutomaticSync ||
        !_hasCompletedInitialLoad) {
      return;
    }

    _isCheckingAutomaticSync = true;

    try {
      // Check the device's internet connection.
      final results = await _connectivity.checkConnectivity();

      final hasNetwork = results.any(
        (result) => result != ConnectivityResult.none,
      );

      final hadNetwork = _hasNetworkConnection;
      final wasBackendOnline = _isOnline;

      _hasNetworkConnection = hasNetwork;
      _hasCompletedInitialConnectivityCheck = true;

      // Handle an internet disconnection.
      if (!hasNetwork) {
        _repository.markOffline();
        await _refreshSyncInfo();

        if (!_isDisposed && (hadNetwork || wasBackendOnline != _isOnline)) {
          notifyListeners();
        }

        return;
      }

      // Check the backend even no pending changes
      final backendAvailable = await _repository.checkServerHealth();
      await _refreshSyncInfo();
      final backendStatusChanged = wasBackendOnline != _isOnline;
      final networkStatusChanged = !hadNetwork;

      // Notify the screen when either connection status changes
      if (!_isDisposed && (backendStatusChanged || networkStatusChanged)) {
        notifyListeners();
      }
      // Do not attempt synchronisation if the backend unavailable
      if (!backendAvailable) {
        return;
      }
      // Synchronise locally saved changes when the backend available
      if (_pendingSyncCount > 0) {
        debugPrint(
          'WORKOUT SYNC: automatic retry checking '
          '$_pendingSyncCount pending changes.',
        );

        await retrySynchronization();
      }
    } catch (error) {
      debugPrint('WORKOUT SYNC: automatic check failed: $error');
    } finally {
      _isCheckingAutomaticSync = false;
    }
  }

  final WorkoutRepository _repository;
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  // Automatically check pending changes every 15 sec
  Timer? _automaticSyncTimer;
  Timer? _syncSuccessTimer;
  bool _showSyncSuccess = false;
  bool _isCheckingAutomaticSync = false;
  bool _isAppResumed = true;
  List<Workout> _workouts = [];
  bool _isLoading = false;
  bool _isSyncing = false;
  bool _isOnline = false;
  bool _isDisposed = false;
  bool _hasNetworkConnection = false;
  bool _hasCompletedInitialConnectivityCheck = false;
  bool _hasCompletedInitialLoad = false;
  bool _retryRequested = false;
  int _pendingSyncCount = 0;
  int _offlineChangeVersion = 0;
  String? _errorMessage;
  String? _syncErrorMessage;
  List<Workout> get workouts => _workouts;
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;
  bool get isOnline => _isOnline;
  bool get hasNetworkConnection => _hasNetworkConnection;
  bool get hasCompletedInitialConnectivityCheck =>
      _hasCompletedInitialConnectivityCheck;
  bool get hasCompletedInitialLoad => _hasCompletedInitialLoad;
  int get pendingSyncCount => _pendingSyncCount;
  bool get showSyncSuccess => _showSyncSuccess;
  int get offlineChangeVersion => _offlineChangeVersion;
  String? get errorMessage => _errorMessage;
  String? get syncErrorMessage => _syncErrorMessage;

  // Listen for changes in the device's network connection
  void _startConnectivityMonitoring() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (results) {
        unawaited(_handleConnectivityChange(results));
      },
      onError: (Object error) {
        // Keep the last known status if connectivity monitoring fails
      },
    );

    //check the initial network state
    unawaited(_checkInitialConnectivity());
  }

  Future<void> _checkInitialConnectivity() async {
    try {
      final results = await _connectivity.checkConnectivity();
      await _handleConnectivityChange(results);
    } catch (_) {
      // The normal workout loading process will still check the API
    }
  }

  // Process changes in network connectivity
  Future<void> _handleConnectivityChange(
    List<ConnectivityResult> results,
  ) async {
    if (_isDisposed) return;
    final hasNetwork = results.any(
      (result) => result != ConnectivityResult.none,
    );
    final hadNetwork = _hasNetworkConnection;
    _hasNetworkConnection = hasNetwork;
    _hasCompletedInitialConnectivityCheck = true;
    if (!hasNetwork) {
      _repository.markOffline();
      await _refreshSyncInfo();
      if (!_isDisposed) {
        notifyListeners();
      }
      return;
    }
    // Retry when network connectivity return
    if (!hadNetwork) {
      await retrySynchronization();
    }
  }

  // Check connectivity again when the application resumes
  Future<void> _checkConnectivityOnResume() async {
    try {
      final results = await _connectivity.checkConnectivity();
      final hasNetwork = results.any(
        (result) => result != ConnectivityResult.none,
      );
      _hasNetworkConnection = hasNetwork;
      _hasCompletedInitialConnectivityCheck = true;
      if (!hasNetwork) {
        _repository.markOffline();
        await _refreshSyncInfo();
        if (!_isDisposed) {
          notifyListeners();
        }
        return;
      }
      await retrySynchronization();
    } catch (_) {}
  }

  //Listen for application lifecycle
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isAppResumed = state == AppLifecycleState.resumed;

    if (_isAppResumed) {
      unawaited(_checkConnectivityOnResume());
    }
  }

  //refresh synchronisation info from SQLite
  Future<void> _refreshSyncInfo() async {
    final syncInfo = await _repository.getSyncInfo();
    _isOnline = syncInfo.isOnline;
    _pendingSyncCount = syncInfo.pendingCount;
    _syncErrorMessage = syncInfo.errorMessage;
  }

  // Track changes saved locally while internet or backend unavailable
  void _recordOfflineChange() {
    if (_pendingSyncCount > 0 && (!_hasNetworkConnection || !_isOnline)) {
      _offlineChangeVersion++;
    }
  }

  // Show a temporary message after all pending changes are synchronised.
  void _showSyncSuccessTemporarily() {
    _syncSuccessTimer?.cancel();

    _showSyncSuccess = true;

    if (!_isDisposed) {
      notifyListeners();
    }

    _syncSuccessTimer = Timer(const Duration(seconds: 3), () {
      if (_isDisposed) return;

      _showSyncSuccess = false;
      notifyListeners();
    });
  }

  // Load custom workouts
  // Load custom workouts and synchronise pending changes.
  Future<void> loadWorkouts() async {
    if (_isDisposed || _isSyncing) return;

    _syncSuccessTimer?.cancel();
    _showSyncSuccess = false;

    _isLoading = true;
    _isSyncing = true;
    _errorMessage = null;
    notifyListeners();

    bool hadPendingChanges = false;

    try {
      // Get the latest pending changes from SQLite.
      await _refreshSyncInfo();
      hadPendingChanges = _pendingSyncCount > 0;

      _workouts = await _repository.getCustomWorkouts();

      // Refresh the sync information after the upload attempt.
      await _refreshSyncInfo();

      // Show success only when every pending change was uploaded.
      if (hadPendingChanges &&
          _pendingSyncCount == 0 &&
          _isOnline &&
          _syncErrorMessage == null) {
        _showSyncSuccessTemporarily();
      }
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');

      try {
        await _refreshSyncInfo();
      } catch (_) {
        // Keep the last available synchronisation information.
      }
    } finally {
      _isLoading = false;
      _isSyncing = false;
      _hasCompletedInitialLoad = true;

      if (!_isDisposed) {
        notifyListeners();
      }

      // Retry if connectivity returned during synchronisation.
      if (_retryRequested && !_isDisposed) {
        _retryRequested = false;
        unawaited(retrySynchronization());
      }
    }
  }

  // Retry pending synchronisation
  Future<void> retrySynchronization() async {
    if (_isDisposed) return;
    if (_isSyncing) {
      _retryRequested = true;
      return;
    }
    await loadWorkouts();
  }

  // Create custom workout
  Future<bool> addWorkout(Workout workout) async {
    _errorMessage = null;
    try {
      final newWorkout = await _repository.createCustomWorkout(workout);
      _workouts.insert(0, newWorkout);
      await _refreshSyncInfo();
      _recordOfflineChange();
      if (!_isDisposed) {
        notifyListeners();
      }
      return true;
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
      if (!_isDisposed) {
        notifyListeners();
      }
      return false;
    }
  }

  // Update existing custom workout
  Future<bool> updateWorkout(String id, Workout workout) async {
    _errorMessage = null;
    try {
      final updatedWorkout = await _repository.updateCustomWorkout(id, workout);
      final index = _workouts.indexWhere((item) => item.id == id);
      if (index != -1) {
        _workouts[index] = updatedWorkout;
      }
      await _refreshSyncInfo();
      _recordOfflineChange();
      if (!_isDisposed) {
        notifyListeners();
      }
      return true;
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
      if (!_isDisposed) {
        notifyListeners();
      }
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
      _recordOfflineChange();
      if (!_isDisposed) {
        notifyListeners();
      }
      return true;
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
      if (!_isDisposed) {
        notifyListeners();
      }
      return false;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _connectivitySubscription?.cancel();
    _automaticSyncTimer?.cancel();
    _syncSuccessTimer?.cancel();
    super.dispose();
  }
}
