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

/// Lookup `country` and `lang` for a locale such as `ru_RU`, `en-US` or
/// `zh_Hans_CN`. Script codes are dropped (Apple rejects them). Without a
/// region only `lang` is sent: a language code is no country (`en`), or the
/// wrong one (`sv` is El Salvador), so the storefront stays Apple's default.
Map<String, String> localeParams(String? locale) {
  if (locale == null || locale.isEmpty) return const {};
  final parts = [
    for (final part in locale.toLowerCase().split(RegExp('[-_]')))
      if (part.length != 4) part,
  ];
  if (parts.length < 2) return {'lang': parts.first};
  return {'country': parts.last, 'lang': '${parts.first}_${parts.last}'};
}
