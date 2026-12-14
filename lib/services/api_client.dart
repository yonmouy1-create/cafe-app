import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class ApiException implements Exception {
  final int? status;
  final String message;
  final Map<String, List<String>> errors;

  ApiException(this.message, {this.status, this.errors = const {}});

  @override
  String toString() => message;
}

/// Thin JSON wrapper around `package:http` that adds the Sanctum bearer token
/// and turns Laravel error payloads (`message`, `errors`) into [ApiException].
class ApiClient {
  String? token;

  /// Called when the server answers 401 for an authenticated request.
  void Function()? onUnauthorized;

  final http.Client _http = http.Client();

  Future<dynamic> request(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) async {
    var uri = Uri.parse('${ApiConfig.baseUrl}$path');
    if (query != null && query.isNotEmpty) {
      uri = uri.replace(queryParameters: query);
    }

    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    final encoded = body == null ? null : jsonEncode(body);
    late http.Response res;

    try {
      switch (method) {
        case 'GET':
          res = await _http.get(uri, headers: headers);
          break;
        case 'POST':
          res = await _http.post(uri, headers: headers, body: encoded);
          break;
        case 'PUT':
          res = await _http.put(uri, headers: headers, body: encoded);
          break;
        case 'DELETE':
          res = await _http.delete(uri, headers: headers, body: encoded);
          break;
        default:
          throw ArgumentError('Unsupported method $method');
      }
    } on TimeoutException {
      throw ApiException('The server took too long to respond.');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(
          'Cannot reach the server. Check your connection and API address.');
    }

    dynamic data;
    if (res.body.isNotEmpty) {
      try {
        data = jsonDecode(res.body);
      } catch (_) {
        data = null;
      }
    }

    if (res.statusCode >= 200 && res.statusCode < 300) return data;

    if (res.statusCode == 401 && token != null) {
      onUnauthorized?.call();
    }

    final errors = <String, List<String>>{};
    String message = 'Something went wrong (${res.statusCode}).';
    if (data is Map) {
      if (data['message'] is String) message = data['message'] as String;
      if (data['errors'] is Map) {
        (data['errors'] as Map).forEach((k, v) {
          errors['$k'] = (v as List).map((e) => '$e').toList();
        });
        if (errors.isNotEmpty) message = errors.values.first.first;
      }
    }
    throw ApiException(message, status: res.statusCode, errors: errors);
  }

  /// Multipart upload of one file (works on mobile and web).
  Future<dynamic> upload(
      String path, String field, List<int> bytes, String filename) async {
    final req =
        http.MultipartRequest('POST', Uri.parse('${ApiConfig.baseUrl}$path'))
          ..headers.addAll({
            'Accept': 'application/json',
            if (token != null) 'Authorization': 'Bearer $token',
          })
          ..files.add(
              http.MultipartFile.fromBytes(field, bytes, filename: filename));

    late http.Response res;
    try {
      res = await http.Response.fromStream(await _http.send(req));
    } catch (_) {
      throw ApiException('Cannot reach the server.');
    }

    dynamic data;
    try {
      data = res.body.isEmpty ? null : jsonDecode(res.body);
    } catch (_) {}

    if (res.statusCode >= 200 && res.statusCode < 300) return data;

    var message = 'Something went wrong (${res.statusCode}).';
    if (data is Map) {
      if (data['message'] is String) message = data['message'] as String;
      if (data['errors'] is Map && (data['errors'] as Map).isNotEmpty) {
        final first = (data['errors'] as Map).values.first;
        if (first is List && first.isNotEmpty) message = '${first.first}';
      }
    }
    throw ApiException(message, status: res.statusCode);
  }
}