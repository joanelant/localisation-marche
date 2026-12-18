/// Objets renvoyés par l'API (voir back/openapi.yaml).
library;

int _int(Object? v) => (v as num?)?.toInt() ?? 0;
double _double(Object? v) => (v as num?)?.toDouble() ?? 0;

class Category {
  const Category({required this.id, required this.name, this.productCount = 0});
  final int id;
  final String name;
  final int productCount;

  factory Category.fromJson(Map<String, dynamic> j) => Category(
    id: _int(j['id']),
    name: j['name'] as String,
    productCount: _int(j['productCount']),
  );
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.unit,
    this.category,
    this.shopCount = 0,
    this.totalStock = 0,
  });

  final int id;
  final String name;
  final String unit;
  final Category? category;
  final int shopCount;
  final int totalStock;

  factory Product.fromJson(Map<String, dynamic> j) => Product(
    id: _int(j['id']),
    name: j['name'] as String,
    unit: j['unit'] as String,
    category: j['category'] == null
        ? null
        : Category.fromJson(j['category'] as Map<String, dynamic>),
    shopCount: _int(j['shopCount']),
    totalStock: _int(j['totalStock']),
  );
}

enum ShopType {
  marche('Marché'),
  supermarche('Supermarché');

  const ShopType(this.label);
  final String label;

  static ShopType parse(String v) => v == 'marche' ? marche : supermarche;
}

class Shop {
  const Shop({
    required this.id,
    required this.name,
    required this.type,
    required this.address,
    required this.district,
    required this.latitude,
    required this.longitude,
    this.phone,
    this.openingHours,
    this.distanceKm,
    this.walkMinutes,
    this.motoMinutes,
    this.productCount,
    this.outOfStockCount,
  });

  final int id;
  final String name;
  final ShopType type;
  final String address;
  final String district;
  final double latitude;
  final double longitude;
  final String? phone;
  final String? openingHours;
  final double? distanceKm;
  final int? walkMinutes;
  final int? motoMinutes;
  final int? productCount;
  final int? outOfStockCount;

  factory Shop.fromJson(Map<String, dynamic> j) => Shop(
    id: _int(j['id']),
    name: j['name'] as String,
    type: ShopType.parse(j['type'] as String),
    address: j['address'] as String,
    district: j['district'] as String,
    latitude: _double(j['latitude']),
    longitude: _double(j['longitude']),
    phone: j['phone'] as String?,
    openingHours: j['openingHours'] as String?,
    distanceKm: (j['distanceKm'] as num?)?.toDouble(),
    walkMinutes: (j['walkMinutes'] as num?)?.toInt(),
    motoMinutes: (j['motoMinutes'] as num?)?.toInt(),
    productCount: (j['productCount'] as num?)?.toInt(),
    outOfStockCount: (j['outOfStockCount'] as num?)?.toInt(),
  );
}

/// Une ligne de stock : un produit dans un commerce.
class StockItem {
  const StockItem({
    required this.productId,
    required this.productName,
    required this.unit,
    required this.category,
    required this.quantity,
    required this.price,
    this.updatedAt,
  });

  final int productId;
  final String productName;
  final String unit;
  final String category;
  final int quantity;
  final int price;
  final DateTime? updatedAt;

  factory StockItem.fromJson(Map<String, dynamic> j) => StockItem(
    productId: _int(j['productId']),
    productName: j['productName'] as String,
    unit: j['unit'] as String,
    category: j['category'] as String? ?? '',
    quantity: _int(j['quantity']),
    price: _int(j['price']),
    updatedAt: DateTime.tryParse(j['updatedAt'] as String? ?? '')?.toLocal(),
  );
}

class ShopDetail {
  const ShopDetail({required this.shop, required this.stocks});
  final Shop shop;
  final List<StockItem> stocks;

  factory ShopDetail.fromJson(Map<String, dynamic> j) => ShopDetail(
    shop: Shop.fromJson(j),
    stocks: (j['stocks'] as List)
        .map((e) => StockItem.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

/// Un commerce candidat pour une recherche.
class Offer {
  const Offer({
    required this.shop,
    required this.distanceKm,
    required this.stock,
    required this.price,
    required this.sufficient,
    required this.missing,
    required this.totalPrice,
  });

  final Shop shop;
  final double distanceKm;
  final int stock;
  final int price;
  final bool sufficient;
  final int missing;
  final int totalPrice;

  factory Offer.fromJson(Map<String, dynamic> j) => Offer(
    shop: Shop.fromJson(j['shop'] as Map<String, dynamic>),
    distanceKm: _double(j['distanceKm']),
    stock: _int(j['stock']),
    price: _int(j['price']),
    sufficient: j['sufficient'] as bool,
    missing: _int(j['missing']),
    totalPrice: _int(j['totalPrice']),
  );
}

class CombinationPart {
  const CombinationPart({
    required this.shop,
    required this.take,
    required this.subtotal,
  });
  final Shop shop;
  final int take;
  final int subtotal;

  factory CombinationPart.fromJson(Map<String, dynamic> j) => CombinationPart(
    shop: Shop.fromJson(j['shop'] as Map<String, dynamic>),
    take: _int(j['take']),
    subtotal: _int(j['subtotal']),
  );
}

class Combination {
  const Combination({required this.parts, required this.totalPrice});
  final List<CombinationPart> parts;
  final int totalPrice;

  factory Combination.fromJson(Map<String, dynamic> j) => Combination(
    parts: (j['parts'] as List)
        .map((e) => CombinationPart.fromJson(e as Map<String, dynamic>))
        .toList(),
    totalPrice: _int(j['totalPrice']),
  );
}

class SearchResult {
  const SearchResult({
    required this.product,
    required this.quantity,
    required this.recommended,
    required this.results,
    required this.combination,
  });

  final Product product;
  final int quantity;
  final Offer? recommended;
  final List<Offer> results;
  final Combination? combination;

  factory SearchResult.fromJson(Map<String, dynamic> j) => SearchResult(
    product: Product.fromJson(j['product'] as Map<String, dynamic>),
    quantity: _int(j['quantity']),
    recommended: j['recommended'] == null
        ? null
        : Offer.fromJson(j['recommended'] as Map<String, dynamic>),
    results: (j['results'] as List)
        .map((e) => Offer.fromJson(e as Map<String, dynamic>))
        .toList(),
    combination: j['combination'] == null
        ? null
        : Combination.fromJson(j['combination'] as Map<String, dynamic>),
  );
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });
  final int id;
  final String name;
  final String email;
  final String role;

  bool get isAdmin => role == 'admin';

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
    id: _int(j['id']),
    name: j['name'] as String,
    email: j['email'] as String,
    role: j['role'] as String,
  );
}

/// Position GPS (latitude, longitude).
class GeoPoint {
  const GeoPoint(this.lat, this.lng);
  final double lat;
  final double lng;
}
