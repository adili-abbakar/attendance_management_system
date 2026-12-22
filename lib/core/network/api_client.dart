import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'api_exception.dart';

class ApiClient {
  final http.Client _client;

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    Map<String, String>? queryParameters,
  }) async {
    try {
      // Build the request URL
      final baseUri = ApiConfig.baseUri;

      final normalizedPath = path.startsWith('/') ? path.substring(1) : path;

      final uri = baseUri
          .resolve(normalizedPath)
          .replace(queryParameters: queryParameters);

      // Create the HTTP request.
      final request = http.Request(method, uri);

      // Default headers
      request.headers.addAll({'Accept': 'application/json'});

      // Add custom headers
      if (headers != null) {
        request.headers.addAll(headers);
      }

      // Encode the request body as JSON
      if (body != null) {
        request.headers['Content-type'] = 'application/json';
        request.body = jsonEncode(body);
      }

      // Send the request and  wait for its response
      final streamedResponse = await _client
          .send(request)
          .timeout(ApiConfig.requestTimeout);

      // Convert streamed response into  a normal response.
      final response = await http.Response.fromStream(streamedResponse);

      // handle the response
      return _handleResponse(response);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        message: 'The request timed out. Please try again.',
      );
    } on SocketException {
      throw const ApiException(
        message: 'Unable to connect to the server. Check your connection.',
      );
    } on http.ClientException {
      throw const ApiException(
        message: 'A network communication error occured.',
      );
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    final statusCode = response.statusCode;

    // Handle empty responses, such as HTTP 204
    if (response.body.isEmpty) {
      if (statusCode >= 200 && statusCode < 300) {
        return {};
      }

      throw ApiException(
        message: 'Request failed with status code $statusCode',
        statusCode: statusCode,
      );
    }

    dynamic decodedBody;

    try {
      decodedBody = jsonDecode(response.body);
    } on FormatException {
      throw ApiException(
        message: 'The server returned an invalid JSON response.',
        statusCode: statusCode,
      );
    }

    //  Laravel API Should return a JSON object.
    if (decodedBody is! Map<String, dynamic>) {
      throw ApiException(
        message: 'The server returned and unexpected response format.',
        statusCode: statusCode,
      );
    }

    // Successfull HTTP response
    if (statusCode >= 200 && statusCode < 300) {
      return decodedBody;
    }

    // Extract Laravel error information.

    final message = decodedBody['message'] is String
        ? decodedBody['message'] as String
        : 'An unexpected server error occured.';

    final errors = decodedBody['errors'] is Map
        ? Map<String, dynamic>.from(decodedBody['errors'] as Map)
        : null;

    throw ApiException(
      message: message,
      statusCode: statusCode,
      errors: errors,
    );
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? headers,
    Map<String, String>? queryParameters,
  }) {
    return _request(
      'GET',
      path,
      headers: headers,
      queryParameters: queryParameters,
    );
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) {
    return _request('POST', path, body: body, headers: headers);
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) {
    return _request('PUT', path, body: body, headers: headers);
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) {
    return _request('PATCH', path, body: body, headers: headers);
  }

  Future<Map<String, dynamic>> delete(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) {
    return _request('DELETE', path, body: body, headers: headers);
  }
}
