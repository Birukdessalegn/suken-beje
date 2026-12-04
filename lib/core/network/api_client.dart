import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suken_beje/config/localization/locale_provider.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

abstract final class ApiConfig {
  /// Override at build time with:
  /// `--dart-define=API_BASE_URL=https://api.yourdomain.com/api`
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.sukenbeje.com/api',
  );
}

final apiClientProvider = Provider<ApiClient>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final client = ApiClient(prefs: prefs);
  ref.onDispose(client.dispose);
  return client;
});

class ApiClient {
  ApiClient({
    required SharedPreferences prefs,
    http.Client? httpClient,
    String? baseUrl,
  })  : _prefs = prefs,
        _http = httpClient ?? http.Client(),
        _baseUrl = (baseUrl ?? ApiConfig.baseUrl).replaceAll(RegExp(r'/$'), '');

  static const String _tokenKey = 'suken_beje_jwt_token_v1';
  static const String _uidKey = 'suken_beje_uid_v1';

  final SharedPreferences _prefs;
  final http.Client _http;
  final String _baseUrl;

  final StreamController<String?> _authController =
      StreamController<String?>.broadcast();
  final StreamController<String> _refreshController =
      StreamController<String>.broadcast();

  String? get token => _prefs.getString(_tokenKey);
  String? get currentUid => _prefs.getString(_uidKey);

  Stream<String?> get authStateChanges async* {
    yield currentUid;
    yield* _authController.stream;
  }

  /// Notifies active stream watchers for a given topic (e.g. `products`, `sales`).
  void notifyChanged(String topic) {
    if (!_refreshController.isClosed) {
      _refreshController.add(topic);
    }
  }

  /// Creates a reactive stream that fetches immediately, re-fetches whenever
  /// [topic] changes locally, and optionally polls on [pollInterval].
  Stream<T> watchTopic<T>(
    String topic,
    Future<T> Function() loader, {
    Duration pollInterval = const Duration(seconds: 30),
  }) {
    late StreamController<T> controller;
    Timer? timer;
    StreamSubscription<String>? sub;

    Future<void> emit() async {
      if (controller.isClosed) return;
      try {
        final data = await loader();
        if (!controller.isClosed) controller.add(data);
      } catch (e, st) {
        if (!controller.isClosed) controller.addError(e, st);
      }
    }

    controller = StreamController<T>(
      onListen: () {
        emit();
        sub = _refreshController.stream
            .where((t) => t == topic)
            .listen((_) => emit());
        timer = Timer.periodic(pollInterval, (_) => emit());
      },
      onCancel: () {
        timer?.cancel();
        sub?.cancel();
      },
    );

    return controller.stream;
  }

  Future<void> saveSession({required String token, required String uid}) async {
    await _prefs.setString(_tokenKey, token);
    await _prefs.setString(_uidKey, uid);
    if (!_authController.isClosed) {
      _authController.add(uid);
    }
  }

  Future<void> clearSession() async {
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_uidKey);
    if (!_authController.isClosed) {
      _authController.add(null);
    }
  }

  Map<String, String> _headers({bool includeJson = true}) {
    final t = token;
    return {
      if (includeJson) 'Content-Type': 'application/json',
      if (t != null && t.isNotEmpty) 'Authorization': 'Bearer $t',
    };
  }

  Uri _uri(String path, [Map<String, String>? queryParams]) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$_baseUrl$normalizedPath').replace(
      queryParameters: queryParams == null || queryParams.isEmpty
          ? null
          : queryParams,
    );
  }

  Future<dynamic> get(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    try {
      final res = await _http.get(
        _uri(path, queryParameters),
        headers: _headers(includeJson: false),
      );
      return _decodeResponse(res);
    } on SocketException {
      throw const ApiException(
        'No internet connection. Please check your network and try again.',
      );
    }
  }

  Future<dynamic> post(String path, {Object? body}) async {
    try {
      final res = await _http.post(
        _uri(path),
        headers: _headers(),
        body: body == null ? null : jsonEncode(body),
      );
      return _decodeResponse(res);
    } on SocketException {
      throw const ApiException(
        'No internet connection. Please check your network and try again.',
      );
    }
  }

  Future<dynamic> put(String path, {Object? body}) async {
    try {
      final res = await _http.put(
        _uri(path),
        headers: _headers(),
        body: body == null ? null : jsonEncode(body),
      );
      return _decodeResponse(res);
    } on SocketException {
      throw const ApiException(
        'No internet connection. Please check your network and try again.',
      );
    }
  }

  Future<dynamic> delete(String path) async {
    try {
      final res = await _http.delete(
        _uri(path),
        headers: _headers(includeJson: false),
      );
      return _decodeResponse(res);
    } on SocketException {
      throw const ApiException(
        'No internet connection. Please check your network and try again.',
      );
    }
  }

  Future<String> uploadImage(
    String path, {
    required List<int> bytes,
    required String fileName,
  }) async {
    try {
      final req = http.MultipartRequest('POST', _uri(path));
      req.headers.addAll(_headers(includeJson: false));
      req.files.add(
        http.MultipartFile.fromBytes('image', bytes, filename: fileName),
      );
      final streamed = await _http.send(req);
      final res = await http.Response.fromStream(streamed);
      final decoded = _decodeResponse(res) as Map<String, dynamic>;
      return decoded['url'] as String;
    } on SocketException {
      throw const ApiException(
        'No internet connection. Please check your network and try again.',
      );
    }
  }

  dynamic _decodeResponse(http.Response res) {
    final bodyText = res.body.trim();
    dynamic data;
    if (bodyText.isNotEmpty) {
      try {
        data = jsonDecode(bodyText);
      } catch (_) {
        data = bodyText;
      }
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return data;
    }

    final message = data is Map && data['error'] != null
        ? data['error'].toString()
        : 'Request failed (${res.statusCode}). Please try again.';
    throw ApiException(message, statusCode: res.statusCode);
  }

  void dispose() {
    _authController.close();
    _refreshController.close();
    _http.close();
  }
}
