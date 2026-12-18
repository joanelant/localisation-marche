import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:localisation_marche/config.dart';
import 'package:localisation_marche/main.dart';
import 'package:localisation_marche/models/models.dart';
import 'package:localisation_marche/services/api_client.dart';
import 'package:localisation_marche/services/location_service.dart';
import 'package:localisation_marche/state/session.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Position fixe : pas de GPS dans les tests.
class FakeLocation extends LocationService {
  const FakeLocation();
  @override
  Future<GeoPoint> current() async => demoPosition;
}

Map<String, dynamic> shopJson(int id, String name, String type, double km) => {
  'id': id,
  'name': name,
  'type': type,
  'address': 'Adresse $id',
  'district': 'Quartier $id',
  'latitude': 6.37 + id / 1000,
  'longitude': 2.40 + id / 1000,
  'phone': null,
  'openingHours': '08:00 - 20:00',
  'distanceKm': km,
  'walkMinutes': 10,
  'motoMinutes': 3,
};

final etoile = shopJson(9, 'Supermarché Étoile', 'supermarche', 0.2);
final gbegamey = shopJson(4, 'Marché Gbégamey', 'marche', 1.26);

const sardines = {
  'id': 1,
  'name': 'Boîte de sardines',
  'unit': 'boîte',
  'category': {'id': 1, 'name': 'Conserves'},
  'shopCount': 10,
  'totalStock': 200,
};

/// Fausse API : répond comme le back/ pour les routes utilisées par l'application.
class FakeBackend {
  final requests = <http.Request>[];
  int etoileStock = 2;

  late final client = MockClient((request) async {
    requests.add(request);
    final path = request.url.path;
    Object? body;
    var status = 200;

    switch ((request.method, path)) {
      case ('GET', '/api/products'):
        body = [sardines];
      case ('GET', '/api/categories'):
        body = [
          {'id': 1, 'name': 'Conserves', 'productCount': 1},
        ];
      case ('GET', '/api/shops'):
        body = [etoile, gbegamey];
      case ('GET', '/api/search'):
        final q = int.parse(request.url.queryParameters['quantity']!);
        Map<String, dynamic> offer(
          Map<String, dynamic> shop,
          int stock,
          int price,
        ) => {
          'shop': shop,
          'distanceKm': shop['distanceKm'],
          'stock': stock,
          'price': price,
          'sufficient': stock >= q,
          'missing': stock >= q ? 0 : q - stock,
          'totalPrice': price * q,
        };
        final results =
            [offer(gbegamey, 12, 325), offer(etoile, etoileStock, 375)]..sort(
              (a, b) => (a['sufficient'] == b['sufficient'])
                  ? (a['distanceKm'] as double).compareTo(
                      b['distanceKm'] as double,
                    )
                  : (a['sufficient'] == true ? -1 : 1),
            );
        body = {
          'product': sardines,
          'quantity': q,
          'recommended': results
              .firstWhere((r) => r['sufficient'] == true, orElse: () => {})
              .let((r) => r.isEmpty ? null : r),
          'results': results,
          'combination': null,
        };
      case ('POST', '/api/auth/login'):
        final creds = jsonDecode(request.body) as Map;
        if (creds['password'] == 'marchand123') {
          body = {
            'token': 'jeton',
            'user': {
              'id': 2,
              'name': 'Afi',
              'email': creds['email'],
              'role': 'merchant',
            },
          };
        } else {
          status = 401;
          body = {
            'error': {
              'code': 'UNAUTHORIZED',
              'message': 'E-mail ou mot de passe incorrect.',
            },
          };
        }
      case ('GET', '/api/merchant/shops'):
        body = [
          {...etoile, 'productCount': 1, 'outOfStockCount': 0},
        ];
      case ('GET', '/api/merchant/stats'):
        body = [];
      case ('GET', '/api/merchant/shops/9/stocks'):
        body = {
          'shop': etoile,
          'stocks': [
            {
              'productId': 1,
              'productName': 'Boîte de sardines',
              'unit': 'boîte',
              'category': 'Conserves',
              'quantity': etoileStock,
              'price': 375,
            },
          ],
        };
      case ('PUT', '/api/merchant/shops/9/stocks/1'):
        expect(request.headers['authorization'], 'Bearer jeton');
        final b = jsonDecode(request.body) as Map;
        etoileStock = b['quantity'] as int;
        body = {
          'productId': 1,
          'productName': 'Boîte de sardines',
          'unit': 'boîte',
          'category': 'Conserves',
          'quantity': etoileStock,
          'price': b['price'],
        };
      default:
        status = 404;
        body = {
          'error': {'code': 'NOT_FOUND', 'message': 'Route inconnue $path'},
        };
    }
    return http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  });
}

extension<T> on T {
  R let<R>(R Function(T) f) => f(this);
}

Future<(AppSession, FakeBackend)> startApp(WidgetTester tester) async {
  mapTilesEnabled = false;
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.6;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({});
  final backend = FakeBackend();
  final session = AppSession(
    prefs: await SharedPreferences.getInstance(),
    apiFactory: (url) => ApiClient(baseUrl: url, httpClient: backend.client),
    locationService: const FakeLocation(),
  );
  await session.locate();
  await tester.pumpWidget(MarcheProcheApp(session: session));
  await tester.pumpAndSettle();
  return (session, backend);
}

void main() {
  testWidgets(
    'recherche : le recommandé n’est pas le plus proche s’il manque du stock',
    (tester) async {
      final (_, backend) = await startApp(tester);

      expect(find.text('Votre position GPS'), findsOneWidget);
      await tester.tap(find.widgetWithText(ActionChip, 'Boîte de sardines'));
      await tester.pumpAndSettle();
      expect(find.text('5 boîtes'), findsOneWidget);

      await tester.tap(find.byKey(const Key('search-button')));
      await tester.pumpAndSettle();

      final search = backend.requests.lastWhere(
        (r) => r.url.path == '/api/search',
      );
      expect(search.url.queryParameters, containsPair('quantity', '5'));
      expect(search.url.queryParameters, containsPair('productId', '1'));

      final card = find.byKey(const Key('recommended-card'));
      expect(
        find.descendant(of: card, matching: find.text('Marché Gbégamey')),
        findsOneWidget,
      );
      expect(
        find.textContaining('1 commerce(s) plus proche(s)'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('Il manque 3 boîtes'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Il manque 3 boîtes'), findsOneWidget);
    },
  );

  testWidgets('commerçant : connexion refusée puis mise à jour du stock', (
    tester,
  ) async {
    final (session, backend) = await startApp(tester);

    await tester.tap(find.text('Commerçant'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('login-email')),
      'etoile@marche.bj',
    );
    await tester.enterText(find.byKey(const Key('login-password')), 'faux');
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
    expect(find.text('E-mail ou mot de passe incorrect.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('login-password')),
      'marchand123',
    );
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
    expect(session.isLoggedIn, isTrue);

    await tester.tap(find.text('Supermarché Étoile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Boîte de sardines'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('stock-quantity')), '30');
    await tester.tap(find.byKey(const Key('stock-save')));
    await tester.pumpAndSettle();

    expect(backend.etoileStock, 30);
    expect(find.text('30'), findsOneWidget);
  });
}
