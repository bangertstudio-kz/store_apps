/// An app as a store lists it, whichever store that is.
class StoreApp {
  const StoreApp({
    required this.id,
    required this.bundleId,
    required this.name,
    required this.iconUrl,
    required this.storeUrl,
    required this.genre,
    required this.price,
    this.rating,
    this.ratingCount,
  });

  /// The app's id in its store, e.g. `6754636249` on the App Store.
  final String id;

  /// The bundle id (Apple) or package name (Android).
  final String bundleId;
  final String name;
  final String iconUrl;

  /// The app's page in its store.
  final String storeUrl;
  final String genre;

  /// Already formatted by the store, e.g. "Free", "Бесплатно".
  final String price;

  /// Null while the app has no ratings.
  final double? rating;
  final int? ratingCount;
}
