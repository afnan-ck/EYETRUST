import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiConfig {
  // Connection timeout settings
  static const Duration connectionTimeout = Duration(seconds: 15);
  static const Duration requestTimeout = Duration(seconds: 30);
  static const int maxRetries = 2;
  static const Duration retryDelay = Duration(seconds: 1);

  // Base URL configuration based on platform
  static String get baseUrl {
    if (kIsWeb) {
      // Web runs on same host
      return 'http://localhost:5000';
    }

    // Use targetPlatform for web-safety instead of Platform
    if (defaultTargetPlatform == TargetPlatform.android) {
      // Physical Android device: use your computer's local network IP
      // For emulator, use 10.0.2.2 instead
      //return 'http://10.0.2.2:5000'; // emulator
      return 'http://192.168.3.166:5000'; // physical device
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      // iOS simulator can use localhost
      return 'http://localhost:5000';
    } else {
      // Windows, macOS, Linux desktop
      return 'http://localhost:5000';
    }
  }

  // API Endpoints
  static const String registerEndpoint = '/api/auth/register';
  static const String loginEndpoint = '/api/auth/login';
  static const String credibilityEndpoint = '/api/users';
  static const String reviewsEndpoint = '/api/reviews';

  // Build full URL
  static String buildUrl(String endpoint) {
    return '$baseUrl$endpoint';
  }

  // Fix image URLs for Android Emulator
  static String fixImageUrl(String url) {
    if (!kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android &&
        url.contains('localhost')) {
      return url.replaceFirst('localhost', '10.0.2.2');
    }
    return url;
  }

  // For debugging - get current platform info
  static String get platformInfo {
    if (kIsWeb) return 'Web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'Android';
      case TargetPlatform.iOS:
        return 'iOS';
      case TargetPlatform.windows:
        return 'Windows';
      case TargetPlatform.macOS:
        return 'macOS';
      case TargetPlatform.linux:
        return 'Linux';
      default:
        return 'Unknown';
    }
  }

  /// Check if the backend server is reachable
  /// Returns true if the server responds, false otherwise
  static Future<bool> isServerReachable() async {
    try {
      final client = http.Client();
      final response = await client
          .get(Uri.parse('$baseUrl/api/reviews'))
          .timeout(const Duration(seconds: 5));
      client.close();
      return response.statusCode == 200;
    } catch (e) {
      print('⚠️ Server health check failed: $e');
      return false;
    }
  }

  /// Get a user-friendly error message for connection failures
  static String get connectionErrorMessage {
    return '''Unable to connect to server.

Please ensure:
1. The backend server is running (run start_app.bat)
2. You have network connectivity

Tip: Run start_app.bat from the project folder to start both the backend and app together.''';
  }
}

/// HTTP Client wrapper with timeout and retry support
class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  final http.Client _client = http.Client();

  /// Make a GET request with timeout and retry
  Future<http.Response> get(
    String url, {
    Map<String, String>? headers,
    int? retries,
  }) async {
    return _withRetry(
      () => _client.get(Uri.parse(url), headers: headers).timeout(
            ApiConfig.requestTimeout,
            onTimeout: () => throw TimeoutException(
                'Request timed out', ApiConfig.requestTimeout),
          ),
      retries: retries ?? ApiConfig.maxRetries,
    );
  }

  /// Make a POST request with timeout and retry
  Future<http.Response> post(
    String url, {
    Map<String, String>? headers,
    Object? body,
    int? retries,
  }) async {
    return _withRetry(
      () => _client.post(Uri.parse(url), headers: headers, body: body).timeout(
            ApiConfig.requestTimeout,
            onTimeout: () => throw TimeoutException(
                'Request timed out', ApiConfig.requestTimeout),
          ),
      retries: retries ?? ApiConfig.maxRetries,
    );
  }

  /// Make a PATCH request with timeout and retry
  Future<http.Response> patch(
    String url, {
    Map<String, String>? headers,
    Object? body,
    int? retries,
  }) async {
    return _withRetry(
      () => _client.patch(Uri.parse(url), headers: headers, body: body).timeout(
            ApiConfig.requestTimeout,
            onTimeout: () => throw TimeoutException(
                'Request timed out', ApiConfig.requestTimeout),
          ),
      retries: retries ?? ApiConfig.maxRetries,
    );
  }

  /// Make a DELETE request with timeout and retry
  Future<http.Response> delete(
    String url, {
    Map<String, String>? headers,
    int? retries,
  }) async {
    return _withRetry(
      () => _client.delete(Uri.parse(url), headers: headers).timeout(
            ApiConfig.requestTimeout,
            onTimeout: () => throw TimeoutException(
                'Request timed out', ApiConfig.requestTimeout),
          ),
      retries: retries ?? ApiConfig.maxRetries,
    );
  }

  /// Execute request with retry logic
  Future<http.Response> _withRetry(
    Future<http.Response> Function() request, {
    required int retries,
  }) async {
    int attempt = 0;
    while (true) {
      try {
        return await request();
      } catch (e) {
        attempt++;
        if (attempt >= retries) {
          // Provide a user-friendly error message based on the exception type
          String errorMsg =
              'Cannot connect to server. Please ensure the backend is running and try again.';
          ApiExceptionType errorType = ApiExceptionType.connectionFailed;

          if (e is TimeoutException) {
            errorMsg =
                'Request timed out. Please check your network connection and try again.';
            errorType = ApiExceptionType.timeout;
          } else if (e is http.ClientException) {
            errorMsg =
                'Network error. Please check your connection and ensure the server is running.';
            errorType = ApiExceptionType.networkError;
          }

          throw ApiException(
            errorMsg,
            type: errorType,
            originalError: e,
          );
        }

        print(
            '⚠️ API request failed (attempt $attempt/$retries), retrying in ${ApiConfig.retryDelay.inSeconds}s... Error: $e');
        await Future.delayed(ApiConfig.retryDelay);
      }
    }
  }
}

/// Exception types for API errors
enum ApiExceptionType {
  connectionFailed,
  timeout,
  networkError,
  serverError,
  authError,
  unknown,
}

/// Custom API exception with detailed error information
class ApiException implements Exception {
  final String message;
  final ApiExceptionType type;
  final dynamic originalError;

  ApiException(
    this.message, {
    this.type = ApiExceptionType.unknown,
    this.originalError,
  });

  @override
  String toString() => message;

  /// Check if this is a connection/network related error
  bool get isConnectionError =>
      type == ApiExceptionType.connectionFailed ||
      type == ApiExceptionType.timeout ||
      type == ApiExceptionType.networkError;
}
