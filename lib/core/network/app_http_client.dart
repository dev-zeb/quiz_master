import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../error/app_exceptions.dart';

class AppHttpClient {
  AppHttpClient(this._client);

  final http.Client _client;

  Future<Map<String, dynamic>> postJson({
    required Uri uri,
    required Map<String, dynamic> body,
    String serviceName = 'server',
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final response = await _runRequest(
      () => _client.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ),
      serviceName: serviceName,
      timeout: timeout,
    );

    _throwIfNotSuccessful(
      response.statusCode,
      response.body,
      serviceName: serviceName,
    );

    return _decodeJsonMap(response.body, serviceName: serviceName);
  }

  Future<Map<String, dynamic>> postMultipart({
    required Uri uri,
    required Uint8List bytes,
    required String filename,
    String fileField = 'file',
    Map<String, String> fields = const {},
    String serviceName = 'server',
    Duration timeout = const Duration(seconds: 60),
  }) async {
    final request = http.MultipartRequest('POST', uri)
      ..fields.addAll(fields)
      ..files.add(
        http.MultipartFile.fromBytes(fileField, bytes, filename: filename),
      );

    final streamedResponse = await _runRequest(
      () => _client.send(request),
      serviceName: serviceName,
      timeout: timeout,
    );
    final response = await http.Response.fromStream(streamedResponse);

    _throwIfNotSuccessful(
      response.statusCode,
      response.body,
      serviceName: serviceName,
    );

    return _decodeJsonMap(response.body, serviceName: serviceName);
  }

  Future<T> _runRequest<T>(
    Future<T> Function() call, {
    required String serviceName,
    required Duration timeout,
  }) async {
    try {
      return await call().timeout(timeout);
    } on TimeoutException catch (error) {
      throw NetworkException(
        'The $serviceName took too long to respond. Please try again.',
        debugMessage: error.toString(),
      );
    } on SocketException catch (error) {
      throw NetworkException(
        'Could not reach the $serviceName. Check your connection and try again.',
        debugMessage: error.toString(),
      );
    } on http.ClientException catch (error) {
      throw NetworkException(
        'Could not reach the $serviceName. Please make sure it is running and try again.',
        debugMessage: error.toString(),
      );
    }
  }

  void _throwIfNotSuccessful(
    int statusCode,
    String body, {
    required String serviceName,
  }) {
    if (statusCode >= 200 && statusCode < 300) return;

    throw BackendException(
      _friendlyBackendMessage(statusCode, serviceName: serviceName),
      statusCode: statusCode,
      debugMessage: _extractBackendDebugMessage(body),
    );
  }

  Map<String, dynamic> _decodeJsonMap(
    String body, {
    required String serviceName,
  }) {
    try {
      return jsonDecode(body) as Map<String, dynamic>;
    } on FormatException catch (error) {
      throw BackendException(
        'The $serviceName returned invalid data. Please try again later.',
        debugMessage: error.toString(),
      );
    }
  }

  String _friendlyBackendMessage(
    int statusCode, {
    required String serviceName,
  }) {
    if (statusCode >= 500) {
      return 'The $serviceName is unavailable right now. Please try again later.';
    }

    if (statusCode == 404) {
      return 'The requested $serviceName endpoint could not be found.';
    }

    if (statusCode == 413) {
      return 'The uploaded content is too large for the $serviceName to process.';
    }

    if (statusCode == 422) {
      return 'The $serviceName could not process that input. Please review it and try again.';
    }

    return 'The $serviceName could not complete the request. Please try again.';
  }

  String? _extractBackendDebugMessage(String body) {
    if (body.trim().isEmpty) return null;

    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final detail =
            decoded['detail'] ?? decoded['message'] ?? decoded['error'];
        if (detail is String && detail.trim().isNotEmpty) {
          return detail.trim();
        }
      }
    } catch (_) {
      // Ignore JSON parsing issues here and fall back to the raw body.
    }

    return body.trim();
  }
}
