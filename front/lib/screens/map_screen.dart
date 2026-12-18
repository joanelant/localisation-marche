import 'package:material_ui/material_ui.dart';

import '../models/shop.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// 02 — Carte stylisée : votre position et les commerces à proximité.
class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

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
                number: '02',
                title: 'Commerces près de vous',
                subtitle:
                    'Pour ${boxes(q)} · touchez un pin ou un commerce pour le sélectionner.',
              ),
              const SizedBox(height: 20),
              const _StylizedMap(),
              const SizedBox(height: 16),
              for (final shop in state.shops) ...[
                _ShopTile(shop: shop),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 4),
              PrimaryButton(
                label: 'Vérifier les stocks',
                icon: Icons.inventory_2_outlined,
                onPressed: () => state.goTo(2),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StylizedMap extends StatelessWidget {
  const _StylizedMap();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final count = state.sufficientCount;
    final chosen = state.chosen;

    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Container(
        height: 340,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.line),
          borderRadius: BorderRadius.circular(26),
        ),
        child: LayoutBuilder(
          builder: (context, c) {
            final w = c.maxWidth;
            final h = c.maxHeight;
            return Stack(
              children: [
                const Positioned.fill(
                  child: CustomPaint(painter: _MapPainter()),
                ),
                Positioned(
                  left: 12,
                  top: 12,
                  child: Pill(
                    label:
                        '$count commerce${count > 1 ? 's' : ''} avec stock suffisant',
                    background: Colors.white.withValues(alpha: 0.92),
                    foreground: AppColors.navy,
                  ),
                ),
                // Position de l'utilisateur.
                Positioned(
                  left: userPin.dx * w - 22,
                  top: userPin.dy * h - 22,
                  child: const _UserMarker(),
                ),
                for (final shop in state.shops)
                  Positioned(
                    left: shop.pin.dx * w - 28,
                    top: shop.pin.dy * h - 28,
                    child: _ShopPin(
                      shop: shop,
                      selected: shop.id == state.selectedId,
                      onTap: () => state.select(shop.id),
                    ),
                  ),
                // Bandeau du commerce sélectionné.
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.navy,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: const [
                        BoxShadow(color: Color(0x330F2A5C), blurRadius: 16),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.storefront, color: chosen.color, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${chosen.name} · ${formatKm(chosen.distanceKm)} · Stock ${chosen.stock}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        StatusDot(enough: state.chosenEnough, size: 24, solid: true),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _UserMarker extends StatefulWidget {
  const _UserMarker();

  @override
  State<_UserMarker> createState() => _UserMarkerState();
}

class _UserMarkerState extends State<_UserMarker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Votre position actuelle',
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) {
          final t = _pulse.value;
          return Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.userBlue,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: AppColors.userBlue.withValues(alpha: 0.35 * (1 - t)),
                  spreadRadius: 16 * t,
                ),
              ],
            ),
            child: child,
          );
        },
        child: const Icon(Icons.my_location, color: Colors.white, size: 20),
      ),
    );
  }
}

class _ShopPin extends StatelessWidget {
  const _ShopPin({
    required this.shop,
    required this.selected,
    required this.onTap,
  });

  final Shop shop;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = selected ? 56.0 : 44.0;
    return Semantics(
      button: true,
      label: 'Sélectionner ${shop.name}',
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 56,
          child: Column(
            children: [
              SizedBox(
                height: 56,
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: shop.color,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: const [
                        BoxShadow(color: Color(0x400F2A5C), blurRadius: 10),
                      ],
                    ),
                    child: Icon(Icons.storefront,
                        color: Colors.white, size: selected ? 26 : 20),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: selected ? AppColors.navy : Colors.white,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  formatKm(shop.distanceKm),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : AppColors.navy,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShopTile extends StatelessWidget {
  const _ShopTile({required this.shop});
  final Shop shop;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final q = state.quantity;
    final enough = shop.covers(q);

    return SelectableCard(
      selected: shop.id == state.selectedId,
      onTap: () => state.select(shop.id),
      child: Row(
        children: [
          ShopIcon(shop: shop),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      shop.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navy,
                      ),
                    ),
                    if (shop.id == state.best.id) const RecommendedTag(),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${formatKm(shop.distanceKm)} · Stock ${shop.stock} · '
                  '${enough ? 'suffisant' : 'il manque ${q - shop.stock}'}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: enough ? AppColors.muted : AppColors.red,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusDot(enough: enough),
        ],
      ),
    );
  }
}

/// Reprend le plan SVG de la maquette (repère 800 × 400).
class _MapPainter extends CustomPainter {
  const _MapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 800, size.height / 400);

    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 800, 400),
      Paint()..color = const Color(0xFFF2F7EE),
    );

    // Rivière.
    final water = Path()
      ..moveTo(-10, 320)
      ..cubicTo(160, 275, 300, 345, 460, 305)
      ..cubicTo(600, 270, 700, 295, 810, 245)
      ..lineTo(810, 410)
      ..lineTo(-10, 410)
      ..close();
    canvas.drawPath(water, Paint()..color = const Color(0xFFCDE8FB));

    // Parcs et arbres.
    final park = Paint()..color = const Color(0xFFD9F0D2);
    canvas.drawOval(
        Rect.fromCenter(center: const Offset(150, 90), width: 260, height: 116), park);
    canvas.drawOval(
        Rect.fromCenter(center: const Offset(660, 75), width: 220, height: 100), park);
    final tree = Paint()..color = const Color(0xFFB7E2AC);
    for (final (c, r) in const [
      (Offset(110, 75), 14.0),
      (Offset(185, 105), 11.0),
      (Offset(640, 62), 12.0),
      (Offset(700, 92), 10.0),
    ]) {
      canvas.drawCircle(c, r, tree);
    }

    // Routes.
    Paint road(double w) => Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = w;

    final main = Path()
      ..moveTo(-10, 200)
      ..lineTo(810, 200);
    final cross = Path()
      ..moveTo(300, -10)
      ..lineTo(300, 410);
    canvas.drawPath(main, road(26));
    canvas.drawPath(cross, road(20));
    canvas.drawPath(
        Path()
          ..moveTo(-10, 80)
          ..cubicTo(220, 115, 520, 50, 810, 125),
        road(16));
    canvas.drawPath(
        Path()
          ..moveTo(540, -10)
          ..cubicTo(525, 120, 575, 240, 555, 410),
        road(15));
    canvas.drawPath(
        Path()
          ..moveTo(-10, 275)
          ..cubicTo(220, 250, 540, 290, 810, 200),
        road(13));

    // Marquage au sol en pointillés.
    final dash = Paint()
      ..color = const Color(0xFFE3EAF2)
      ..strokeWidth = 2.5;
    for (double x = -10; x < 810; x += 20) {
      canvas.drawLine(Offset(x, 200), Offset(x + 10, 200), dash);
    }
    for (double y = -10; y < 410; y += 20) {
      canvas.drawLine(Offset(300, y), Offset(300, y + 10), dash);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MapPainter oldDelegate) => false;
}
