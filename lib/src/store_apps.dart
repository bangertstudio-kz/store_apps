import 'store_app.dart';

/// A store's list of one developer's apps. Each store implements it in its
/// own class, which takes that store's developer id in its constructor.
abstract interface class StoreApps {
  /// The developer's apps, texts in [language] where the store has it.
  ///
  /// Throws [StoreAppsException] when the store answers with an error and
  /// [FormatException] on an answer it can't read.
  Future<List<StoreApp>> fetch({String? language});
}

/// A store answered with something other than 200.
class StoreAppsException implements Exception {
  const StoreAppsException(this.statusCode);

  final int statusCode;

  @override
  String toString() => 'StoreAppsException: the store answered $statusCode';
}
