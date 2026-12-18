import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../models/models.dart';
import '../theme.dart';
import 'common.dart';

/// Un point à afficher sur la carte.
class MapPin {
  const MapPin({required this.shop, this.ok, this.highlighted = false});
  final Shop shop;

  /// true = stock suffisant (vert), false = insuffisant (rouge), null = neutre.
  final bool? ok;
  final bool highlighted;
}

/// Carte OpenStreetMap : position de l'utilisateur et commerces.
class ShopMap extends StatelessWidget {
  const ShopMap({
    super.key,
    required this.pins,
    this.user,
    this.onTap,
    this.height = 260,
  });

  final List<MapPin> pins;
  final GeoPoint? user;
  final ValueChanged<Shop>? onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    final points = [
      for (final p in pins) LatLng(p.shop.latitude, p.shop.longitude),
      if (user != null) LatLng(user!.lat, user!.lng),
    ];
    final center = points.isEmpty ? const LatLng(6.3703, 2.3912) : points.first;

    return SizedBox(
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: FlutterMap(
          options: MapOptions(
            initialCenter: center,
            initialZoom: 14,
            initialCameraFit: points.length > 1
                ? CameraFit.coordinates(
                    coordinates: points,
                    padding: const EdgeInsets.all(48),
                    maxZoom: 16,
                  )
                : null,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
          ),
          children: [
            if (mapTilesEnabled)
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'bj.marcheproche.app',
              )
            else
              const ColoredBox(
                color: Color(0xFFE8EFE6),
                child: SizedBox.expand(),
              ),
            MarkerLayer(
              markers: [
                // Les commerces mis en avant sont dessinés en dernier (au-dessus).
                for (final p in [
                  ...pins,
                ]..sort((a, b) => a.highlighted ? 1 : (b.highlighted ? -1 : 0)))
                  Marker(
                    point: LatLng(p.shop.latitude, p.shop.longitude),
                    width: p.highlighted ? 52 : 40,
                    height: p.highlighted ? 52 : 40,
                    child: _ShopMarker(pin: p, onTap: onTap),
                  ),
                if (user != null)
                  Marker(
                    point: LatLng(user!.lat, user!.lng),
                    width: 28,
                    height: 28,
                    child: const _UserMarker(),
                  ),
              ],
            ),
            if (mapTilesEnabled)
              SimpleAttributionLayer.singleLink(
                text: '© OpenStreetMap',
                onTap: () =>
                    launchUrl(Uri.parse('https://openstreetmap.org/copyright')),
              ),
          ],
        ),
      ),
    );
  }
}

class _ShopMarker extends StatelessWidget {
  const _ShopMarker({required this.pin, this.onTap});
  final MapPin pin;
  final ValueChanged<Shop>? onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (pin.ok) {
      true => AppColors.primary,
      false => AppColors.danger,
      null => shopColor(pin.shop.type),
    };
    return Semantics(
      button: onTap != null,
      label: pin.shop.name,
      child: GestureDetector(
        onTap: onTap == null ? null : () => onTap!(pin.shop),
        child: Container(
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white,
              width: pin.highlighted ? 4 : 2.5,
            ),
            boxShadow: const [
              BoxShadow(color: Color(0x55000000), blurRadius: 6),
            ],
          ),
          child: Icon(
            pin.highlighted ? Icons.star_rounded : shopIcon(pin.shop.type),
            color: Colors.white,
            size: pin.highlighted ? 26 : 20,
          ),
        ),
      ),
    );
  }
}

class _UserMarker extends StatelessWidget {
  const _UserMarker();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Votre position',
    child: Container(
      decoration: BoxDecoration(
        color: AppColors.user,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: [
          BoxShadow(
            color: AppColors.user.withValues(alpha: 0.35),
            spreadRadius: 8,
          ),
        ],
      ),
    ),
  );
}
