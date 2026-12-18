import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/session.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'results_screen.dart';
import 'settings_screen.dart';

/// Écran d'accueil : choisir le produit, la quantité et le rayon de recherche.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  Future<(List<Product>, List<Category>)>? _catalog;
  String? _apiUrl;

  Product? _product;
  int _quantity = 5;
  double _radiusKm = 15;
  int? _categoryId;
  final _fieldController = TextEditingController();

  static const _radii = <(double, String)>[
    (3, '3 km'),
    (5, '5 km'),
    (10, '10 km'),
    (15, 'Tout Cotonou'),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final session = SessionScope.of(context);
    // Recharge le catalogue au démarrage et quand l'adresse du serveur change.
    if (_apiUrl != session.apiUrl) {
      _apiUrl = session.apiUrl;
      _loadCatalog();
    }
  }

  void _loadCatalog() {
    final api = SessionScope.read(context).api;
    setState(() {
      _catalog = Future.wait([api.products(), api.categories()])
          .then((r) => (r[0] as List<Product>, r[1] as List<Category>));
    });
  }

  void _select(Product p) {
    setState(() => _product = p);
    _fieldController.text = p.name;
    FocusScope.of(context).unfocus();
  }

  void _search() {
    final session = SessionScope.read(context);
    final product = _product;
    final position = session.position;
    if (product == null || position == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ResultsScreen(
          product: product,
          quantity: _quantity,
          radiusKm: _radiusKm,
          from: position,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _fieldController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Marché Proche'),
        actions: [
          IconButton(
            tooltip: 'Paramètres',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: AsyncView(
        future: _catalog,
        onRetry: _loadCatalog,
        builder: (context, data) {
          final (products, categories) = data;
          final visible = _categoryId == null
              ? products
              : products.where((p) => p.category?.id == _categoryId).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              const Text(
                'Trouvez le marché ou supermarché qui a votre produit, en quantité suffisante.',
                style: TextStyle(fontSize: 15, color: AppColors.muted),
              ),
              const SizedBox(height: 16),
              const _PositionCard(),
              const SectionTitle('1. Produit'),
              _ProductField(
                controller: _fieldController,
                products: products,
                onSelected: _select,
                onCleared: () => setState(() => _product = null),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _chip(
                      'Tous',
                      _categoryId == null,
                      () => setState(() => _categoryId = null),
                    ),
                    for (final c in categories)
                      _chip(
                        c.name,
                        _categoryId == c.id,
                        () => setState(() => _categoryId = c.id),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final p in visible.take(_categoryId == null ? 8 : 20))
                    ActionChip(
                      label: Text(p.name),
                      avatar: _product?.id == p.id
                          ? const Icon(
                              Icons.check,
                              size: 18,
                              color: AppColors.primary,
                            )
                          : null,
                      backgroundColor: _product?.id == p.id
                          ? AppColors.primarySoft
                          : Colors.white,
                      side: const BorderSide(color: AppColors.line),
                      onPressed: () => _select(p),
                    ),
                ],
              ),
              const SectionTitle('2. Quantité'),
              _QuantityStepper(
                value: _quantity,
                unit: _product?.unit ?? 'unité',
                onChanged: (v) => setState(() => _quantity = v),
              ),
              const SectionTitle('3. Rayon de recherche'),
              Wrap(
                spacing: 8,
                children: [
                  for (final (km, label) in _radii)
                    ChoiceChip(
                      label: Text(label),
                      selected: _radiusKm == km,
                      onSelected: (_) => setState(() => _radiusKm = km),
                    ),
                ],
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                key: const Key('search-button'),
                onPressed: _product != null && session.position != null
                    ? _search
                    : null,
                icon: const Icon(Icons.travel_explore),
                label: Text(
                  _product == null
                      ? 'Choisissez un produit'
                      : 'Trouver ${formatQuantity(_quantity, _product!.unit)}',
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    ),
  );
}

class _PositionCard extends StatelessWidget {
  const _PositionCard();

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    final p = session.position;
    final title = switch (session.positionSource) {
      _ when session.locating => 'Localisation en cours…',
      PositionSource.gps => 'Votre position GPS',
      PositionSource.demo => 'Position de démonstration (Étoile Rouge)',
      PositionSource.none => 'Position inconnue',
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.user.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.my_location, color: AppColors.user),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  if (p != null)
                    Text(
                      '${p.lat.toStringAsFixed(4)}, ${p.lng.toStringAsFixed(4)}',
                      style: mutedText,
                    ),
                  if (session.positionError != null)
                    Text(
                      session.positionError!,
                      style: mutedText.copyWith(color: AppColors.danger),
                    ),
                ],
              ),
            ),
            if (session.locating)
              const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else
              IconButton(
                tooltip: 'Actualiser la position',
                onPressed: session.locate,
                icon: const Icon(Icons.refresh),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProductField extends StatefulWidget {
  const _ProductField({
    required this.controller,
    required this.products,
    required this.onSelected,
    required this.onCleared,
  });

  final TextEditingController controller;
  final List<Product> products;
  final ValueChanged<Product> onSelected;
  final VoidCallback onCleared;

  @override
  State<_ProductField> createState() => _ProductFieldState();
}

class _ProductFieldState extends State<_ProductField> {
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  static String _normalize(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[éèêë]'), 'e')
      .replaceAll(RegExp('[àâ]'), 'a')
      .replaceAll(RegExp('[îï]'), 'i')
      .replaceAll(RegExp('[ôö]'), 'o')
      .replaceAll(RegExp('[ùû]'), 'u');

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<Product>(
      textEditingController: widget.controller,
      focusNode: _focusNode,
      displayStringForOption: (p) => p.name,
      optionsBuilder: (value) {
        final q = _normalize(value.text.trim());
        if (q.isEmpty) return const Iterable<Product>.empty();
        return widget.products.where((p) => _normalize(p.name).contains(q));
      },
      onSelected: widget.onSelected,
      fieldViewBuilder: (context, controller, focusNode, onSubmit) => TextField(
        key: const Key('product-field'),
        controller: controller,
        focusNode: focusNode,
        onSubmitted: (_) => onSubmit(),
        onChanged: (_) => widget.onCleared(),
        decoration: const InputDecoration(
          hintText: 'Ex. : boîte de sardines, riz, huile…',
          prefixIcon: Icon(Icons.search),
        ),
      ),
      optionsViewBuilder: (context, onSelect, options) => Align(
        alignment: Alignment.topLeft,
        child: Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(14),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 280, maxWidth: 520),
            child: ListView(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              children: [
                for (final p in options)
                  ListTile(
                    title: Text(p.name),
                    subtitle: Text(
                      '${p.category?.name ?? ''} · disponible dans ${p.shopCount} commerce(s)',
                    ),
                    onTap: () => onSelect(p),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({
    required this.value,
    required this.unit,
    required this.onChanged,
  });
  final int value;
  final String unit;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            IconButton.filledTonal(
              tooltip: 'Diminuer',
              onPressed: value > 1 ? () => onChanged(value - 1) : null,
              icon: const Icon(Icons.remove),
            ),
            Expanded(
              child: Text(
                formatQuantity(value, unit),
                key: const Key('quantity'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            IconButton.filled(
              tooltip: 'Augmenter',
              onPressed: value < 999 ? () => onChanged(value + 1) : null,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ),
    );
  }
}
