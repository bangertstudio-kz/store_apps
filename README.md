# store_apps

A developer's App Store apps as data models, for an "our other apps" screen.
No UI: draw it yourself.

```dart
// apps.apple.com/developer/your-name/id123456789 → 123456789
final apps = await AppStoreApps().fetch(
  123456789,
  locale: Localizations.localeOf(context).toString(), // 'ru_RU', 'en-US'
);
// apps: List<StoreApp> — name, iconUrl, storeUrl, price, rating, ...
```

With a region (`ru_RU`) names and prices come from that country's store;
with only a language (`ru`) Apple's default (US) store is used, in that
language.
