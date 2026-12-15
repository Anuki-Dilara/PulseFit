
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/auth_user.dart';
class AuthApiException implements Exception {
  const AuthApiException(this.statusCode, this.message);
  final int statusCode;
  final String message;
  @override
  String toString() => message;
}
class AuthApiService {
  static const String baseUrl = 'http://192.168.1.4:5000/api/auth';

  Future<http.Response> sendRequest(
    Future<http.Response> request,
  ) async {
    try {
      return await request.timeout(
        const Duration(seconds: 15),
      );
    } on SocketException {
      throw Exception(
        'Cannot connect to the server. Check your internet connection.',
      );
    } on TimeoutException {
      throw Exception(
        'The server request timed out. Please try again.',
      );
    } on http.ClientException {
      throw Exception(
        'Unable to communicate with the server.',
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

  String getErrorMessage(http.Response response) {
    try {
      final data = decodeResponse(response.body);

      if (data['message'] is String) {
        return data['message'] as String;
      }
    } catch (_) {
      
    }

    return 'Request failed. Please try again.';
  }
  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await sendRequest(
      http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
        }),
      ),
    );

    return _parseAuthResponse(response, expectedStatus: 201);
  }
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final response = await sendRequest(
      http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      ),
    );

    return _parseAuthResponse(response, expectedStatus: 200);
  }
  AuthResult _parseAuthResponse(
    http.Response response, {
    required int expectedStatus,
  }) {
    if (response.statusCode != expectedStatus) {
      throw AuthApiException(
        response.statusCode,
        getErrorMessage(response),
      );
    }
    final data = decodeResponse(response.body);
    if (data['success'] != true ||
        data['token'] is! String ||
        (data['token'] as String).isEmpty ||
        data['user'] is! Map) {
      throw Exception('Invalid authentication response.');
    }

    return AuthResult(
      token: data['token'] as String,
      user: AuthUser.fromJson(
        Map<String, dynamic>.from(data['user'] as Map),
      ),
    );
  }
  Future<AuthUser> getCurrentUser(String token) async {
    final response = await sendRequest(
      http.get(
        Uri.parse('$baseUrl/me'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      ),
    );

   if (response.statusCode != 200) {
        throw AuthApiException(
          response.statusCode,
          getErrorMessage(response),
        );
      }

    final data = decodeResponse(response.body);

    if (data['success'] != true || data['user'] is! Map) {
      throw Exception('Invalid user information received.');
    }

    return AuthUser.fromJson(
      Map<String, dynamic>.from(data['user'] as Map),
    );
  }
}
