# store_apps — design

## Intent
A package that, given a developer's App Store id, returns that developer's
apps as data models, so an app can show "our other apps" in its own UI.
Starting with the App Store only.

## Goals
- `AppStoreApps().fetch(developerId, locale: ...)` → `List<StoreApp>`.
- Locale (storefront country + language) is passed by the developer, not
  parsed from the link.
- Works anywhere Dart runs, web included (Apple's lookup sends
  `access-control-allow-origin: *`, checked).

## Non-goals (for now)
Google Play, any UI/widgets, caching, publishing to pub.dev.

## Approaches
1. **Official iTunes lookup API** (`itunes.apple.com/lookup?id=<dev>&entity=software&country=..&lang=..`) — chosen: public, stable, JSON, CORS-enabled.
2. Scraping the apps.apple.com developer page — fragile, rejected.
3. Hand-maintained JSON list — no automation, defeats the purpose.

## Design
- Pure Dart package, sole dependency `http`; `http.Client` injectable for tests.
- The developer passes the numeric developer id (from their App Store page
  link) and the locale as separate parameters; no link parsing.
- `locale` is a string such as `'ru_RU'` / `'en-US'` (in Flutter:
  `Localizations.localeOf(context).toString()`), so the package needs no
  Flutter. Region → `country`, whole tag → `lang`.
  Script codes (`Hans`) are dropped. Locale without a region (`'ru'`) sends
  only `lang` (Apple's default US storefront, in that language) — a language
  code is no country (`en` → 400) or the wrong one (`sv` = El Salvador).
  Omitted locale → Apple's default.
- A result missing a field is skipped; a body without `results` throws
  `FormatException`.
- `StoreApp`: `id`, `bundleId`, `name`, `iconUrl`, `storeUrl`, `genre`,
  `price` (formatted, e.g. "Бесплатно"), `rating`, `ratingCount`
  (nullable when an app has no ratings).
- HTTP non-200 → exception with status. Excluding the current app is left
  to the caller (`where`).

## Checks
Parsing test on a recorded Apple response; locale parsing tests.
