import 'package:material_ui/material_ui.dart';

import '../models/shop.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// 03 — Vérification des stocks dans chaque commerce.
class StocksScreen extends StatelessWidget {
  const StocksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final q = state.quantity;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PanelHeader(
                number: '03',
                title: 'Vérification des stocks',
                subtitle:
                    'Demande : $q × ${state.productLabel}. '
                    'Une croix ne veut pas dire « trop loin », mais « pas assez ».',
              ),
              const SizedBox(height: 20),
              for (final shop in state.shops) ...[
                _StockCard(shop: shop),
                const SizedBox(height: 16),
              ],
              PrimaryButton(
                label: 'Voir le résultat optimal',
                icon: Icons.verified_outlined,
                onPressed: () => state.goTo(3),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StockCard extends StatelessWidget {
  const _StockCard({required this.shop});
  final Shop shop;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final q = state.quantity;
    final enough = shop.covers(q);
    final ratio = (shop.stock / (q > shop.stock ? q : shop.stock)).clamp(0.0, 1.0);
    final missing = q - shop.stock;

    return SelectableCard(
      key: Key('stock-${shop.id}'),
      selected: shop.id == state.selectedId,
      onTap: () => state.select(shop.id),
      radius: 26,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ShopIcon(shop: shop),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shop.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.place_outlined,
                            size: 14, color: AppColors.muted),
                        const SizedBox(width: 2),
                        Text(
                          '${formatKm(shop.distanceKm)} · ${shop.minutes} min',
                          style: mutedStyle,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (shop.id == state.best.id) ...[
            const SizedBox(height: 12),
            const Pill(
              label: 'Meilleur compromis distance / stock',
              icon: Icons.star,
              background: AppColors.orangeSoft,
              foreground: AppColors.orangeText,
            ),
          ],
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'STOCK',
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w800,
                        color: AppColors.muted,
                      ),
                    ),
                    Text.rich(
                      TextSpan(children: [
                        TextSpan(
                          text: '${shop.stock}',
                          style: const TextStyle(
                            fontSize: 40,
                            height: 1,
                            fontWeight: FontWeight.w800,
                            color: AppColors.navy,
                          ),
                        ),
                        TextSpan(
                          text: shop.stock > 1 ? ' boîtes' : ' boîte',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.muted,
                          ),
                        ),
                      ]),
                    ),
                  ],
                ),
              ),
              StockBadge(enough: enough),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: ratio),
              duration: const Duration(milliseconds: 500),
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 10,
                backgroundColor: const Color(0xFFEDF1F7),
                color: enough ? AppColors.green : AppColors.red,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                enough ? Icons.task_alt : Icons.error_outline,
                size: 16,
                color: enough ? AppColors.green : AppColors.red,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  enough
                      ? 'Couvre vos ${boxes(q)} · reste ${shop.stock - q} après'
                      : 'Il manque ${boxes(missing)} pour vos $q',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.muted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
