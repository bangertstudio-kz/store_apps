/// The developer id in an App Store developer link
/// (`https://apps.apple.com/ru/developer/name/id284417353`), or a bare id.
String developerIdFrom(String linkOrId) {
  final trimmed = linkOrId.trim();
  if (RegExp(r'^\d+$').hasMatch(trimmed)) return trimmed;
  final match = RegExp(r'/id(\d+)')
      .firstMatch(Uri.tryParse(trimmed)?.path ?? '');
  if (match == null) {
    throw ArgumentError.value(
      linkOrId,
      'linkOrId',
      'No App Store developer id',
    );
  }
  return match.group(1)!;
}

/// Lookup `country` and `lang` for a locale such as `ru_RU` or `en-US`.
/// Without a region the language code stands for the country.
Map<String, String> localeParams(String? locale) {
  if (locale == null || locale.isEmpty) return const {};
  final parts = locale.toLowerCase().split(RegExp('[-_]'));
  return {'country': parts.last, 'lang': parts.join('_')};
}
