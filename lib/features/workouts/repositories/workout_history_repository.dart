import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/workout_session_record.dart';
import '../services/workout_api_service.dart';
import '../services/workout_local_database.dart';

class WorkoutHistoryRepository {
  WorkoutHistoryRepository({
    required WorkoutLocalDatabase database,
    required this.apiService,
  }) : _localDatabase = database;

  final WorkoutLocalDatabase _localDatabase;
  final WorkoutApiService apiService;

  Future<void>? _syncFuture;
  Future<int> saveCompletedSession(WorkoutSessionRecord session) async {
    final id = await _localDatabase.saveWorkoutSession(session);
    unawaited(synchronizeWorkoutHistory());

    return id;
  }

  Future<void> synchronizeWorkoutHistory() {
    if (_syncFuture != null) {
      return _syncFuture!;
    }

    final syncFuture = _performSynchronization();
    _syncFuture = syncFuture;

    return syncFuture.whenComplete(() {
      _syncFuture = null;
    });
  }

  Future<void> _performSynchronization() async {
    try {
      final pendingSessions = await _localDatabase.getPendingWorkoutSessions();
      for (final session in pendingSessions) {
        await apiService.createWorkoutSession(session);

        await _localDatabase.markWorkoutSessionAsSynced(session.sessionUid);
        debugPrint('WORKOUT HISTORY SYNC: Uploaded "${session.workoutName}".');
      }
      final serverSessions = await apiService.getWorkoutSessions();
      await _localDatabase.cacheSyncedWorkoutSessions(serverSessions);
      debugPrint(
        'WORKOUT HISTORY SYNC: '
        '${serverSessions.length} cloud sessions downloaded.',
      );
    } catch (error) {
      debugPrint('WORKOUT HISTORY SYNC FAILED: $error');
    }
  }

  Future<List<WorkoutSessionRecord>> getWorkoutHistory() async {
    await synchronizeWorkoutHistory();

    return _localDatabase.getWorkoutHistory();
  }

  Future<bool> hasPendingWorkoutSessions() async {
    final pendingSessions = await _localDatabase.getPendingWorkoutSessions();

    return pendingSessions.isNotEmpty;
  }
}
