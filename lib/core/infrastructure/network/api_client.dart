import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../config/app_config.dart';
import '../../domain/failures/failure.dart';
import '../../domain/result/result.dart';
import '../storage/token_storage.dart';

/// Shared HTTP client for SmartFinance Drive REST API calls.
class ApiClient {
  ApiClient({
    required this.config,
    required this.tokenStorage,
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client();

  final AppConfig config;
  final TokenStorage tokenStorage;
  final http.Client _httpClient;

  Future<Result<T>> get<T>(
    String path, {
    Map<String, String>? queryParameters,
    bool authenticated = true,
    String? bearerToken,
    required T Function(dynamic json) parser,
  }) {
    return _send(
      method: 'GET',
      path: path,
      queryParameters: queryParameters,
      authenticated: authenticated,
      bearerToken: bearerToken,
      parser: parser,
    );
  }

  Future<Result<T>> post<T>(
    String path, {
    Object? body,
    bool authenticated = true,
    required T Function(dynamic json) parser,
  }) {
    return _send(
      method: 'POST',
      path: path,
      body: body,
      authenticated: authenticated,
      parser: parser,
    );
  }

  Future<Result<T>> put<T>(
    String path, {
    Object? body,
    bool authenticated = true,
    required T Function(dynamic json) parser,
  }) {
    return _send(
      method: 'PUT',
      path: path,
      body: body,
      authenticated: authenticated,
      parser: parser,
    );
  }

  Future<Result<T>> patch<T>(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    bool authenticated = true,
    required T Function(dynamic json) parser,
  }) {
    return _send(
      method: 'PATCH',
      path: path,
      body: body,
      queryParameters: queryParameters,
      authenticated: authenticated,
      parser: parser,
    );
  }

  Future<Result<void>> delete(
    String path, {
    bool authenticated = true,
  }) {
    return _send<void>(
      method: 'DELETE',
      path: path,
      authenticated: authenticated,
      parser: (_) {},
    );
  }

  Future<Result<T>> _send<T>({
    required String method,
    required String path,
    Map<String, String>? queryParameters,
    Object? body,
    required bool authenticated,
    String? bearerToken,
    required T Function(dynamic json) parser,
  }) async {
    try {
      final base = Uri.parse(config.apiBaseUrl);
      final uri = base.replace(
        path: '${base.path}$path',
        queryParameters:
            queryParameters != null && queryParameters.isNotEmpty
                ? queryParameters
                : null,
      );

      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

      if (bearerToken != null && bearerToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $bearerToken';
      } else if (authenticated) {
        final token = await tokenStorage.readAccessToken();
        if (token != null && token.isNotEmpty) {
          headers['Authorization'] = 'Bearer $token';
        }
      }

      final request = http.Request(method, uri)..headers.addAll(headers);
      if (body != null) {
        request.body = jsonEncode(body);
      }

      final streamed = await _httpClient
          .send(request)
          .timeout(config.requestTimeout);
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.isEmpty) {
          return Success(parser(null));
        }
        return Success(parser(jsonDecode(response.body)));
      }

      return Err(_mapHttpFailure(response));
    } on TimeoutException {
      return const Err(NetworkFailure(message: 'Request timed out.'));
    } on SocketException {
      return const Err(NetworkFailure());
    } on FormatException {
      return const Err(ServerFailure(message: 'Invalid server response.'));
    } catch (e) {
      return Err(UnexpectedFailure(message: e.toString()));
    }
  }

  Failure _mapHttpFailure(http.Response response) {
    String? message;
    String? code;
    if (response.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          message = decoded['message'] as String?;
          code = decoded['code'] as String? ?? decoded['error'] as String?;
        }
      } catch (_) {
        // Ignore non-JSON error payloads and fall back to status mapping.
      }
    }

    return switch (response.statusCode) {
      400 || 422 => ValidationFailure(
          message: message ?? 'Invalid request data.',
          code: code,
        ),
      401 || 403 => UnauthorizedFailure(
          message: message ?? 'Authentication required.',
          code: code,
        ),
      404 => NotFoundFailure(
          message: message ?? 'Resource not found.',
          code: code,
        ),
      _ => ServerFailure(
          message: message ?? 'Server error (${response.statusCode}).',
          code: code,
        ),
    };
  }

  void dispose() => _httpClient.close();
}
