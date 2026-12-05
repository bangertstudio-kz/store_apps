# store_apps

A developer's App Store apps as data models, for an "our other apps" screen.
No UI: draw it yourself.

```dart
// apps.apple.com/developer/your-name/id123456789 → 123456789
final apps = await AppStoreApps().fetch(
  123456789,
  // Country picks the store (and prices), language the names.
  locale: Localizations.localeOf(context),
);
// apps: List<StoreApp> — name, iconUrl, storeUrl, price, rating, ...
```

Without a locale, or with one that has no country, Apple's default (US)
store is used.
