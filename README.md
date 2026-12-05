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
  <a href="https://github.com/AlexHCJP/store_apps">
    <img src="https://img.shields.io/github/stars/AlexHCJP/store_apps?style=flat&logo=github&colorB=deeppink&label=Stars" alt="Star on Github" />
  </a>
  <a href="https://github.com/AlexHCJP/store_apps/actions/workflows/checkout.yml">
    <img src="https://github.com/AlexHCJP/store_apps/actions/workflows/checkout.yml/badge.svg" alt="Build Status" />
  </a>
  <a href="https://github.com/AlexHCJP/store_apps/blob/HEAD/LICENSE">
    <img src="https://img.shields.io/github/license/AlexHCJP/store_apps?label=License&color=red&logo=Leanpub" alt="License" />
  </a>
  <a href="https://pub.dev/packages/store_apps">
    <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web%20%7C%20macOS%20%7C%20Windows%20%7C%20Linux-blue.svg?logo=dart" alt="Platform" />
  </a>
</div>

A pure Dart package that lists a developer's App Store apps as plain data models, for an "our other apps" screen. It draws nothing: the UI is yours.

---

## Features

* **One call:** `AppStoreApps().fetch(developerId)` returns `List<StoreApp>`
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
    future: AppStoreApps().fetch(
      1846373569,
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

### Dart

```dart
import 'package:store_apps/store_apps.dart';

Future<void> main() async {
  final apps = await AppStoreApps().fetch(1846373569, language: 'ru');

  for (final app in apps) {
    print('${app.name} (${app.price}) — ${app.storeUrl}');
  }
}
```

---

## Languages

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

### `AppStoreApps`

| Member | Description |
|---|---|
| `AppStoreApps({http.Client? client})` | An optional `http.Client`, e.g. a `MockClient` in tests |
| `Future<List<StoreApp>> fetch(int developerId, {String? language})` | The developer's apps |

### `StoreApp`

| Field | Type | Example |
|---|---|---|
| `id` | `int` | `6754636249` |
| `bundleId` | `String` | `com.bangert.emotiontracker` |
| `name` | `String` | `Equilibrium: AI Task Planner` |
| `iconUrl` | `String` | 512 px artwork |
| `storeUrl` | `String` | App Store page |
| `genre` | `String` | `Lifestyle` |
| `price` | `String` | `Free`, `Бесплатно` |
| `rating` | `double?` | `4.8`, `null` without ratings |
| `ratingCount` | `int?` | `120`, `null` without ratings |

### Errors

* `StoreAppsException` (with `statusCode`): Apple answered with something other than 200.
* `FormatException`: the answer had no results list.
* Network errors (`ClientException`, `SocketException`) come through as they are.

A single result missing a field is skipped, so it never loses you the whole list.
