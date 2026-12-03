import 'dart:convert';

import 'package:curator/core/api/api_client.dart';
import 'package:curator/core/api/api_exception.dart';
import 'package:curator/features/exhibition/http_placement_repository.dart';
import 'package:curator/features/exhibition/placement.dart';
import 'package:curator/features/exhibition/room.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

HttpPlacementRepository repoWith(MockClient client) {
  return HttpPlacementRepository(
    ApiClient(client, host: 'exhibit.test'),
    path: '/api/v1/placements',
  );
}

final draft = Placement(
  id: '',
  title: 'Wave',
  room: Room.annex,
  position: 2,
  installOn: DateTime(2026, 12, 8),
);

void main() {
  test('create POSTs JSON without an id and returns the server item', () async {
    http.Request? sent;
    final repo = repoWith(
      MockClient((request) async {
        sent = request;
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        body['id'] = '12';
        return http.Response(jsonEncode(body), 201);
      }),
    );

    final created = await repo.create(draft);

    expect(sent?.method, 'POST');
    expect(sent?.url.path, '/api/v1/placements');
    expect(sent?.headers['Content-Type'], startsWith('application/json'));
    expect(sent?.body, isNot(contains('"id"')));
    expect(created.id, '12');
    expect(created.title, 'Wave');
  });

  test('update PUTs to the id of the placement', () async {
    http.Request? sent;
    final repo = repoWith(
      MockClient((request) async {
        sent = request;
        return http.Response(request.body, 200);
      }),
    );

    final saved = await repo.update(draft.copyWith(id: '12', hung: true));

    expect(sent?.method, 'PUT');
    expect(sent?.url.path, '/api/v1/placements/12');
    expect(saved.hung, true);
  });

  test('delete sends DELETE and accepts 204', () async {
    http.Request? sent;
    final repo = repoWith(
      MockClient((request) async {
        sent = request;
        return http.Response('', 204);
      }),
    );

    await repo.delete('12');

    expect(sent?.method, 'DELETE');
    expect(sent?.url.path, '/api/v1/placements/12');
  });

  test('a placement with a broken day → BadResponseException', () async {
    final repo = repoWith(
      MockClient(
        (request) async => http.Response(
          '[{"id":"1","title":"Wave","room":"annex","position":2,'
          '"installOn":"tomorrow","hung":false}]',
          200,
        ),
      ),
    );

    await expectLater(repo.getAll(), throwsA(isA<BadResponseException>()));
  });
}
