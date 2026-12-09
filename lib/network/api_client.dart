import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/user_storage.dart';
import 'api_constants.dart';

class ApiClient {
  static final ApiClient instance = ApiClient._internal();

  ApiClient._internal();

  Map<String, String> get _headers => {
    'Content-Type': 'application/json; charset=UTF-8',
  };

  Future<dynamic> post(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    final token = await UserStorage.instance.getToken();
    final combinedHeaders = {
      ..._headers,
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      'Accept-Language': 'en-US',
      ...?headers,
    };
    final jsonBody = body != null ? jsonEncode(body) : null;

    final stopwatch = Stopwatch()..start();
    _logRequest('POST', url.toString(), combinedHeaders, jsonBody);

    try {
      final response = await http.post(
        url,
        headers: combinedHeaders,
        body: jsonBody,
      );
      stopwatch.stop();
      return _handleResponse(
        'POST',
        url.toString(),
        response,
        stopwatch.elapsedMilliseconds,
      );
    } catch (e, stackTrace) {
      stopwatch.stop();
      _logError('POST', url.toString(), e, stackTrace);
      rethrow;
    }
  }

  Future<dynamic> get(String endpoint, {Map<String, String>? headers}) async {
    final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    final token = await UserStorage.instance.getToken();
    final combinedHeaders = {
      ..._headers,
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      'Accept-Language': 'en-US',
      ...?headers,
    };

    final stopwatch = Stopwatch()..start();
    _logRequest('GET', url.toString(), combinedHeaders, null);

    try {
      final response = await http.get(url, headers: combinedHeaders);
      stopwatch.stop();
      return _handleResponse(
        'GET',
        url.toString(),
        response,
        stopwatch.elapsedMilliseconds,
      );
    } catch (e, stackTrace) {
      stopwatch.stop();
      _logError('GET', url.toString(), e, stackTrace);
      rethrow;
    }
  }

  Future<dynamic> postMultipart(
    String endpoint, {
    required File file,
    required String fileFieldName,
    Map<String, String>? headers,
    Map<String, String>? fields,
  }) async {
    final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');

    final token = await UserStorage.instance.getToken();
    final Map<String, String> combinedHeaders = {
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      'Accept-Language': 'en-US',
      ...?headers,
    };

    final request = http.MultipartRequest('POST', url);
    request.headers.addAll(combinedHeaders);

    if (fields != null) {
      request.fields.addAll(fields);
    }

    final fileBytes = await file.readAsBytes();
    final filename = file.path.split('/').last;

    final multipartFile = http.MultipartFile.fromBytes(
      fileFieldName,
      fileBytes,
      filename: filename,
    );
    request.files.add(multipartFile);

    final boundary =
        request.headers['content-type']?.split('boundary=').last ??
        '26d0ee2b-dc63-4588-9d08-62ff6fd77f93';

    _logMultipartRequest(
      url: url.toString(),
      headers: request.headers,
      boundary: boundary,
      fileFieldName: fileFieldName,
      filename: filename,
      fileLength: fileBytes.length,
      totalLength: request.contentLength,
      fileBytes: fileBytes,
    );

    final stopwatch = Stopwatch()..start();

    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      stopwatch.stop();

      return _handleResponse(
        'POST',
        url.toString(),
        response,
        stopwatch.elapsedMilliseconds,
      );
    } catch (e, stackTrace) {
      stopwatch.stop();
      _logError('POST', url.toString(), e, stackTrace);
      rethrow;
    }
  }

  dynamic _handleResponse(
    String method,
    String url,
    http.Response response, [
    int elapsedMs = 0,
  ]) {
    _logResponse(method, url, response, elapsedMs);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    } else {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          final message =
              decoded['message'] ?? decoded['error'] ?? response.body;
          throw Exception(message);
        }
        throw Exception(response.body);
      } catch (e) {
        if (e is Exception) rethrow;
        throw Exception(response.body);
      }
    }
  }

  void _logRequest(
    String method,
    String url,
    Map<String, String> headers,
    String? body,
  ) {
    if (kDebugMode) {
      debugPrint(' --> $method $url');
      headers.forEach((key, value) {
        debugPrint(' $key: $value');
      });
      if (body != null && body.isNotEmpty) {
        debugPrint(' Content-Length: ${body.length}');
        debugPrint(' ');
        debugPrint(' $body');
        debugPrint(' --> END $method (${body.length}-byte body)');
      } else {
        debugPrint(' --> END $method');
      }
    }
  }

  void _logMultipartRequest({
    required String url,
    required Map<String, String> headers,
    required String boundary,
    required String fileFieldName,
    required String filename,
    required int fileLength,
    required int totalLength,
    required Uint8List fileBytes,
  }) {
    if (kDebugMode) {
      debugPrint(' --> POST $url');
      headers.forEach((key, value) {
        debugPrint(' $key: $value');
      });
      debugPrint(' --$boundary');
      debugPrint(
        ' Content-Disposition: form-data; name="$fileFieldName"; filename="$filename"',
      );
      debugPrint(' Content-Type: image/*');
      debugPrint(' Content-Length: $fileLength');
      debugPrint(' ');

      final previewString = String.fromCharCodes(
        fileBytes.take(500).map((b) => (b >= 32 && b <= 126) ? b : 65533),
      );
      debugPrint(' $previewString');

      debugPrint(' --$boundary--');
      debugPrint(' --> END POST ($totalLength-byte body)');
    }
  }

  void _logResponse(
    String method,
    String url,
    http.Response response,
    int elapsedMs,
  ) {
    if (kDebugMode) {
      final statusLine = response.statusCode == 200
          ? '200 OK'
          : '${response.statusCode}';
      debugPrint(' <-- $statusLine $url (${elapsedMs}ms)');
      debugPrint(' Content-Length: ${response.bodyBytes.length}');
      response.headers.forEach((key, value) {
        if (key.toLowerCase() != 'content-length') {
          final formattedKey = key
              .split('-')
              .map(
                (part) => part.isNotEmpty
                    ? '${part[0].toUpperCase()}${part.substring(1)}'
                    : '',
              )
              .join('-');
          debugPrint(' $formattedKey: $value');
        }
      });
      debugPrint(' ${response.body}');
      debugPrint(' <-- END HTTP (${response.bodyBytes.length}-byte body)');
    }
  }

  void _logError(
    String method,
    String url,
    Object error,
    StackTrace stackTrace,
  ) {
    if (kDebugMode) {
      debugPrint(' <-- $method ERROR $url');
      debugPrint(' Exception: $error');
    }
  }
}
