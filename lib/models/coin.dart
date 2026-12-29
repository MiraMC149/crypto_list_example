/// MODEL: one coin, as a typed Dart object.
///
/// The API sends each coin as a JSON object. [Coin.fromJson] turns it into this
/// class, so the rest of the app never touches raw maps or string keys.
class Coin {
  const Coin({
    required this.id,
    required this.symbol,
    required this.name,
    required this.imageUrl,
    this.price,
    this.marketCap,
    this.rank,
    this.change24h,
  });

  final String id;
  final String symbol;
  final String name;
  final String imageUrl;

  // Nullable, because the API can send null for these.
  final double? price;
  final double? marketCap;
  final int? rank;
  final double? change24h;

  factory Coin.fromJson(Map<String, dynamic> json) {
    return Coin(
      id: json['id'] as String,
      symbol: (json['symbol'] as String).toUpperCase(),
      name: json['name'] as String,
      imageUrl: json['image'] as String? ?? '',
      // JSON has one number type, so 65000 arrives as int and 65000.5 as
      // double. Reading it as `num` first accepts both.
      price: (json['current_price'] as num?)?.toDouble(),
      marketCap: (json['market_cap'] as num?)?.toDouble(),
      rank: (json['market_cap_rank'] as num?)?.toInt(),
      change24h: (json['price_change_percentage_24h'] as num?)?.toDouble(),
    );
  }

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return name.toLowerCase().contains(q) || symbol.toLowerCase().contains(q);
  }
}
