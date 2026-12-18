# Front — application mobile Flutter

Quatre écrans synchronisés par un état partagé (`lib/state/app_state.dart`) :

1. **Recherche** — produit et quantité souhaitée
2. **Carte** — votre position et les commerces à proximité
3. **Stocks** — stock disponible dans chaque commerce
4. **Résultat** — le commerce recommandé et l'itinéraire

Règle de recommandation (`lib/models/shop.dart`) : le commerce **le plus proche qui a assez
de stock** ; si aucun n'en a assez, celui qui a le plus de stock.

```bash
flutter pub get
flutter run
flutter test
```
