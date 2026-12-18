import 'package:material_ui/material_ui.dart';

import '../models/shop.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// 04 — Le commerce recommandé (ou celui choisi) et l'itinéraire.
class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final q = state.quantity;
    final chosen = state.chosen;
    final enough = state.chosenEnough;
    final missing = q - chosen.stock;
    final strong = enough ? AppColors.green : AppColors.red;
    final soft = enough ? AppColors.greenSoft : AppColors.redSoft;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PanelHeader(
                number: '04',
                title: 'Résultat optimal',
                subtitle: 'Pour ${boxes(q)} · distance + stock comparés.',
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: strong, width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ShopIcon(shop: chosen, size: 56),
                        StatusDot(enough: enough, size: 44, solid: true),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${chosen.name}${state.isBestChosen ? ' (recommandé)' : ''}',
                      key: const Key('result-title'),
                      style: const TextStyle(
                        fontSize: 24,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        _iconText(Icons.place, formatKm(chosen.distanceKm),
                            AppColors.orange),
                        _iconText(Icons.schedule, '${chosen.minutes} min à pied',
                            AppColors.muted),
                        Text(chosen.address, style: _infoStyle),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: soft,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Stock : ${chosen.stock} × ${state.productLabel}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: strong,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            enough
                                ? 'Votre demande de ${boxes(q)} est couverte'
                                    '${state.isBestChosen ? ', et c’est le plus proche qui peut la servir.' : '.'}'
                                : 'Il manque ${boxes(missing)} pour couvrir votre demande de $q.',
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.45,
                              fontWeight: FontWeight.w600,
                              color: AppColors.navy,
                            ),
                          ),
                          if (!state.isBestChosen) ...[
                            const SizedBox(height: 12),
                            ActionChip(
                              onPressed: () => state.select(state.best.id),
                              backgroundColor: Colors.white,
                              side: BorderSide.none,
                              shape: const StadiumBorder(),
                              label: Text(
                                'Revenir à ${state.best.name} (recommandé)',
                                style: labelStyle,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    PrimaryButton(
                      label: state.itineraryOpen
                          ? 'Masquer l’itinéraire'
                          : 'Voir l’itinéraire',
                      icon: Icons.navigation_outlined,
                      onPressed: state.toggleItinerary,
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                      alignment: Alignment.topCenter,
                      child: state.itineraryOpen
                          ? _Itinerary(shop: chosen)
                          : const SizedBox(width: double.infinity),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, shop) in state.shops
                        .where((s) => s.id != chosen.id)
                        .indexed) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(child: _AlternativeCard(shop: shop)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => state.goTo(2),
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.chevron_right),
                  label: const Text('Revoir la vérification des stocks'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.navy,
                    textStyle: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const _Slogan(),
      ],
    );
  }

  static const _infoStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.muted,
  );

  Widget _iconText(IconData icon, String text, Color iconColor) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: iconColor),
          const SizedBox(width: 4),
          Text(text, style: _infoStyle),
        ],
      );
}

class _Itinerary extends StatelessWidget {
  const _Itinerary({required this.shop});
  final Shop shop;

  @override
  Widget build(BuildContext context) {
    final straight = (shop.distanceKm * 0.55 * 10).round() / 10;
    final steps = [
      ('Départ — Votre position actuelle',
          'Partez du point bleu, direction le centre.'),
      ('Continuez tout droit',
          'Suivez l’avenue principale pendant environ ${formatKm(straight < 0.3 ? 0.3 : straight)}.'),
      ('Tournez vers le quartier du marché',
          'Restez sur les axes larges et éclairés.'),
      ('Arrivée — ${shop.name}',
          '${shop.address} · Stock vérifié : ${boxes(shop.stock)} disponibles.'),
    ];

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.field,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.directions_walk, size: 18, color: AppColors.green),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'À pied · ${formatKm(shop.distanceKm)} · environ ${shop.minutes} min',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final (i, (title, text)) in steps.indexed)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: i == steps.length - 1
                            ? AppColors.green
                            : AppColors.navy,
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      if (i < steps.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            color: AppColors.line,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                          top: 4, bottom: i < steps.length - 1 ? 16 : 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: labelStyle.copyWith(fontSize: 14)),
                          const SizedBox(height: 2),
                          Text(
                            text,
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.45,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _AlternativeCard extends StatelessWidget {
  const _AlternativeCard({required this.shop});
  final Shop shop;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final enough = shop.covers(state.quantity);
    return SelectableCard(
      selected: false,
      radius: 16,
      padding: const EdgeInsets.all(14),
      onTap: () => state.select(shop.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(shop.name, style: labelStyle),
          const SizedBox(height: 4),
          Text(
            '${formatKm(shop.distanceKm)} · Stock ${shop.stock}',
            style: mutedStyle.copyWith(fontSize: 12),
          ),
          const Spacer(),
          const SizedBox(height: 6),
          Pill(
            label: enough ? 'Suffisant' : 'Insuffisant',
            fontSize: 10,
            background: enough ? AppColors.greenSoft : AppColors.redSoft,
            foreground: enough ? AppColors.green : AppColors.red,
          ),
        ],
      ),
    );
  }
}

class _Slogan extends StatelessWidget {
  const _Slogan();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(28),
      ),
      child: const Column(
        children: [
          Text(
            'Le bon produit, au bon endroit, en toute simplicité !',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              height: 1.3,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Basé sur votre position · stocks vérifiés avant le départ · aucun détour inutile',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xB3FFFFFF),
            ),
          ),
        ],
      ),
    );
  }
}
