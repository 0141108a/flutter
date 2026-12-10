import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  factory ApiClient(
    http.Client client, {
    required String host,
    required SecureStore store,
    bool authenticated = true,
    Duration timeout = const Duration(seconds: 10),
    // https everywhere, except a local mock server in debug (brief section
    // 2: emulator reaches the laptop at 10.0.2.2 over http, debug only).
    String scheme = 'https',
    int? port,
  }) {
    if (scheme != 'https' && scheme != 'http') {
      throw ArgumentError.value(scheme, 'scheme', 'expected http or https');
    }
    return ApiClient._(
      client,
      host,
      store,
      authenticated,
      timeout,
      scheme,
      port,
    );
  }

  ApiClient._(
    this._client,
    this.host,
    this._store,
    this.authenticated,
    this._timeout,
    this._scheme,
    this._port,
  );

  factory ApiClient.live({
    required String host,
    required SecureStore store,
    bool authenticated = true,
    String scheme = 'https',
    int? port,
  }) => ApiClient(
    http.Client(),
    host: host,
    store: store,
    authenticated: authenticated,
    scheme: scheme,
    port: port,
  );

  final http.Client _client;
  final String host;
  final SecureStore _store;
  final String _scheme;
  final int? _port;

  final bool authenticated;
  final Duration _timeout;

  Future<Object?> get(String path, {Map<String, String>? query}) =>
      _request('GET', path, query: query);

  Future<Object?> post(String path, Object body, {Set<int>? expect}) =>
      _request('POST', path, body: body, expect: expect);

  Future<Object?> put(String path, Object body, {Set<int>? expect}) =>
      _request('PUT', path, body: body, expect: expect);

  Future<void> delete(String path, {Set<int>? expect}) =>
      _request('DELETE', path, expect: expect);

  Future<Object?> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    Set<int>? expect,
  }) async {
    final uri = Uri(
      scheme: _scheme,
      host: host,
      port: _port,
      path: path,
      queryParameters: query,
    );
    final token = authenticated ? await _store.readToken() : null;
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    final timer = Stopwatch()..start();
    final response = await _send(method, uri, headers, body);
    if (kDebugMode) {
      log(
        '$method $path -> ${response.statusCode} (${timer.elapsedMilliseconds} ms)',
        name: 'api',
      );
    }
    _check(response);
    if (expect != null && !expect.contains(response.statusCode)) {
      throw BadResponseException(
        'Unexpected status ${response.statusCode} for $method $path',
      );
    }
    return _decode(response);
  }

  Future<http.Response> _send(
    String method,
    Uri uri,
    Map<String, String> headers,
    Object? body,
  ) async {
    final request = http.Request(method, uri)..headers.addAll(headers);
    if (body != null) {
      request.body = jsonEncode(body);
    }
    try {
      final streamed = await _client.send(request).timeout(_timeout);
      return await http.Response.fromStream(streamed).timeout(_timeout);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
  }

  void _check(http.Response response) {
    final status = response.statusCode;
    if (status >= 200 && status < 300) {
      return;
    }
    if (status == 401) {
      throw const UnauthorizedException();
    }
    if (status == 404) {
      throw const NotFoundException();
    }
    if (status >= 500) {
      throw ServerException(status);
    }
    throw BadRequestException(status);
  }

  Object? _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) {
      return null;
    }
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException catch (e) {
      throw BadResponseException('Invalid JSON: ${e.message}');
    }
  }
}
