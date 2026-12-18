import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/models.dart';

/// Ouvre l'itinéraire dans Google Maps (application ou navigateur).
Future<void> openDirections(
  BuildContext context,
  Shop shop, {
  GeoPoint? from,
}) async {
  final uri = Uri.https('www.google.com', '/maps/dir/', {
    'api': '1',
    if (from != null) 'origin': '${from.lat},${from.lng}',
    'destination': '${shop.latitude},${shop.longitude}',
    'travelmode': (shop.distanceKm ?? 0) <= 1.5 ? 'walking' : 'driving',
  });
  await _launch(context, uri);
}

Future<void> callShop(BuildContext context, Shop shop) async {
  if (shop.phone == null) return;
  await _launch(
    context,
    Uri(scheme: 'tel', path: shop.phone!.replaceAll(' ', '')),
  );
}

Future<void> _launch(BuildContext context, Uri uri) async {
  final messenger = ScaffoldMessenger.of(context);
  final ok = await launchUrl(
    uri,
    mode: LaunchMode.externalApplication,
  ).catchError((_) => false);
  if (!ok) {
    messenger.showSnackBar(SnackBar(content: Text('Impossible d’ouvrir $uri')));
  }
}
