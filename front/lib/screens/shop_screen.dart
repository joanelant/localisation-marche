import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/session.dart';
import '../theme.dart';
import '../widgets/actions.dart';
import '../widgets/common.dart';
import '../widgets/shop_map.dart';

/// Fiche d'un commerce : informations, itinéraire et stock complet.
class ShopScreen extends StatefulWidget {
  const ShopScreen({
    super.key,
    required this.shopId,
    this.from,
    this.highlightProductId,
  });

  final int shopId;
  final GeoPoint? from;
  final int? highlightProductId;

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  late Future<ShopDetail> _future;
  String _filter = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => setState(() {
    _future = SessionScope.read(context).api
        .shop(widget.shopId, from: widget.from);
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Commerce')),
      body: AsyncView(
        future: _future,
        onRetry: _load,
        builder: (context, detail) {
          final shop = detail.shop;
          final q = _filter.toLowerCase();
          final stocks =
              detail.stocks
                  .where(
                    (s) => q.isEmpty || s.productName.toLowerCase().contains(q),
                  )
                  .toList()
                ..sort((a, b) {
                  // Le produit recherché en premier.
                  if (a.productId == widget.highlightProductId) return -1;
                  if (b.productId == widget.highlightProductId) return 1;
                  return a.productName.compareTo(b.productName);
                });

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              Row(
                children: [
                  ShopAvatar(type: shop.type, size: 56),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shop.name,
                          style: const TextStyle(
                            fontSize: 22,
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
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    _InfoRow(Icons.place_outlined, shop.address),
                    if (shop.distanceKm != null)
                      _InfoRow(
                        Icons.near_me_outlined,
                        '${formatDistance(shop.distanceKm!)} · ${shop.walkMinutes} min à pied · '
                        '${shop.motoMinutes} min en zém',
                      ),
                    if (shop.openingHours != null)
                      _InfoRow(Icons.schedule, 'Ouvert ${shop.openingHours}'),
                    if (shop.phone != null)
                      _InfoRow(Icons.phone_outlined, shop.phone!),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () =>
                          openDirections(context, shop, from: widget.from),
                      icon: const Icon(Icons.directions),
                      label: const Text('Itinéraire'),
                    ),
                  ),
                  if (shop.phone != null) ...[
                    const SizedBox(width: 10),
                    IconButton.filledTonal(
                      tooltip: 'Appeler',
                      iconSize: 26,
                      padding: const EdgeInsets.all(13),
                      onPressed: () => callShop(context, shop),
                      icon: const Icon(Icons.call),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              ShopMap(
                height: 180,
                user: widget.from,
                pins: [MapPin(shop: shop, highlighted: true)],
              ),
              SectionTitle('Stock (${detail.stocks.length} produits)'),
              TextField(
                decoration: const InputDecoration(
                  hintText: 'Filtrer les produits',
                  prefixIcon: Icon(Icons.filter_list),
                  isDense: true,
                ),
                onChanged: (v) => setState(() => _filter = v),
              ),
              const SizedBox(height: 8),
              for (final s in stocks)
                _StockRow(
                  stock: s,
                  highlighted: s.productId == widget.highlightProductId,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => ListTile(
    dense: true,
    leading: Icon(icon, color: AppColors.muted),
    title: Text(text, style: const TextStyle(fontSize: 14)),
  );
}

class _StockRow extends StatelessWidget {
  const _StockRow({required this.stock, required this.highlighted});
  final StockItem stock;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final out = stock.quantity == 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.accentSoft : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlighted ? AppColors.accent : AppColors.line,
        ),
      ),
      child: ListTile(
        title: Text(
          stock.productName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${stock.category} · ${formatFcfa(stock.price)} / ${stock.unit}',
        ),
        trailing: Text(
          out ? 'Rupture' : formatQuantity(stock.quantity, stock.unit),
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: out ? AppColors.danger : AppColors.primary,
          ),
        ),
      ),
    );
  }
}
