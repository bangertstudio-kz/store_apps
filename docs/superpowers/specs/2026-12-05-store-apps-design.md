# store_apps — design

## Intent
A package that, given a developer's App Store id, returns that developer's
apps as data models, so an app can show "our other apps" in its own UI.
Starting with the App Store only.

## Goals
- `AppStoreApps().fetch(developerId, language: ...)`, `language` optional → `List<StoreApp>`.
- Only the text language is passed (optional); the store is Apple's default (US).
- Works anywhere Dart runs, web included (Apple's lookup sends
  `access-control-allow-origin: *`, checked).

## Non-goals (for now)
Google Play, Microsoft Store, RuStore, Huawei AppGallery (planned, each a
new `StoreApps` implementation), any UI/widgets, caching, publishing to pub.dev.

## Approaches
1. **Official iTunes lookup API** (`itunes.apple.com/lookup?id=<dev>&entity=software&country=..&lang=..`) — chosen: public, stable, JSON, CORS-enabled.
2. Scraping the apps.apple.com developer page — fragile, rejected.
3. Hand-maintained JSON list — no automation, defeats the purpose.

## Design
- Pure Dart package, sole dependency `http`; `http.Client` injectable for tests.
- The developer passes the numeric developer id (from their App Store page
  link); no link parsing.
- `language` is passed straight through as Apple's `lang`. Without a country
  Apple translates only into the US store's languages (README lists them);
  other valid codes come back in English, unknown ones get a 400.
- A result missing a field is skipped; a body without `results` throws
  `FormatException`.
- `StoreApp`: `id`, `bundleId`, `name`, `iconUrl`, `storeUrl`, `genre`,
  `price` (formatted, e.g. "Бесплатно"), `rating`, `ratingCount`
  (nullable when an app has no ratings).
- HTTP non-200 → exception with status. Excluding the current app is left
  to the caller (`where`).

## Checks
Parsing test on a recorded Apple response.

## Structure (open for more stores)
- `StoreApp`: one store-agnostic model; `id` is a String (store ids differ in kind).
- `StoreApps`: interface, `Future<List<StoreApp>> fetch({String? language})`.
  Store-specific inputs (developer id) go to each implementation's constructor,
  so the interface stays the same for every store.
- `AppStoreApps(int developerId, {http.Client? client}) implements StoreApps`
  in `lib/src/stores/`, mapping Apple's JSON itself (the model knows no format).
