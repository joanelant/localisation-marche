import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/session.dart';
import '../theme.dart';
import '../widgets/actions.dart';
import '../widgets/common.dart';
import '../widgets/shop_map.dart';
import 'shop_screen.dart';

/// Résultat d'une recherche : le commerce recommandé, la carte et les autres commerces.
class ResultsScreen extends StatefulWidget {
  const ResultsScreen({
    super.key,
    required this.product,
    required this.quantity,
    required this.radiusKm,
    required this.from,
  });

  final Product product;
  final int quantity;
  final double radiusKm;
  final GeoPoint from;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  late Future<SearchResult> _future;

  @override
  void initState() {
    super.initState();
    _future = _fetch();
  }

  Future<SearchResult> _fetch() => SessionScope.read(context).api.search(
    productId: widget.product.id,
    quantity: widget.quantity,
    from: widget.from,
    radiusKm: widget.radiusKm,
  );

  Future<void> _refresh() async {
    final f = _fetch();
    setState(() {
      _future = f;
    });
    await f.catchError(
      (_) => SearchResult(
        product: widget.product,
        quantity: 0,
        recommended: null,
        results: const [],
        combination: null,
      ),
    );
  }

  void _openShop(Shop shop) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ShopScreen(
        shopId: shop.id,
        from: widget.from,
        highlightProductId: widget.product.id,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(formatQuantity(widget.quantity, widget.product.unit)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(24),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                widget.product.name,
                style: mutedText.copyWith(fontSize: 15),
              ),
            ),
          ),
        ),
      ),
      body: AsyncView(
        future: _future,
        onRetry: _refresh,
        builder: (context, r) => RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              ShopMap(
                user: widget.from,
                onTap: _openShop,
                pins: [
                  for (final o in r.results)
                    MapPin(
                      shop: o.shop,
                      ok: o.sufficient,
                      highlighted: o.shop.id == r.recommended?.shop.id,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (r.results.isEmpty)
                const _InfoCard(
                  icon: Icons.search_off,
                  title: 'Aucun commerce dans ce rayon',
                  text: 'Aucun commerce proche ne vend ce produit. Élargissez le rayon de recherche.',
                )
              else if (r.recommended != null)
                _RecommendedCard(
                  offer: r.recommended!,
                  quantity: widget.quantity,
                  unit: widget.product.unit,
                  nearerInsufficient: r.results
                      .where(
                        (o) =>
                            !o.sufficient &&
                            o.distanceKm < r.recommended!.distanceKm,
                      )
                      .length,
                  onDetails: () => _openShop(r.recommended!.shop),
                  onDirections: () => openDirections(
                    context,
                    r.recommended!.shop,
                    from: widget.from,
                  ),
                )
              else ...[
                const _InfoCard(
                  icon: Icons.inventory_2_outlined,
                  title: 'Aucun commerce n’a assez de stock seul',
                  text: 'Essayez une quantité plus petite ou combinez plusieurs commerces.',
                ),
                if (r.combination != null) ...[
                  const SizedBox(height: 12),
                  _CombinationCard(
                    combination: r.combination!,
                    unit: widget.product.unit,
                    onTap: _openShop,
                  ),
                ],
              ],
              if (r.results.isNotEmpty)
                SectionTitle('Tous les commerces (${r.results.length})'),
              for (final o in r.results) ...[
                _OfferTile(
                  offer: o,
                  unit: widget.product.unit,
                  recommended: o.shop.id == r.recommended?.shop.id,
                  onTap: () => _openShop(o.shop),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RecommendedCard extends StatelessWidget {
  const _RecommendedCard({
    required this.offer,
    required this.quantity,
    required this.unit,
    required this.nearerInsufficient,
    required this.onDetails,
    required this.onDirections,
  });

  final Offer offer;
  final int quantity;
  final String unit;
  final int nearerInsufficient;
  final VoidCallback onDetails;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    final shop = offer.shop;
    return Container(
      key: const Key('recommended-card'),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.vertical(top: Radius.circular(17)),
            ),
            child: const Row(
              children: [
                Icon(Icons.verified, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text(
                  'Recommandé pour vous',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ShopAvatar(type: shop.type, size: 52),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            shop.name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${shop.type.label} · ${shop.district}',
                            style: mutedText,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _Fact(
                      Icons.place_outlined,
                      formatDistance(offer.distanceKm),
                    ),
                    if (shop.walkMinutes != null)
                      _Fact(Icons.directions_walk, '${shop.walkMinutes} min'),
                    if (shop.motoMinutes != null)
                      _Fact(Icons.two_wheeler, '${shop.motoMinutes} min'),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'En stock : ${formatQuantity(offer.stock, unit)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${formatFcfa(offer.price)} l’unité · total ${formatFcfa(offer.totalPrice)} '
                        'pour ${formatQuantity(quantity, unit)}',
                      ),
                      if (nearerInsufficient > 0) ...[
                        const SizedBox(height: 6),
                        Text(
                          '$nearerInsufficient commerce(s) plus proche(s) n’en ont pas assez.',
                          style: mutedText,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onDirections,
                        icon: const Icon(Icons.directions),
                        label: const Text('Itinéraire'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: onDetails,
                        child: const Text('Voir le commerce'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 18, color: AppColors.muted),
      const SizedBox(width: 4),
      Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
    ],
  );
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.text,
  });
  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => Card(
    color: AppColors.accentSoft,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(text),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _CombinationCard extends StatelessWidget {
  const _CombinationCard({
    required this.combination,
    required this.unit,
    required this.onTap,
  });
  final Combination combination;
  final String unit;
  final ValueChanged<Shop> onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Combinaison proposée',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Total : ${formatFcfa(combination.totalPrice)}',
            style: mutedText,
          ),
          const SizedBox(height: 8),
          for (final part in combination.parts)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: ShopAvatar(type: part.shop.type, size: 36),
              title: Text(part.shop.name),
              subtitle: Text(
                '${formatQuantity(part.take, unit)} · ${formatDistance(part.shop.distanceKm ?? 0)}',
              ),
              trailing: Text(formatFcfa(part.subtotal)),
              onTap: () => onTap(part.shop),
            ),
        ],
      ),
    ),
  );
}

class _OfferTile extends StatelessWidget {
  const _OfferTile({
    required this.offer,
    required this.unit,
    required this.recommended,
    required this.onTap,
  });

  final Offer offer;
  final String unit;
  final bool recommended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ShopAvatar(type: offer.shop.type),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          offer.shop.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (recommended) ...[
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.star_rounded,
                          size: 18,
                          color: AppColors.accent,
                        ),
                      ],
                    ],
                  ),
                  Text(
                    '${formatDistance(offer.distanceKm)} · stock ${formatQuantity(offer.stock, unit)}'
                    ' · ${formatFcfa(offer.price)}',
                    style: mutedText,
                  ),
                  const SizedBox(height: 6),
                  Tag.sufficient(
                    offer.sufficient,
                    koLabel: offer.stock == 0
                        ? 'Rupture de stock'
                        : 'Il manque ${formatQuantity(offer.missing, unit)}',
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.muted),
          ],
        ),
      ),
    ),
  );
}
