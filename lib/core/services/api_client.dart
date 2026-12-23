import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({
    required String baseUrl,
    String? initialToken,
    http.Client? httpClient,
  })  : _baseUrl = AppConfig.normalizeBaseUrl(baseUrl),
        _token = initialToken,
        _http = httpClient ?? http.Client();

  String _baseUrl;
  String? _token;
  final http.Client _http;

  String get baseUrl => _baseUrl;
  String? get token => _token;

  void updateBaseUrl(String value) {
    _baseUrl = AppConfig.normalizeBaseUrl(value);
  }

  void updateToken(String? value) {
    _token = value;
  }

  Map<String, String> _headers() {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_token != null && _token!.isNotEmpty) {
      headers['auth-token'] = _token!;
    }
    return headers;
  }

  Uri _uri(String path, [Map<String, String>? query]) {
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$_baseUrl$cleanPath').replace(queryParameters: query);
  }

  Future<Map<String, dynamic>> getJson(String path, {Map<String, String>? query}) async {
    final response = await _http
        .get(_uri(path, query), headers: _headers())
        .timeout(const Duration(seconds: 15));
    return _decode(response);
  }

  Future<Map<String, dynamic>> postJson(String path, Map<String, dynamic> body) async {
    final response = await _http
        .post(_uri(path), headers: _headers(), body: jsonEncode(body))
        .timeout(const Duration(seconds: 15));
    return _decode(response);
  }

  Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic> data = const {};
    if (response.body.isNotEmpty) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        data = decoded;
      }
    }
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }
    final detail = (data['detail'] ?? data['message'] ?? 'Request failed (${response.statusCode}).').toString();
    throw ApiException(detail, statusCode: response.statusCode);
  }
}
