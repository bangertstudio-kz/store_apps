# store_apps Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Pure Dart package: App Store developer link + locale → `List<StoreApp>`.

**Architecture:** One request to Apple's iTunes lookup API; the first result
(`wrapperType: "artist"`) is the developer, the rest (`wrapperType: "software"`)
become `StoreApp`s. Link/locale parsing are pure functions.

**Tech Stack:** Dart ^3.13, `http`, `test`, `lints`.

**Spec:** `docs/superpowers/specs/2026-12-05-store-apps-design.md`

## Global Constraints
- Package root `~/my_project/store_apps`, name `store_apps`, no Flutter dependency.
- Runtime dependency: `http` only. Dev: `test`, `lints`.
- Endpoint: `https://itunes.apple.com/lookup` with `id`, `entity=software`, optional `country`, `lang`.
- Public API exported from `lib/store_apps.dart` only.

## Review Focus
- Link with query/trailing slash (`.../id123?mt=8`, `.../id123/`) → still id `123`.
- Locale with `-` or `_` and any case (`en-US`, `ru_ru`) → `country=us`, `lang=en_us`.
- App with no ratings (fields absent in JSON) → `rating`/`ratingCount` null, no crash.
- Developer with zero apps (only the artist row) → empty list.
- Non-200 response → `StoreAppsException` carrying the status code.

---

### Task 1: Scaffold + link/locale parsing

**Files:**
- Create: `pubspec.yaml`, `analysis_options.yaml` (`include: package:lints/recommended.yaml`), `.gitignore` (`.dart_tool/`, `pubspec.lock` kept out — it's a library), `lib/store_apps.dart`, `lib/src/lookup_query.dart`
- Test: `test/lookup_query_test.dart`

**Interfaces:**
- Produces: `String developerIdFrom(String linkOrId)`; `Map<String, String> localeParams(String? locale)` (both in `lib/src/lookup_query.dart`, exported).

- [ ] **Step 1: Write failing tests**

```dart
expect(developerIdFrom('https://apps.apple.com/ru/developer/x/id284417353'), '284417353');
expect(developerIdFrom('https://apps.apple.com/us/developer/x/id284417353?mt=8'), '284417353');
expect(developerIdFrom('https://apps.apple.com/us/developer/x/id284417353/'), '284417353');
expect(developerIdFrom('284417353'), '284417353');
expect(() => developerIdFrom('https://example.com'), throwsArgumentError);
expect(localeParams('ru_RU'), {'country': 'ru', 'lang': 'ru_ru'});
expect(localeParams('en-US'), {'country': 'us', 'lang': 'en_us'});
expect(localeParams('ru'), {'country': 'ru', 'lang': 'ru'});
expect(localeParams(null), isEmpty);
```

- [ ] **Step 2:** `dart test` → FAIL (undefined functions).
- [ ] **Step 3:** Implement. Id: bare digits, else regex `/id(\d+)` on the URL path. Locale: split on `[-_]`, region (last part when 2+ parts) or language → `country`, parts joined by `_`, lowercased → `lang`.
- [ ] **Step 4:** `dart test && dart analyze` → all pass, no issues.
- [ ] **Step 5:** `git add -A && git commit -m "feat: link and locale parsing"`

### Task 2: StoreApp model + AppStoreApps.fetch

**Files:**
- Create: `lib/src/store_app.dart`, `lib/src/app_store_apps.dart`, `test/fixtures/lookup.json`, `README.md` (usage snippet from the spec)
- Test: `test/app_store_apps_test.dart`

**Interfaces:**
- Consumes: Task 1 functions.
- Produces:
  - `class StoreApp { final int id; final String bundleId, name, iconUrl, storeUrl, genre, price; final double? rating; final int? ratingCount; factory StoreApp.fromJson(Map<String, dynamic>) }`
    JSON keys: `trackId`, `bundleId`, `trackName`, `artworkUrl512` (fallback `artworkUrl100`), `trackViewUrl`, `primaryGenreName`, `formattedPrice`, `averageUserRating`, `userRatingCount`.
  - `class StoreAppsException implements Exception { final int statusCode; }`
  - `class AppStoreApps { AppStoreApps({http.Client? client}); Future<List<StoreApp>> fetch(String developerLink, {String? locale}); }`

- [ ] **Step 1: Record fixture** — `curl -s "https://itunes.apple.com/lookup?id=284417353&entity=software&limit=3&country=ru&lang=ru_ru" > test/fixtures/lookup.json`; hand-delete `averageUserRating`/`userRatingCount` from the last app (covers the no-ratings case).
- [ ] **Step 2: Write failing tests** (with `MockClient` from `package:http/testing.dart`)
  - `fetch` on the fixture returns 3 apps; first has non-empty `name`, `bundleId`, `storeUrl` starting `https://apps.apple.com/`; last has `rating == null && ratingCount == null`.
  - The request URI has `id=284417353`, `entity=software`, `country=ru`, `lang=ru_ru` when called with `locale: 'ru_RU'`, and neither `country` nor `lang` with no locale.
  - Response `{"resultCount":1,"results":[{"wrapperType":"artist"}]}` → empty list.
  - Status 503 → throws `StoreAppsException` with `statusCode == 503`.
- [ ] **Step 3:** `dart test` → FAIL.
- [ ] **Step 4:** Implement; keep only results with `wrapperType == 'software'`.
- [ ] **Step 5:** `dart test && dart analyze` → pass, no issues.
- [ ] **Step 6:** `git add -A && git commit -m "feat: fetch developer apps from App Store"`
