import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/workout.dart';
import '../models/workout_session_record.dart';

class WorkoutApiService {
  WorkoutApiService({this.tokenProvider});
  final Future<String?> Function()? tokenProvider;
  static const String baseUrl = 'http://192.168.1.3:5000/api/workouts';
  static const String historyUrl =
      'http://192.168.1.3:5000/api/workout-history';
  Future<Map<String, String>> _requestHeaders({
    bool includeJsonContentType = false,
  }) async {
    final headers = <String, String>{};

    if (includeJsonContentType) {
      headers['Content-Type'] = 'application/json';
    }

    final token = await tokenProvider?.call();

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  Future<http.Response> sendRequest(Future<http.Response> request) async {
    try {
      return await request.timeout(const Duration(seconds: 15));
    } on SocketException {
      throw Exception(
        'Cannot connect to the server. Check your internet connection.',
      );
    } on TimeoutException {
      throw Exception(
        'Cannot connect to the server. Check your internet connection.',
      );
    } on http.ClientException {
      throw Exception(
        'Cannot connect to the server. Check your internet connection.',
      );
    }
  }

  Map<String, dynamic> decodeResponse(String responseBody) {
    final decoded = jsonDecode(responseBody);

    if (decoded is! Map) {
      throw Exception('Invalid server response.');
    }
    return Map<String, dynamic>.from(decoded);
  }

  // Check whether the PulseFit backend is responding.
  Future<bool> checkServerHealth() async {
    try {
      final healthUri = Uri.parse(baseUrl).replace(path: '/api/health');

      final response = await sendRequest(http.get(healthUri));

      if (response.statusCode != 200) {
        return false;
      }

      final data = decodeResponse(response.body);

      return data['success'] == true;
    } catch (_) {
      return false;
    }
  }

  String getErrorMessage(http.Response response) {
    try {
      final data = decodeResponse(response.body);
      return data['message'] ??
          'Request failed with status ${response.statusCode}.';
    } catch (_) {
      return 'Request failed with status ${response.statusCode}.';
    }
  }

  //get all
  Future<List<Workout>> getWorkouts() async {
    final response = await sendRequest(
      http.get(Uri.parse(baseUrl), headers: await _requestHeaders()),
    );
    if (response.statusCode == 200) {
      final data = decodeResponse(response.body);
      if (data['success'] != true || data['data'] is! List) {
        throw Exception('Invalid workout response.');
      }
      return (data['data'] as List)
          .map(
            (item) => Workout.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
    } else {
      throw Exception(getErrorMessage(response));
    }
  }

  Future<Workout> getWorkoutById(String id) async {
    final response = await sendRequest(
      http.get(Uri.parse('$baseUrl/$id'), headers: await _requestHeaders()),
    );

    if (response.statusCode == 200) {
      final data = decodeResponse(response.body);
      if (data['success'] != true || data['data'] is! Map) {
        throw Exception('Invalid workout response.');
      }
      return Workout.fromJson(Map<String, dynamic>.from(data['data'] as Map));
    } else {
      throw Exception(getErrorMessage(response));
    }
  }

  // create
  Future<Workout> createWorkout(Workout workout) async {
    final response = await sendRequest(
      http.post(
        Uri.parse(baseUrl),
        headers: await _requestHeaders(includeJsonContentType: true),
        body: jsonEncode({...workout.toJson(), 'clientId': workout.id}),
      ),
    );
    //server returns 201 for a new workout
    // and 200 when the workout was already uploaded
    if (response.statusCode == 201 || response.statusCode == 200) {
      final data = decodeResponse(response.body);

      if (data['success'] != true || data['data'] is! Map) {
        throw Exception('Invalid workout response.');
      }

      return Workout.fromJson(Map<String, dynamic>.from(data['data'] as Map));
    } else {
      throw Exception(getErrorMessage(response));
    }
  }

  //update
  Future<Workout> updateWorkout(String id, Workout workout) async {
    final response = await sendRequest(
      http.put(
        Uri.parse('$baseUrl/$id'),
        headers: await _requestHeaders(includeJsonContentType: true),
        body: jsonEncode(workout.toJson()),
      ),
    );
    if (response.statusCode == 200) {
      final data = decodeResponse(response.body);

      if (data['success'] != true || data['data'] is! Map) {
        throw Exception('Invalid workout response.');
      }

      return Workout.fromJson(Map<String, dynamic>.from(data['data'] as Map));
    } else {
      throw Exception(getErrorMessage(response));
    }
  }

  //del
  Future<void> deleteWorkout(String id) async {
    final response = await sendRequest(
      http.delete(Uri.parse('$baseUrl/$id'), headers: await _requestHeaders()),
    );
    if (response.statusCode == 200) {
      final data = decodeResponse(response.body);

      if (data['success'] != true) {
        throw Exception('Unable to delete workout.');
      }
    } else {
      throw Exception(getErrorMessage(response));
    }
  }

  Future<void> createWorkoutSession(WorkoutSessionRecord session) async {
    final response = await sendRequest(
      http.post(
        Uri.parse(historyUrl),
        headers: await _requestHeaders(includeJsonContentType: true),
        body: jsonEncode(session.toJson()),
      ),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final data = decodeResponse(response.body);

      if (data['success'] != true) {
        throw Exception('Unable to save workout session.');
      }
    } else {
      throw Exception(getErrorMessage(response));
    }
  }

  Future<List<WorkoutSessionRecord>> getWorkoutSessions() async {
    final response = await sendRequest(
      http.get(Uri.parse(historyUrl), headers: await _requestHeaders()),
    );

    if (response.statusCode == 200) {
      final data = decodeResponse(response.body);

      if (data['success'] != true || data['data'] is! List) {
        throw Exception('Invalid workout history response.');
      }

      return (data['data'] as List)
          .map(
            (item) => WorkoutSessionRecord.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
    } else {
      throw Exception(getErrorMessage(response));
    }
  }
}
