import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(this._client, {required this.host, this.store});

  // the real client; tests pass a MockClient to the constructor above
  ApiClient.live({required String host, SecureStore? store})
    : this(http.Client(), host: host, store: store);

  final http.Client _client;
  final String host;
  final SecureStore? store;

  static const timeout = Duration(seconds: 10);

  Future<Map<String, String>> _headers() async {
    final headers = {'Accept': 'application/json'};
    final token = await store?.readToken();
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<dynamic> get(Uri uri) async {
    final headers = await _headers();
    final r = await _send(() => _client.get(uri, headers: headers));
    _check(r);
    return _decode(r);
  }

  Future<dynamic> post(Uri uri, Map<String, dynamic> body) async {
    final headers = await _headers();
    headers['Content-Type'] = 'application/json';
    final r = await _send(
      () => _client.post(uri, headers: headers, body: jsonEncode(body)),
    );
    _check(r);
    if (r.statusCode != 201) {
      throw BadResponseException('create: expected 201, got ${r.statusCode}');
    }
    return _decode(r);
  }

  Future<dynamic> put(Uri uri, Map<String, dynamic> body) async {
    final headers = await _headers();
    headers['Content-Type'] = 'application/json';
    final r = await _send(
      () => _client.put(uri, headers: headers, body: jsonEncode(body)),
    );
    _check(r);
    return _decode(r);
  }

  Future<void> delete(Uri uri) async {
    final headers = await _headers();
    final r = await _send(() => _client.delete(uri, headers: headers));
    _check(r);
    if (r.statusCode != 200 && r.statusCode != 204) {
      throw BadResponseException('delete: unexpected ${r.statusCode}');
    }
  }

  Future<http.Response> _send(Future<http.Response> Function() call) async {
    final watch = Stopwatch()..start();
    try {
      final r = await call().timeout(timeout);
      if (kDebugMode) {
        log(
          '${r.request?.method} ${r.request?.url.path} → ${r.statusCode} '
          'in ${watch.elapsedMilliseconds} ms',
          name: 'api',
        );
      }
      return r;
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
  }

  void _check(http.Response r) {
    final status = r.statusCode;
    if (status == 401) throw const UnauthorizedException();
    if (status == 404) throw const NotFoundException();
    if (status >= 500) throw ServerException(status);
    if (status >= 400) throw RequestRejectedException(status);
    if (status < 200 || status >= 300) {
      throw BadResponseException('unexpected status $status');
    }
  }

  dynamic _decode(http.Response r) {
    try {
      return jsonDecode(r.body);
    } on FormatException catch (e) {
      throw BadResponseException('not JSON: ${e.message}');
    }
  }
}
