# store_apps

A developer's App Store apps as data models, for an "our other apps" screen.
No UI: draw it yourself.

```dart
// apps.apple.com/developer/your-name/id123456789 → 123456789
final apps = await AppStoreApps().fetch(
  123456789,
  country: locale.countryCode, // 'RU': the store, so the prices
  language: locale.languageCode, // 'ru': the names
);
// apps: List<StoreApp> — name, iconUrl, storeUrl, price, rating, ...
```

Without a country Apple's default (US) store is used.
