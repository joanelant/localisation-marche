import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/session.dart';
import '../widgets/common.dart';
import '../widgets/shop_map.dart';
import 'shop_screen.dart';

/// Tous les marchés et supermarchés, sur une carte et en liste triée par distance.
class ShopsScreen extends StatefulWidget {
  const ShopsScreen({super.key});

  @override
  State<ShopsScreen> createState() => _ShopsScreenState();
}

class _ShopsScreenState extends State<ShopsScreen> {
  Future<List<Shop>>? _future;
  ShopType? _type;
  Object? _key;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = SessionScope.of(context);
    final key = (s.apiUrl, s.position?.lat, s.position?.lng);
    if (key != _key) {
      _key = key;
      _load();
    }
  }

  void _load() {
    final s = SessionScope.read(context);
    setState(() {
      _future = s.api.shops(from: s.position);
    });
  }

  void _open(Shop shop) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ShopScreen(
        shopId: shop.id,
        from: SessionScope.read(context).position,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final position = SessionScope.of(context).position;
    return Scaffold(
      appBar: AppBar(title: const Text('Marchés et supermarchés')),
      body: AsyncView(
        future: _future,
        onRetry: _load,
        builder: (context, all) {
          final shops = _type == null
              ? all
              : all.where((s) => s.type == _type).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: Text('Tous (${all.length})'),
                    selected: _type == null,
                    onSelected: (_) => setState(() => _type = null),
                  ),
                  for (final t in ShopType.values)
                    ChoiceChip(
                      avatar: Icon(shopIcon(t), size: 18, color: shopColor(t)),
                      label: Text('${t.label}s'),
                      selected: _type == t,
                      onSelected: (_) => setState(() => _type = t),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              ShopMap(
                height: 300,
                user: position,
                onTap: _open,
                pins: [for (final s in shops) MapPin(shop: s)],
              ),
              const SizedBox(height: 12),
              for (final s in shops)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      leading: ShopAvatar(type: s.type),
                      title: Text(
                        s.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        [
                          s.district,
                          if (s.distanceKm != null)
                            formatDistance(s.distanceKm!),
                          if (s.openingHours != null) s.openingHours!,
                        ].join(' · '),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _open(s),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
