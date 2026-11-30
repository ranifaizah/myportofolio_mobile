import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  final data = <String, dynamic>{
    'id': 1,
    'title': 'Research',
    'description': 'Study',
    'category': 'research',
    'started_at': '2026-01-01',
  };

  test('Model defaults and server-only fields', () {
    final item = Experience.fromJson(data);
    expect(item.id, '1');
    expect(item.starCount, 0);
    expect(item.isStarred, false);
    expect(item.toJson().containsKey('id'), false);
    expect(item.toJson()['started_at'], '2026-01-01');
  });

  test('Public GET parses paginated response', () async {
    final api = ApiClient(
      baseUrl: 'https://example.com/',
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/experiences/');
        expect(request.headers['authorization'], isNull);
        return http.Response(
          jsonEncode({
            'results': [data],
          }),
          200,
        );
      }),
    );
    addTearDown(api.dispose);
    expect((await api.getExperiences()).single.title, 'Research');
  });

  test('POST sends token and omits server ID', () async {
    final api = ApiClient(
      baseUrl: 'https://example.com',
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/v1/experiences/');
        expect(request.headers['authorization'], 'Token test-key');
        expect(jsonDecode(request.body).containsKey('id'), false);
        return http.Response(jsonEncode(data), 201);
      }),
    );
    addTearDown(api.dispose);
    expect(
      (await api.createExperience(
        Experience.fromJson(data),
        token: 'test-key',
      )).id,
      '1',
    );
  });

  test('POST propagates HTTP 401', () async {
    final api = ApiClient(
      baseUrl: 'https://example.com',
      client: MockClient((_) async => http.Response('Unauthorized', 401)),
    );
    addTearDown(api.dispose);
    await expectLater(
      api.createExperience(Experience.fromJson(data), token: 'expired'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 401)),
    );
  });
}
