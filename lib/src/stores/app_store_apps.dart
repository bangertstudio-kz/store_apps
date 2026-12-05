import 'dart:convert';

import 'package:http/http.dart' as http;

import '../store_app.dart';
import '../store_apps.dart';

/// A developer's apps on the App Store, from Apple's lookup API.
final class AppStoreApps implements StoreApps {
  /// [developerId] is the number after `id` in the developer page link
  /// (`apps.apple.com/developer/name/id1846373569`).
  AppStoreApps(this.developerId, {http.Client? client})
    : _client = client ?? http.Client();

  final int developerId;
  final http.Client _client;

  /// [language] (`'ru'`, `'zh_cn'`): see the README for the ones Apple
  /// translates; omitted or untranslated, the texts come in English. Prices
  /// are those of the US store. An unknown language gets a 400.
  @override
  Future<List<StoreApp>> fetch({String? language}) async {
    final uri = Uri.https('itunes.apple.com', '/lookup', {
      'id': '$developerId',
      'entity': 'software',
      'lang': ?language,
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
        if (result['wrapperType'] == 'software') ?_appFrom(result),
    ];
  }

  /// One `software` result; null when a field is missing, so one odd entry
  /// doesn't lose the list.
  static StoreApp? _appFrom(Map<String, dynamic> json) {
    try {
      return StoreApp(
        id: '${json['trackId'] as int}',
        bundleId: json['bundleId'] as String,
        name: json['trackName'] as String,
        iconUrl: (json['artworkUrl512'] ?? json['artworkUrl100']) as String,
        storeUrl: json['trackViewUrl'] as String,
        genre: json['primaryGenreName'] as String,
        price: json['formattedPrice'] as String,
        rating: (json['averageUserRating'] as num?)?.toDouble(),
        ratingCount: json['userRatingCount'] as int?,
      );
    } on TypeError {
      return null;
    }
  }
}
