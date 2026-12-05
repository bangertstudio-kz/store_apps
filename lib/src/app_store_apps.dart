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

  /// The apps of the developer behind [developerLink], named and priced for
  /// [locale] (`ru_RU`, `en-US`; in Flutter
  /// `Localizations.localeOf(context).toString()`).
  Future<List<StoreApp>> fetch(String developerLink, {String? locale}) async {
    final uri = Uri.https('itunes.apple.com', '/lookup', {
      'id': developerIdFrom(developerLink),
      'entity': 'software',
      ...localeParams(locale),
    });
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw StoreAppsException(response.statusCode);
    }
    final results =
        (jsonDecode(utf8.decode(response.bodyBytes)) as Map)['results'] as List;
    return [
      for (final result in results.cast<Map<String, dynamic>>())
        if (result['wrapperType'] == 'software') StoreApp.fromJson(result),
    ];
  }
}
