import 'dart:io';
import 'dart:ui';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:store_apps/store_apps.dart';
import 'package:flutter_test/flutter_test.dart';

const _developerId = 284417353;

void main() {
  final fixture = File('test/fixtures/lookup.json').readAsStringSync();

  http.Response ok(String body) => http.Response(
    body,
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  test('parses the developer apps', () async {
    final apps = await AppStoreApps(
      client: MockClient((_) async => ok(fixture)),
    ).fetch(_developerId);

    expect(apps, hasLength(3));
    expect(apps.first.name, isNotEmpty);
    expect(apps.first.bundleId, isNotEmpty);
    expect(apps.first.storeUrl, startsWith('https://apps.apple.com/'));
    expect(apps.first.rating, isNotNull);
    expect(apps.last.rating, isNull);
    expect(apps.last.ratingCount, isNull);
  });

  test('sends id, entity and the locale country and language', () async {
    final uris = <Uri>[];
    final client = MockClient((request) async {
      uris.add(request.url);
      return ok(fixture);
    });

    await AppStoreApps(client: client)
        .fetch(_developerId, locale: const Locale('ru', 'RU'));
    await AppStoreApps(client: client).fetch(_developerId);

    expect(uris[0].queryParameters, {
      'id': '284417353',
      'entity': 'software',
      'country': 'RU',
      'lang': 'ru',
    });
    expect(uris[1].queryParameters, {'id': '284417353', 'entity': 'software'});
  });

  test('a developer without apps gives an empty list', () async {
    final client = MockClient(
      (_) async => ok('{"resultCount":1,"results":[{"wrapperType":"artist"}]}'),
    );
    expect(await AppStoreApps(client: client).fetch(_developerId), isEmpty);
  });

  test('a failed response throws with its status', () {
    final client = MockClient((_) async => http.Response('', 503));
    expect(
      AppStoreApps(client: client).fetch(_developerId),
      throwsA(
        isA<StoreAppsException>().having(
          (e) => e.statusCode,
          'statusCode',
          503,
        ),
      ),
    );
  });

  test('a result missing fields is skipped, not fatal', () async {
    final client = MockClient(
      (_) async =>
          ok('{"results":[{"wrapperType":"software","trackName":"x"}]}'),
    );
    expect(await AppStoreApps(client: client).fetch(_developerId), isEmpty);
  });

  test('a body without results throws a FormatException', () {
    final client = MockClient((_) async => ok('{"errorMessage":"x"}'));
    expect(
      AppStoreApps(client: client).fetch(_developerId),
      throwsFormatException,
    );
  });
}
