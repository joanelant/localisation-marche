import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Size;

import 'package:localisation_marche/main.dart';
import 'package:localisation_marche/models/shop.dart';
import 'package:localisation_marche/state/app_state.dart';

void main() {
  group('bestFor', () {
    test('5 boîtes : Marché Pega, le plus proche avec assez de stock', () {
      expect(bestFor(5).id, 'pega');
    });
    test('2 boîtes : Supermarché Express suffit et il est le plus proche', () {
      expect(bestFor(2).id, 'express');
    });
    test('11 boîtes : personne ne suffit, on prend le plus gros stock', () {
      expect(bestFor(11).id, 'pega');
    });
    test('formatKm utilise la virgule', () {
      expect(formatKm(1.5), '1,5 km');
    });
  });

  group('AppState', () {
    test('changer la quantité re-sélectionne le recommandé et borne la valeur', () {
      final s = AppState();
      s.select('bonprix');
      s.setQuantity(2);
      expect(s.chosen.id, 'express');
      s.setQuantity(99);
      expect(s.quantity, AppState.maxQuantity);
      s.setQuantity(0);
      expect(s.quantity, AppState.minQuantity);
    });
  });

  testWidgets('parcours complet : recherche → résultat', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final state = AppState();
    await tester.pumpWidget(LocalisationMarcheApp(state: state));

    expect(find.text('5 boîtes · Recommandé : Marché Pega'), findsOneWidget);

    await tester.tap(find.byTooltip('Augmenter la quantité'));
    await tester.pump();
    expect(state.quantity, 6);

    await tester.tap(find.text('2 boîtes'));
    await tester.pump();
    expect(find.text('2 boîtes · Recommandé : Supermarché Express'),
        findsOneWidget);

    await tester.ensureVisible(find.text('Rechercher près de moi'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Rechercher près de moi'));
    await tester.pump();
    expect(state.tab, 1);

    await tester.tap(find.text('Résultat'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Supermarché Express (recommandé)'), findsOneWidget);

    await tester.ensureVisible(find.text('Voir l’itinéraire'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Voir l’itinéraire'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Arrivée — Supermarché Express'), findsOneWidget);
  });
}
