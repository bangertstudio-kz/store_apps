// Run: dart run example/main.dart
import 'package:store_apps/store_apps.dart';

Future<void> main() async {
  // apps.apple.com/developer/alexander-bangert/id1846373569
  final apps = await AppStoreApps().fetch(1846373569, language: 'ru');

  for (final app in apps) {
    print('${app.name} (${app.genre}, ${app.price}) — ${app.storeUrl}');
  }
}
