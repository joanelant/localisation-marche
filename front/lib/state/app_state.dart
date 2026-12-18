import 'package:material_ui/material_ui.dart';

import '../models/shop.dart';

/// État partagé par les quatre écrans : changer la quantité met à jour
/// la carte, les stocks et le résultat en même temps.
class AppState extends ChangeNotifier {
  AppState({this.shops = demoShops}) : _selectedId = bestFor(5, shops).id;

  static const int minQuantity = 1;
  static const int maxQuantity = 20;
  static const String defaultProduct = 'Boîte de sardines';

  final List<Shop> shops;

  String _product = defaultProduct;
  int _quantity = 5;
  String _selectedId;
  bool _itineraryOpen = false;
  int _tab = 0;

  String get product => _product;
  int get quantity => _quantity;
  bool get itineraryOpen => _itineraryOpen;
  int get tab => _tab;
  String get selectedId => _selectedId;

  String get productLabel =>
      _product.trim().isEmpty ? defaultProduct : _product.trim();

  Shop get best => bestFor(_quantity, shops);

  Shop get chosen =>
      shops.firstWhere((s) => s.id == _selectedId, orElse: () => best);

  bool get chosenEnough => chosen.covers(_quantity);
  bool get isBestChosen => chosen.id == best.id;
  int get sufficientCount => shops.where((s) => s.covers(_quantity)).length;

  void setProduct(String value) {
    _product = value;
    notifyListeners();
  }

  /// Change la quantité (bornée) et re-sélectionne le commerce recommandé.
  void setQuantity(int value) {
    _quantity = value.clamp(minQuantity, maxQuantity);
    _selectedId = bestFor(_quantity, shops).id;
    notifyListeners();
  }

  void select(String shopId) {
    if (_selectedId == shopId) return;
    _selectedId = shopId;
    notifyListeners();
  }

  void toggleItinerary() {
    _itineraryOpen = !_itineraryOpen;
    notifyListeners();
  }

  void goTo(int tab) {
    if (_tab == tab) return;
    _tab = tab;
    notifyListeners();
  }
}

/// Donne accès à [AppState] dans l'arbre et reconstruit les widgets abonnés.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
