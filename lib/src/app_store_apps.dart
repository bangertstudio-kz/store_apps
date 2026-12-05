import 'dart:convert';

import 'package:http/http.dart' as http;

import 'lookup_query.dart';
import 'store_app.dart';

/// The lookup answered with something other than 200.
class StoreAppsException implements Exception {
  const StoreAppsException(this.statusCode);

  final int statusCode;

  @override
  String toString() =>
      'StoreAppsException: App Store lookup returned $statusCode';
}

/// Fetches a developer's apps from Apple's lookup API.
class AppStoreApps {
  AppStoreApps({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// The apps of developer [developerId] (the number after `id` in their
  /// App Store page link), named and priced for
  /// [locale] (`ru_RU`, `en-US`; in Flutter
  /// `Localizations.localeOf(context).toString()`).
  Future<List<StoreApp>> fetch(int developerId, {String? locale}) async {
    final uri = Uri.https('itunes.apple.com', '/lookup', {
      'id': '$developerId',
      'entity': 'software',
      ...localeParams(locale),
    });
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw StoreAppsException(response.statusCode);
    }
    final body = jsonDecode(utf8.decode(response.bodyBytes));
    final results = body is Map ? body['results'] : null;
    if (results is! List) {
      throw const FormatException('App Store lookup answered without results');
    }
    return [
      for (final result in results.whereType<Map<String, dynamic>>())
        if (result['wrapperType'] == 'software') ?_parse(result),
    ];
  }

  /// Null for a result missing a field, so one odd entry doesn't lose the list.
  static StoreApp? _parse(Map<String, dynamic> json) {
    try {
      return StoreApp.fromJson(json);
    } on TypeError {
      return null;
    }
  }
}
