# Store Apps

<div align="center">
  <a href="https://pub.dev/packages/store_apps">
    <img src="https://img.shields.io/pub/v/store_apps?label=Pub&logo=dart" alt="Pub Package" />
  </a>
  <a href="https://pub.dev/packages/store_apps">
    <img src="https://img.shields.io/pub/likes/store_apps?style=flat&logo=dart&label=Likes" alt="Pub Likes" />
  </a>
  <a href="https://pub.dev/packages/store_apps/score">
    <img src="https://img.shields.io/pub/points/store_apps?label=Score&logo=dart" alt="Pub Score" />
  </a>
  <a href="https://github.com/bangertstudio-kz/store_apps">
    <img src="https://img.shields.io/github/stars/bangertstudio-kz/store_apps?style=flat&logo=github&colorB=deeppink&label=Stars" alt="Star on Github" />
  </a>
  <a href="https://github.com/bangertstudio-kz/store_apps/actions/workflows/checkout.yml">
    <img src="https://github.com/bangertstudio-kz/store_apps/actions/workflows/checkout.yml/badge.svg" alt="Build Status" />
  </a>
  <a href="https://github.com/bangertstudio-kz/store_apps/blob/HEAD/LICENSE">
    <img src="https://img.shields.io/github/license/bangertstudio-kz/store_apps?label=License&color=red&logo=Leanpub" alt="License" />
  </a>
  <a href="https://pub.dev/packages/store_apps">
    <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web%20%7C%20macOS%20%7C%20Windows%20%7C%20Linux-blue.svg?logo=dart" alt="Platform" />
  </a>
</div>

A pure Dart package that lists a developer's apps in app stores as plain data models, for an "our other apps" screen. It draws nothing: the UI is yours.

## Stores

- [x] **App Store** — `AppStoreApps`
- [ ] Google Play
- [ ] Microsoft Store
- [ ] RuStore
- [ ] Huawei AppGallery

Every store is a class of its own behind one interface, `StoreApps`, so adding one changes nothing that exists.

---

## Features

* **One call:** `AppStoreApps(developerId).fetch()` returns `List<StoreApp>`
* **One model for every store:** `StoreApp`
* **Official API:** Apple's public lookup API, no scraping, no key
* **Localized texts** with an optional `language`
* **Pure Dart:** Flutter (web included), servers and CLI tools

---

## Installation

Add the dependency in your `pubspec.yaml`:

```yaml
dependencies:
  store_apps: latest_version
```

Then run:

```bash
dart pub get
```

---

## Usage

The developer id is the number after `id` in your App Store developer page link:
`https://apps.apple.com/developer/alexander-bangert/id1846373569` → `1846373569`.

### Flutter

```dart
import 'package:flutter/material.dart';
import 'package:store_apps/store_apps.dart';
import 'package:url_launcher/url_launcher.dart';

class OurApps extends StatelessWidget {
  const OurApps({super.key});

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: AppStoreApps(1846373569).fetch(
      language: Localizations.localeOf(context).languageCode,
    ),
    builder: (context, snapshot) => Column(
      children: [
        for (final app in snapshot.data ?? <StoreApp>[])
          ListTile(
            leading: Image.network(app.iconUrl, width: 40),
            title: Text(app.name),
            subtitle: Text(app.genre),
            onTap: () => launchUrl(Uri.parse(app.storeUrl)),
          ),
      ],
    ),
  );
}
```

Create the future once (in `initState` or your state management) rather than in `build`, so a rebuild does not refetch.

Code that only shows apps can take any store as a `StoreApps`:

```dart
class OurAppsSection {
  OurAppsSection(this.store); // AppStoreApps(1846373569), later others

  final StoreApps store;

  Future<List<StoreApp>> load(String language) => store.fetch(language: language);
}
```

### Dart

```dart
import 'package:store_apps/store_apps.dart';

Future<void> main() async {
  final apps = await AppStoreApps(1846373569).fetch(language: 'ru');

  for (final app in apps) {
    print('${app.name} (${app.price}) — ${app.storeUrl}');
  }
}
```

---

## Languages

### App Store

`language` is optional. It translates the names, descriptions and the price label (`Free` → `Бесплатно`). The genre always comes in English, and prices are those of the US store.

Apple translates into these languages (checked against the live API):

| `language` | Language |
|---|---|
| `en` | English (default) |
| `ar` | Arabic |
| `es` | Spanish |
| `fr` | French |
| `ko` | Korean |
| `pt`, `pt_br` | Portuguese |
| `ru` | Russian |
| `vi` | Vietnamese |
| `zh_cn` | Chinese, Simplified |
| `zh_tw`, `zh` | Chinese, Traditional |

Any other valid language code (`de`, `ja`, `kk`, ...) is accepted and answered in English, so passing `Localizations.localeOf(context).languageCode` is safe. A code Apple does not know (`no`, `xx`) gets a 400, thrown as `StoreAppsException`.

---

## API Reference

### `StoreApps`

The interface every store implements.

| Member | Description |
|---|---|
| `Future<List<StoreApp>> fetch({String? language})` | The developer's apps, texts in `language` where the store has it |

### `AppStoreApps implements StoreApps`

| Member | Description |
|---|---|
| `AppStoreApps(int developerId, {http.Client? client})` | The developer id from the App Store link; an optional `http.Client`, e.g. a `MockClient` in tests |

### `StoreApp`

| Field | Type | Example |
|---|---|---|
| `id` | `String` | the app's id in its store, `6754636249` |
| `bundleId` | `String` | bundle id or package name, `com.bangert.emotiontracker` |
| `name` | `String` | `Equilibrium: AI Task Planner` |
| `iconUrl` | `String` | 512 px artwork |
| `storeUrl` | `String` | App Store page |
| `genre` | `String` | `Lifestyle` |
| `price` | `String` | `Free`, `Бесплатно` |
| `rating` | `double?` | `4.8`, `null` without ratings |
| `ratingCount` | `int?` | `120`, `null` without ratings |

### Errors

* `StoreAppsException` (with `statusCode`): the store answered with something other than 200.
* `FormatException`: the answer had no results list.
* Network errors (`ClientException`, `SocketException`) come through as they are.

A single result missing a field is skipped, so it never loses you the whole list.

---

## Adding a store

1. Create `lib/src/stores/<store>_apps.dart` with a `final class <Store>Apps implements StoreApps`. Its constructor takes what that store needs to find the developer (an id, a name) and an optional `http.Client`.
2. Map the store's answer to `StoreApp` inside that class: the model knows no store's format.
3. Export it from `lib/store_apps.dart`, tick it in [Stores](#stores) and add its languages to [Languages](#languages).
4. Test it with a recorded answer in `test/fixtures/` and a `MockClient`, as `test/stores/app_store_apps_test.dart` does.
