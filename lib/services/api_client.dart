import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:myportofolio_mobile/config.dart';
import 'package:myportofolio_mobile/models/experience.dart';

class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiClient {
  ApiClient({http.Client? client, String? baseUrl})
    : baseUrl = baseUrl ?? apiBaseUrl,
      _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  Uri _uri(String path) =>
      Uri.parse('${baseUrl.replaceFirst(RegExp(r'/$'), '')}$path');

  // GET: Mengambil daftar Experience dari Django
  Future<List<Experience>> getExperiences() async {
    final response = await _client.get(
      _uri('/api/v1/experiences/'),
      headers: {'Accept': 'application/json'},
    );

    _ensureSuccess(response);

    final decoded = jsonDecode(response.body);
    final items = decoded is Map<String, dynamic>
        ? decoded['results']
        : decoded;
    if (items is! List) {
      throw const FormatException('Format daftar Experience tidak valid');
    }

    return items
        .map((item) => Experience.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  // POST: Menambahkan Experience baru
  Future<Experience> createExperience(
    Experience experience, {
    required String token,
  }) async {
    if (token.trim().isEmpty) {
      throw const ApiException(401, 'Login required');
    }
    final response = await _client.post(
      _uri('/api/v1/experiences/'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Token $token',
      },
      body: jsonEncode(experience.toJson()),
    );

    _ensureSuccess(response);

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;

    return Experience.fromJson(decoded);
  }

  // POST: Mendapatkan token login dari Django
  Future<String> obtainToken(String username, String password) async {
    final response = await _client.post(
      _uri('/api/token/'),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'username': username, 'password': password}),
    );

    _ensureSuccess(response);

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;

    return decoded['token'] as String;
  }

  // Memeriksa status response HTTP
  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }

    throw ApiException(response.statusCode, response.body);
  }

  void dispose() {
    _client.close();
  }
}
