import 'dart:ui' show Color, Offset;

/// Un commerce (marché ou supermarché) avec son stock pour le produit cherché.
class Shop {
  const Shop({
    required this.id,
    required this.name,
    required this.distanceKm,
    required this.minutes,
    required this.address,
    required this.color,
    required this.softColor,
    required this.stock,
    required this.pin,
  });

  final String id;
  final String name;
  final double distanceKm;

  /// Temps estimé à pied, en minutes.
  final int minutes;
  final String address;
  final Color color;
  final Color softColor;
  final int stock;

  /// Position du pin sur la carte stylisée, en fractions (0..1) de la largeur/hauteur.
  final Offset pin;

  bool covers(int quantity) => stock >= quantity;
}

/// Données de démonstration, identiques à la maquette.
const List<Shop> demoShops = [
  Shop(
    id: 'express',
    name: 'Supermarché Express',
    distanceKm: 1.2,
    minutes: 6,
    address: 'Avenue des Lilas',
    color: Color(0xFFF28C28),
    softColor: Color(0xFFFFF0DF),
    stock: 2,
    pin: Offset(0.22, 0.32),
  ),
  Shop(
    id: 'pega',
    name: 'Marché Pega',
    distanceKm: 1.5,
    minutes: 8,
    address: 'Place du Marché',
    color: Color(0xFF1A9A4A),
    softColor: Color(0xFFE7F7EC),
    stock: 10,
    pin: Offset(0.58, 0.44),
  ),
  Shop(
    id: 'bonprix',
    name: 'Supermarché Bon Prix',
    distanceKm: 2.8,
    minutes: 14,
    address: 'Boulevard des Artisans',
    color: Color(0xFF7C5CFF),
    softColor: Color(0xFFEFEAFF),
    stock: 8,
    pin: Offset(0.82, 0.68),
  ),
];

/// Position de l'utilisateur sur la carte stylisée.
const Offset userPin = Offset(0.38, 0.54);

/// Le commerce le plus proche qui couvre la quantité demandée.
/// Si aucun ne la couvre, celui qui a le plus de stock (puis le plus proche).
Shop bestFor(int quantity, [List<Shop> shops = demoShops]) {
  final sufficient = shops.where((s) => s.covers(quantity)).toList()
    ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
  if (sufficient.isNotEmpty) return sufficient.first;
  final byStock = [...shops]
    ..sort((a, b) {
      final c = b.stock.compareTo(a.stock);
      return c != 0 ? c : a.distanceKm.compareTo(b.distanceKm);
    });
  return byStock.first;
}

/// 1.5 -> "1,5 km"
String formatKm(double km) => '${km.toString().replaceAll('.', ',')} km';

/// "boîte" / "boîtes"
String boxes(int n) => n > 1 ? '$n boîtes' : '$n boîte';
