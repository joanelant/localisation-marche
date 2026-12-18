import 'package:flutter_test/flutter_test.dart';
import 'package:localisation_marche/models/models.dart';
import 'package:localisation_marche/widgets/common.dart';

void main() {
  group('formatage', () {
    test('prix en FCFA avec séparateur de milliers', () {
      expect(formatFcfa(350), '350 FCFA');
      expect(formatFcfa(12500), '12 500 FCFA');
      expect(formatFcfa(1250000), '1 250 000 FCFA');
    });

    test('distance en mètres ou kilomètres', () {
      expect(formatDistance(0.42), '420 m');
      expect(formatDistance(1.26), '1,3 km');
    });

    test('quantité avec unité au pluriel', () {
      expect(formatQuantity(1, 'boîte'), '1 boîte');
      expect(formatQuantity(5, 'boîte'), '5 boîtes');
      expect(formatQuantity(3, 'kg'), '3 kg');
      expect(formatQuantity(2, 'tas'), '2 tas');
    });
  });

  test('SearchResult.fromJson lit la réponse de /api/search', () {
    final r = SearchResult.fromJson({
      'product': {'id': 1, 'name': 'Boîte de sardines', 'unit': 'boîte'},
      'quantity': 5,
      'recommended': {
        'shop': {
          'id': 4,
          'name': 'Marché Gbégamey',
          'type': 'marche',
          'address': 'Rue',
          'district': 'Gbégamey',
          'latitude': 6.364,
          'longitude': 2.4015,
          'distanceKm': 1.26,
          'walkMinutes': 20,
          'motoMinutes': 5,
        },
        'distanceKm': 1.26,
        'stock': 12,
        'price': 325,
        'sufficient': true,
        'missing': 0,
        'totalPrice': 1625,
      },
      'results': [],
      'combination': null,
    });
    expect(r.recommended!.shop.name, 'Marché Gbégamey');
    expect(r.recommended!.shop.type, ShopType.marche);
    expect(r.recommended!.totalPrice, 1625);
    expect(r.combination, isNull);
  });
}
