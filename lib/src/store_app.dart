/// An app as the App Store lists it.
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

  /// One `software` result of Apple's lookup API.
  factory StoreApp.fromJson(Map<String, dynamic> json) => StoreApp(
    id: json['trackId'] as int,
    bundleId: json['bundleId'] as String,
    name: json['trackName'] as String,
    iconUrl: (json['artworkUrl512'] ?? json['artworkUrl100']) as String,
    storeUrl: json['trackViewUrl'] as String,
    genre: json['primaryGenreName'] as String,
    price: json['formattedPrice'] as String,
    rating: (json['averageUserRating'] as num?)?.toDouble(),
    ratingCount: json['userRatingCount'] as int?,
  );

  final int id;
  final String bundleId;
  final String name;
  final String iconUrl;
  final String storeUrl;
  final String genre;

  /// Already formatted for the storefront, e.g. "Бесплатно".
  final String price;

  /// Null while the app has no ratings.
  final double? rating;
  final int? ratingCount;
}
