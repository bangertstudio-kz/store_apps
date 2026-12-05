# store_apps

A developer's App Store apps as data models, for an "our other apps" screen.
No UI: draw it yourself.

```dart
final apps = await AppStoreApps().fetch(
  'https://apps.apple.com/developer/your-name/id123456789',
  locale: Localizations.localeOf(context).toString(), // 'ru_RU', 'en-US'
);
// apps: List<StoreApp> — name, iconUrl, storeUrl, price, rating, ...
```

Pass a locale with a region (`kk_KZ`, not `kk`): without one the language
code is used as the storefront country.
