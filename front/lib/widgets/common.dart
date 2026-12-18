import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme.dart';

/// 12500 → "12 500 FCFA"
String formatFcfa(int amount) {
  final digits = amount.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(digits[i]);
  }
  return '$buffer FCFA';
}

/// 1.26 → "1,3 km", 0.42 → "420 m"
String formatDistance(double km) {
  if (km < 1) return '${(km * 1000).round()} m';
  return '${km.toStringAsFixed(1).replaceAll('.', ',')} km';
}

/// "5 boîtes", "1 sac", "3 kg"
String formatQuantity(int n, String unit) {
  if (n <= 1 || const {'kg', 'tas'}.contains(unit)) return '$n $unit';
  if (unit.endsWith('s') || unit.endsWith('x')) return '$n $unit';
  if (unit.endsWith('eau')) return '$n ${unit}x';
  return '$n ${unit}s';
}

Color shopColor(ShopType type) =>
    type == ShopType.marche ? AppColors.market : AppColors.supermarket;

IconData shopIcon(ShopType type) =>
    type == ShopType.marche ? Icons.storefront : Icons.local_grocery_store;

class ShopAvatar extends StatelessWidget {
  const ShopAvatar({super.key, required this.type, this.size = 44});
  final ShopType type;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: shopColor(type).withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(size * 0.3),
    ),
    child: Icon(shopIcon(type), color: shopColor(type), size: size * 0.52),
  );
}

/// Pastille de couleur avec icône.
class Tag extends StatelessWidget {
  const Tag(
    this.label, {
    super.key,
    required this.color,
    required this.background,
    this.icon,
  });
  final String label;
  final Color color;
  final Color background;
  final IconData? icon;

  factory Tag.sufficient(bool ok, {String? okLabel, String? koLabel}) => ok
      ? Tag(
          okLabel ?? 'Quantité suffisante',
          icon: Icons.check_circle,
          color: AppColors.primary,
          background: AppColors.primarySoft,
        )
      : Tag(
          koLabel ?? 'Quantité insuffisante',
          icon: Icons.cancel,
          color: AppColors.danger,
          background: AppColors.dangerSoft,
        );

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
        ],
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 10),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// Message d'erreur avec bouton « Réessayer ».
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, this.onRetry});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wifi_off_rounded, size: 48, color: AppColors.muted),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ],
      ),
    ),
  );
}

/// Affiche le résultat d'un [Future] : chargement, erreur (avec réessai) ou contenu.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.future,
    required this.builder,
    this.onRetry,
  });
  final Future<T>? future;
  final Widget Function(BuildContext context, T data) builder;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
    future: future,
    builder: (context, snap) {
      if (snap.hasError) {
        return ErrorView(message: '${snap.error}', onRetry: onRetry);
      }
      if (!snap.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      return builder(context, snap.requireData);
    },
  );
}

const mutedText = TextStyle(fontSize: 13, color: AppColors.muted);
