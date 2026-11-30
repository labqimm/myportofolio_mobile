import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

/// Tugas 9: unit test bagian Education dengan MockClient.
void main() {
  const baseUrl = 'http://test.local';

  final sample = {
    'id': 3,
    'institution': 'Universitas Indonesia',
    'level': 's1',
    'level_display': 'S1',
    'major': 'Ilmu Komputer',
    'start_year': 2025,
    'end_year': null,
    'is_ongoing': true,
    'star_count': 2,
    'is_starred': false,
    'starred_by_names': '',
  };

  group('Education model', () {
    test('fromJson membaca field snake_case dan end_year null', () {
      final education = Education.fromJson(sample);
      expect(education.id, 3);
      expect(education.startYear, 2025);
      expect(education.endYear, isNull);
      expect(education.isOngoing, isTrue);
      expect(education.levelLabel, 'S1');
      expect(education.period, '2025 – sekarang');
    });

    test('toJson hanya berisi field yang boleh ditulis klien', () {
      final json = Education.fromJson(sample).toJson();
      expect(
        json.keys,
        unorderedEquals([
          'institution',
          'level',
          'major',
          'start_year',
          'end_year',
        ]),
      );
    });
  });

  group('ApiClient Education', () {
    test('getEducations publik dan meneruskan pencarian ?q=', () async {
      final mock = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/education/');
        expect(request.url.queryParameters['q'], 'indonesia');
        expect(request.headers.containsKey('Authorization'), isFalse);
        return http.Response(jsonEncode([sample]), 200);
      });
      final api = ApiClient(client: mock, baseUrl: baseUrl);

      final result = await api.getEducations(query: ' indonesia ');
      expect(result.single.institution, 'Universitas Indonesia');
    });

    test('createEducation mengirim token dan body tanpa id', () async {
      final mock = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.headers['Authorization'], 'Token abc123');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['level'], 'sma');
        expect(body.containsKey('id'), isFalse);
        return http.Response(
          jsonEncode({...sample, 'level': 'sma', 'id': 9}),
          201,
        );
      });
      final api = ApiClient(client: mock, baseUrl: baseUrl);

      final created = await api.createEducation(
        const Education(
          institution: 'SMA Negeri 11 Kota Bekasi',
          level: 'sma',
          startYear: 2022,
          endYear: 2025,
        ),
        token: 'abc123',
      );
      expect(created.id, 9);
    });

    test('createEducation tanpa izin melempar ApiException 403', () async {
      final mock = MockClient(
        (request) async => http.Response('{"detail":"Forbidden"}', 403),
      );
      final api = ApiClient(client: mock, baseUrl: baseUrl);

      await expectLater(
        api.createEducation(
          const Education(institution: 'X', level: 's1', startYear: 2020),
          token: 'user-biasa',
        ),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 403),
        ),
      );
    });

    test('deleteEducation memanggil DELETE /education/<id>/', () async {
      final mock = MockClient((request) async {
        expect(request.method, 'DELETE');
        expect(request.url.path, '/api/v1/education/3/');
        expect(request.headers['Authorization'], 'Token abc123');
        return http.Response('', 204);
      });
      final api = ApiClient(client: mock, baseUrl: baseUrl);

      await api.deleteEducation(3, token: 'abc123');
    });
  });
}
