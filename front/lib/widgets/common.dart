import 'package:material_ui/material_ui.dart';

import '../models/shop.dart';
import '../theme.dart';

/// Carte blanche arrondie qui contient chaque écran.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140F2A5C),
            blurRadius: 38,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Titre d'écran avec le numéro d'étape à droite.
class PanelHeader extends StatelessWidget {
  const PanelHeader({
    super.key,
    required this.number,
    required this.title,
    required this.subtitle,
  });

  final String number;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 14, color: AppColors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.chip,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            number,
            style: const TextStyle(
              fontSize: 12,
              letterSpacing: 1,
              fontWeight: FontWeight.w800,
              color: AppColors.muted,
            ),
          ),
        ),
      ],
    );
  }
}

/// Pastille arrondie (texte + icône facultative).
class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
    this.fontSize = 11,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fontSize + 2, color: foreground),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w800,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Quantité suffisante" / "Quantité insuffisante".
class StockBadge extends StatelessWidget {
  const StockBadge({super.key, required this.enough});
  final bool enough;

  @override
  Widget build(BuildContext context) {
    return enough
        ? const Pill(
            label: 'Quantité suffisante',
            icon: Icons.check,
            background: AppColors.greenSoft,
            foreground: AppColors.green,
          )
        : const Pill(
            label: 'Quantité insuffisante',
            icon: Icons.close,
            background: AppColors.redSoft,
            foreground: AppColors.red,
          );
  }
}

/// Pastille "recommandé".
class RecommendedTag extends StatelessWidget {
  const RecommendedTag({super.key});

  @override
  Widget build(BuildContext context) => const Pill(
        label: 'recommandé',
        icon: Icons.star,
        fontSize: 10,
        background: AppColors.greenSoft,
        foreground: AppColors.green,
      );
}

/// Icône de boutique sur fond de la couleur du commerce.
class ShopIcon extends StatelessWidget {
  const ShopIcon({super.key, required this.shop, this.size = 48});
  final Shop shop;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: shop.color,
        borderRadius: BorderRadius.circular(size * 0.34),
      ),
      child: Icon(Icons.storefront, color: Colors.white, size: size * 0.48),
    );
  }
}

/// Rond vert ✓ ou rouge ✗.
class StatusDot extends StatelessWidget {
  const StatusDot({super.key, required this.enough, this.size = 32, this.solid = false});
  final bool enough;
  final double size;
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final strong = enough ? AppColors.green : AppColors.red;
    final soft = enough ? AppColors.greenSoft : AppColors.redSoft;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: solid ? strong : soft,
        shape: BoxShape.circle,
      ),
      child: Icon(
        enough ? Icons.check : Icons.close,
        size: size * 0.52,
        color: solid ? Colors.white : strong,
      ),
    );
  }
}

/// Grand bouton vert de la maquette.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.green,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: const StadiumBorder(),
          elevation: 4,
          shadowColor: const Color(0x4D1A9A4A),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}

/// Carte cliquable dont la bordure devient bleu nuit quand elle est sélectionnée.
class SelectableCard extends StatelessWidget {
  const SelectableCard({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
    this.radius = 24,
    this.padding = const EdgeInsets.all(16),
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final double radius;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(
        color: selected ? AppColors.navy : AppColors.line,
        width: 2,
      ),
    );
    return Material(
      color: Colors.white,
      shape: shape,
      elevation: selected ? 6 : 0,
      shadowColor: const Color(0x330F2A5C),
      child: InkWell(
        customBorder: shape,
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

const mutedStyle = TextStyle(
  fontSize: 13,
  fontWeight: FontWeight.w600,
  color: AppColors.muted,
);

const labelStyle = TextStyle(
  fontSize: 13,
  fontWeight: FontWeight.w800,
  color: AppColors.navy,
);
